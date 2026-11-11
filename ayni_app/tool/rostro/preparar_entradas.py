"""Decodifica las fotos a RGB crudo (con orientación EXIF) y crea entradas aleatorias."""
import json, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageOps
fotos, out = Path(sys.argv[1]), Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
meta = []
for f in sorted(fotos.glob("*.jpg")):
    im = ImageOps.exif_transpose(Image.open(f)).convert("RGB")
    a = np.asarray(im, dtype=np.uint8)
    (out / (f.stem + ".rgb")).write_bytes(a.tobytes())
    meta.append({"nombre": f.stem, "alto": a.shape[0], "ancho": a.shape[1]})
(out / "fotos.json").write_text(json.dumps(meta))
rng = np.random.default_rng(7)
X = rng.uniform(0, 255, size=(3, 150, 150, 3)).astype(np.float32)
np.save(out / "aleatorias.npy", X)
X.tofile(out / "aleatorias.f32")
print(meta)
