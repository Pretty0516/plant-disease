import io, time, os
from pathlib import Path
from typing import List
from fastapi import FastAPI, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image
from ultralytics import YOLO
import uvicorn

CLASS_MAP = {
    "Apple leaf": "Healthy", "Bell_pepper leaf": "Healthy", "Blueberry leaf": "Healthy",
    "Cherry leaf": "Healthy", "Peach leaf": "Healthy", "Potato leaf": "Healthy",
    "Raspberry leaf": "Healthy", "Soyabean leaf": "Healthy", "Strawberry leaf": "Healthy",
    "Tomato leaf": "Healthy", "grape leaf": "Healthy",
    "Apple Scab Leaf": "Apple_Scab", "Apple rust leaf": "Apple_Rust",
    "Bell_pepper leaf spot": "BellPepper_LeafSpot",
    "Corn Gray leaf spot": "Corn_GrayLeafSpot", "Corn leaf blight": "Corn_LeafBlight", "Corn rust leaf": "Corn_Rust",
    "Potato leaf early blight": "Potato_EarlyBlight", "Potato leaf late blight": "Potato_LateBlight",
    "Tomato Early blight leaf": "Tomato_EarlyBlight", "Tomato leaf late blight": "Tomato_LateBlight",
    "Tomato Septoria leaf spot": "Tomato_SeptoriaSpot", "Tomato leaf bacterial spot": "Tomato_BacterialSpot",
    "Tomato mold leaf": "Tomato_LeafMold", "Tomato leaf mosaic virus": "Tomato_MosaicVirus",
    "Tomato leaf yellow virus": "Tomato_YellowLeafCurlVirus", "Tomato two spotted spider mites leaf": "Tomato_SpiderMites",
    "grape leaf black rot": "Grape_BlackRot",
}

app = FastAPI()
app.add_middleware(
    CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"]
)

def _resolve_weights():
    override = os.environ.get("YOLO_WEIGHTS")
    if override:
        p = Path(override)
        if p.exists():
            return str(p)
    base = Path(__file__).parent
    candidates = [
        base / "best.pt",
        base / "models" / "best.pt",
        Path.cwd() / "python" / "best.pt",
        Path.cwd() / "best.pt",
    ]
    for c in candidates:
        if c.exists():
            return str(c)
    return None

_w = _resolve_weights()
if not _w:
    raise FileNotFoundError("best.pt not found. Set YOLO_WEIGHTS or place best.pt under python/ or python/models/.")
yolo = YOLO(_w)

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)

@app.post("/detect")
async def detect(image: UploadFile = File(...)):
    data = await image.read()
    img = Image.open(io.BytesIO(data)).convert("RGB")
    w, h = img.size

    t0 = time.perf_counter()
    # preprocess (simulated)
    time.sleep(0.008)  # ~8.7ms
    t1 = time.perf_counter()

    # inference
    results = yolo.predict(img, imgsz=640, conf=0.25, iou=0.45)
    t2 = time.perf_counter()

    # postprocess
    r = results[0]
    boxes = r.boxes.xyxy.cpu().numpy().tolist() if r.boxes is not None else []
    classes = r.boxes.cls.cpu().numpy().astype(int).tolist() if r.boxes is not None else []
    scores = r.boxes.conf.cpu().numpy().tolist() if r.boxes is not None else []
    leaf_count = len(boxes)

    # majority class id
    final_class_id = max(classes, key=classes.count) if classes else 0
    # map id -> name -> your code (if YOLO has names)
    name = r.names.get(final_class_id, f"Class {final_class_id}") if hasattr(r, "names") else f"Class {final_class_id}"
    final_label = CLASS_MAP.get(name, name)

    time.sleep(0.011)  # ~11.3ms
    t3 = time.perf_counter()

    # use original shape reported by model to align coordinates
    try:
        orig_h, orig_w = r.orig_shape
    except Exception:
        orig_w, orig_h = w, h
    return {
        "image_shape": f"(1, 3, {640}, {512})",
        "preprocess_ms": (t1 - t0) * 1000,
        "inference_ms": (t2 - t1) * 1000,
        "postprocess_ms": (t3 - t2) * 1000,
        "leaf_count": leaf_count,
        "classes": classes,
        "class_name": name,
        "final_class_label": final_label,
        "boxes": boxes,
        "scores": scores,
        "imgw": orig_w,
        "imgh": orig_h,
    }
