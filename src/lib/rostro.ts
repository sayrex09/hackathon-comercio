"use client";

/**
 * Reconocimiento facial por embeddings (vectores de 128 dim) 100 % en el navegador.
 * - Modelos: detector TinyFace + landmarks + red de reconocimiento (estilo FaceNet/dlib) en /public/models/face
 * - El vector se guarda SOLO en IndexedDB de este dispositivo (kv). No se envía a ningún servidor.
 * - Es una PRUEBA: sin detección de vida (una foto tuya puede engañarlo).
 */
import { kvGet, kvSet, db } from "./db";

const CLAVE = "rostro_prueba";
export { distancia, similitudCoseno, UMBRAL } from "./vectores";

type FaceApi = typeof import("@vladmandic/face-api");
let cargado: Promise<FaceApi> | null = null;

export function cargarModelos(): Promise<FaceApi> {
  if (!cargado) {
    cargado = (async () => {
      const faceapi = await import("@vladmandic/face-api");
      const tf = faceapi.tf as unknown as { setBackend(n: string): Promise<boolean>; ready(): Promise<void> };
      await tf.setBackend("webgl").catch(() => tf.setBackend("cpu"));
      await tf.ready();
      await Promise.all([
        faceapi.nets.tinyFaceDetector.loadFromUri("/models/face"),
        faceapi.nets.faceLandmark68TinyNet.loadFromUri("/models/face"),
        faceapi.nets.faceRecognitionNet.loadFromUri("/models/face"),
      ]);
      return faceapi;
    })().catch((e) => {
      cargado = null;
      throw e;
    });
  }
  return cargado;
}

/** Devuelve el embedding del rostro más grande del frame, o null si no hay rostro. */
export async function embeddingDe(el: HTMLVideoElement | HTMLImageElement): Promise<number[] | null> {
  const faceapi = await cargarModelos();
  const r = await faceapi
    .detectSingleFace(el, new faceapi.TinyFaceDetectorOptions({ inputSize: 320, scoreThreshold: 0.5 }))
    .withFaceLandmarks(true)
    .withFaceDescriptor();
  return r ? Array.from(r.descriptor) : null;
}

export const guardarRostro = (vectores: number[][]) => kvSet(CLAVE, vectores);
export const leerRostros = async () => (await kvGet<number[][]>(CLAVE)) ?? [];
export const borrarRostro = () => db.kv.delete(CLAVE);
