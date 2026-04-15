from ultralytics import YOLO

# Load pretrained YOLOv8 nano model (smallest = fastest on CPU)
model = YOLO("yolov8n.pt")

# Train
results = model.train(
    data=r"C:\Users\ishita\road-integrity-suite\data\dataset\data.yaml",
    epochs=20,
    imgsz=640,
    batch=4,          # CPU ke liye small batch
    workers=2,
    device="cpu",
    project=r"C:\Users\ishita\road-integrity-suite\data\models",
    name="yolov8_road",
    exist_ok=True,
    patience=5,       # early stopping
    verbose=True
)

print("✅ Training complete!")
print(f"Best model saved at: {results.save_dir}")