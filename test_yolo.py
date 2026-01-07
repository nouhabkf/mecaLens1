from ultralytics import YOLO

model = YOLO("yolo_mecanique.pt")
results = model("test.jpg", conf=0.4)
results[0].show()

