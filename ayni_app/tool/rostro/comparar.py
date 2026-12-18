import json, sys, itertools
from pathlib import Path
import numpy as np, tensorflow as tf
mod, trabajo = Path(sys.argv[1]), Path(sys.argv[2])
ref = json.loads((trabajo / "referencia_faceapi.json").read_text())
A = np.load(trabajo / "aleatorias.npy")
tf_ref = np.load(mod / "salida_tf.npy")
fa_rand = np.array(ref["aleatorias"])
print("TF (python) vs face-api, aleatorias: max|dif| =", np.abs(tf_ref - fa_rand).max(), " dist =", np.linalg.norm(tf_ref - fa_rand, axis=1).round(5))
fotos = {k: v for k, v in ref["fotos"].items() if v}
entradas = {k: np.fromfile(trabajo / f"{k}.entrada150.f32", dtype=np.float32).reshape(1, 150, 150, 3) for k in fotos}
for var in ["rostro_f32.tflite", "rostro_f16.tflite", "rostro_dyn.tflite"]:
    it = tf.lite.Interpreter(model_path=str(mod / var)); it.allocate_tensors()
    i_in, i_out = it.get_input_details()[0]["index"], it.get_output_details()[0]["index"]
    def run(x):
        it.set_tensor(i_in, x.astype(np.float32)); it.invoke(); return it.get_tensor(i_out)[0]
    r = np.stack([run(A[i:i+1]) for i in range(len(A))])
    d_rand = np.linalg.norm(r - fa_rand, axis=1)
    D = {k: run(x) for k, x in entradas.items()}
    d_fotos = {k: float(np.linalg.norm(D[k] - np.array(fotos[k]["descriptor"]))) for k in D}
    worst = 0.0
    for a, b in itertools.combinations(sorted(D), 2):
        da = np.linalg.norm(D[a] - D[b]); db = np.linalg.norm(np.array(fotos[a]["descriptor"]) - np.array(fotos[b]["descriptor"]))
        worst = max(worst, abs(da - db))
    print(f"{var}: aleatorias dist máx {d_rand.max():.5f} · fotos dist a face-api máx {max(d_fotos.values()):.5f} · error máx en distancias entre pares {worst:.5f}")
