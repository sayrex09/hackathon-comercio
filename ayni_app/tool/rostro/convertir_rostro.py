"""Convierte el FaceRecognitionNet de face-api (red ResNet-29 de dlib, 128 dim)
a TFLite. Arquitectura copiada de face-api.js src/faceRecognitionNet/*.

Uso: python convertir_rostro.py <dir_pesos> <salida_dir>
Genera: rostro_f32.tflite, rostro_f16.tflite, rostro_dyn.tflite
Entrada del modelo: [1,150,150,3] float32, RGB 0..255 (sin normalizar).
Salida: [1,128] float32 (descriptor; distancia euclidiana < 0,6 = misma persona).
"""
import json
import sys
from pathlib import Path

import numpy as np
import tensorflow as tf

pesos_dir = Path(sys.argv[1])
salida = Path(sys.argv[2])
salida.mkdir(parents=True, exist_ok=True)

man = json.loads((pesos_dir / "face_recognition_model-weights_manifest.json").read_text())
buf = np.fromfile(pesos_dir / "face_recognition_model.bin", dtype=np.uint8)
W = {}
off = 0
for grupo in man:
    for w in grupo["weights"]:
        n = int(np.prod(w["shape"]))
        q = w.get("quantization")
        if q:
            assert q["dtype"] == "uint8", q
            v = buf[off:off + n].astype(np.float64) * q["scale"] + q["min"]
            off += n
        else:
            assert w["dtype"] == "float32"
            v = np.frombuffer(buf[off:off + 4 * n].tobytes(), dtype="<f4").astype(np.float64)
            off += 4 * n
        W[w["name"]] = v.reshape(w["shape"]).astype(np.float32)
assert off == len(buf), (off, len(buf))
print("pesos:", len(W), "bytes leídos:", off)

C = {k: tf.constant(v) for k, v in W.items()}


def conv_layer(x, p, stride, relu, padding):
    out = tf.nn.conv2d(x, C[f"{p}/conv/filters"], stride, padding) + C[f"{p}/conv/bias"]
    out = out * C[f"{p}/scale/weights"] + C[f"{p}/scale/biases"]
    return tf.nn.relu(out) if relu else out


def conv(x, p):
    return conv_layer(x, p, 1, True, "SAME")


def conv_no_relu(x, p):
    return conv_layer(x, p, 1, False, "SAME")


def conv_down(x, p):
    return conv_layer(x, p, 2, True, "VALID")


def residual(x, p):
    out = conv(x, f"{p}/conv1")
    out = conv_no_relu(out, f"{p}/conv2")
    return tf.nn.relu(out + x)


def residual_down(x, p):
    out = conv_down(x, f"{p}/conv1")
    out = conv_no_relu(out, f"{p}/conv2")
    pooled = tf.nn.avg_pool2d(x, 2, 2, "VALID")
    ph, pw, pc = pooled.shape[1], pooled.shape[2], pooled.shape[3]
    oh, ow, oc = out.shape[1], out.shape[2], out.shape[3]
    if ph != oh or pw != ow:
        # face-api agrega una fila (abajo) y una columna (derecha) de ceros.
        out = tf.pad(out, [[0, 0], [0, 1], [0, 1], [0, 0]])
    if pc != oc:
        # y completa los canales de `pooled` con ceros al final.
        pooled = tf.pad(pooled, [[0, 0], [0, 0], [0, 0], [0, oc - pc]])
    return tf.nn.relu(pooled + out)


MEAN = tf.constant([122.782, 117.001, 104.298], dtype=tf.float32)


@tf.function(input_signature=[tf.TensorSpec([1, 150, 150, 3], tf.float32, name="rgb")])
def descriptor(rgb):
    x = (rgb - MEAN) / 256.0
    out = conv_down(x, "conv32_down")
    out = tf.nn.max_pool2d(out, 3, 2, "VALID")
    for p in ["conv32_1", "conv32_2", "conv32_3"]:
        out = residual(out, p)
    out = residual_down(out, "conv64_down")
    for p in ["conv64_1", "conv64_2", "conv64_3"]:
        out = residual(out, p)
    out = residual_down(out, "conv128_down")
    for p in ["conv128_1", "conv128_2"]:
        out = residual(out, p)
    out = residual_down(out, "conv256_down")
    for p in ["conv256_1", "conv256_2"]:
        out = residual(out, p)
    out = residual_down(out, "conv256_down_out")
    avg = tf.reduce_mean(out, axis=[1, 2])
    return tf.identity(tf.matmul(avg, C["fc"]), name="descriptor")


cf = descriptor.get_concrete_function()


def convertir(nombre, ajustar):
    conv_ = tf.lite.TFLiteConverter.from_concrete_functions([cf], descriptor)
    ajustar(conv_)
    data = conv_.convert()
    (salida / nombre).write_bytes(data)
    print(nombre, len(data))


convertir("rostro_f32.tflite", lambda c: None)


def f16(c):
    c.optimizations = [tf.lite.Optimize.DEFAULT]
    c.target_spec.supported_types = [tf.float16]


convertir("rostro_f16.tflite", f16)


def dyn(c):
    c.optimizations = [tf.lite.Optimize.DEFAULT]


convertir("rostro_dyn.tflite", dyn)

# Salida de referencia en TF (float32) para entradas guardadas por preparar_entradas.py
entradas = salida / "entradas.npy"
if entradas.exists():
    X = np.load(entradas).astype(np.float32)
    ref = np.stack([descriptor(X[i:i + 1]).numpy()[0] for i in range(len(X))])
    np.save(salida / "salida_tf.npy", ref)
    print("referencia TF:", ref.shape)
