// Referencia: el mismo face-api 1.7.15 que usa happyface, en Node (backend wasm).
const fs = require('fs');
const path = require('path');
const [pesos, trabajo] = process.argv.slice(2);
const faceapi = require(path.join(process.cwd(), 'node_modules/@vladmandic/face-api/dist/face-api.node-wasm.js'));
const tf = faceapi.tf;
(async () => {
  await tf.setBackend('wasm'); await tf.ready();
  await faceapi.nets.tinyFaceDetector.loadFromDisk(pesos);
  await faceapi.nets.faceLandmark68TinyNet.loadFromDisk(pesos);
  await faceapi.nets.faceRecognitionNet.loadFromDisk(pesos);
  const res = { backend: tf.getBackend(), fotos: {}, aleatorias: [] };
  // 1) Red sola con entradas aleatorias 150x150.
  const raw = new Float32Array(fs.readFileSync(path.join(trabajo, 'aleatorias.f32')).buffer.slice(0));
  for (let i = 0; i < 3; i++) {
    const t = tf.tensor3d(raw.slice(i * 150 * 150 * 3, (i + 1) * 150 * 150 * 3), [150, 150, 3]);
    res.aleatorias.push(Array.from(await faceapi.nets.faceRecognitionNet.computeFaceDescriptor(t)));
    t.dispose();
  }
  // 2) Tubería completa como happyface: TinyFace 320/0.5 + 68 tiny + descriptor.
  const meta = JSON.parse(fs.readFileSync(path.join(trabajo, 'fotos.json')));
  const opts = new faceapi.TinyFaceDetectorOptions({ inputSize: 320, scoreThreshold: 0.5 });
  for (const m of meta) {
    const buf = fs.readFileSync(path.join(trabajo, m.nombre + '.rgb'));
    const img = tf.tensor3d(new Uint8Array(buf), [m.alto, m.ancho, 3], 'int32');
    const r = await faceapi.detectSingleFace(img, opts).withFaceLandmarks(true).withFaceDescriptor();
    if (!r) { res.fotos[m.nombre] = null; continue; }
    const box = r.landmarks.align(null, { useDlibAlignment: true });
    // Entrada exacta de la red (recorte alineado → cuadrado → 150), para comparar solo la red.
    const [cara] = await faceapi.extractFaceTensors(img, [box]);
    const net = await faceapi.toNetInput(cara);
    const batch = net.toBatchTensor(150, true);
    const entrada = Array.from(await batch.data());
    const lm = r.landmarks;
    const centro = (ps) => ps.reduce((a, p) => ({ x: a.x + p.x / ps.length, y: a.y + p.y / ps.length }), { x: 0, y: 0 });
    res.fotos[m.nombre] = {
      descriptor: Array.from(r.descriptor),
      caja: { x: box.x, y: box.y, w: box.width, h: box.height },
      ojoIzq: centro(lm.getLeftEye()), ojoDer: centro(lm.getRightEye()), boca: centro(lm.getMouth()),
      deteccion: r.detection.box,
    };
    fs.writeFileSync(path.join(trabajo, m.nombre + '.entrada150.f32'), Buffer.from(new Float32Array(entrada).buffer));
    tf.dispose([img, cara, batch]);
  }
  fs.writeFileSync(path.join(trabajo, 'referencia_faceapi.json'), JSON.stringify(res));
  const n = Object.keys(res.fotos);
  const d = (a, b) => Math.sqrt(a.reduce((s, v, i) => s + (v - b[i]) ** 2, 0));
  console.log('backend', res.backend);
  for (let i = 0; i < n.length; i++) for (let j = i + 1; j < n.length; j++) {
    const a = res.fotos[n[i]], b = res.fotos[n[j]];
    if (a && b) console.log(n[i], n[j], d(a.descriptor, b.descriptor).toFixed(3));
  }
})().catch((e) => { console.error(e); process.exit(1); });
