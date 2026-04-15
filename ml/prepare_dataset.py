import os
import xml.etree.ElementTree as ET
import shutil
from pathlib import Path

# ── Paths — update karo ──────────────────────────────────────
RAW_TRAIN = r"C:\Users\ishita\OneDrive\Desktop\RDD2022\India\India\train"
RAW_TEST  = r"C:\Users\ishita\OneDrive\Desktop\RDD2022\India\India\test"
OUTPUT    = r"C:\Users\ishita\road-integrity-suite\data\dataset"

# ── 4 damage classes ─────────────────────────────────────────
CLASSES = {"D00": 0, "D10": 1, "D20": 2, "D40": 3}

def convert_xml_to_yolo(xml_path, img_w, img_h):
    tree = ET.parse(xml_path)
    root = tree.getroot()
    lines = []
    for obj in root.findall("object"):
        name = obj.find("name").text
        if name not in CLASSES:
            continue
        cls_id = CLASSES[name]
        bndbox = obj.find("bndbox")
        xmin = float(bndbox.find("xmin").text)
        ymin = float(bndbox.find("ymin").text)
        xmax = float(bndbox.find("xmax").text)
        ymax = float(bndbox.find("ymax").text)
        x_center = ((xmin + xmax) / 2) / img_w
        y_center = ((ymin + ymax) / 2) / img_h
        width    = (xmax - xmin) / img_w
        height   = (ymax - ymin) / img_h
        lines.append(f"{cls_id} {x_center:.6f} {y_center:.6f} {width:.6f} {height:.6f}")
    return lines

def process_split(raw_dir, split_name):
    img_src  = Path(raw_dir) / "images"
    ann_src  = Path(raw_dir) / "annotations" / "xmls"
    img_dst  = Path(OUTPUT) / split_name / "images"
    lbl_dst  = Path(OUTPUT) / split_name / "labels"
    img_dst.mkdir(parents=True, exist_ok=True)
    lbl_dst.mkdir(parents=True, exist_ok=True)

    images = list(img_src.glob("*.jpg")) + list(img_src.glob("*.png"))
    print(f"\n[{split_name}] {len(images)} images found")

    converted, skipped = 0, 0
    for img_path in images:
        xml_path = ann_src / (img_path.stem + ".xml")
        if not xml_path.exists():
            skipped += 1
            continue
        shutil.copy(img_path, img_dst / img_path.name)
        lines = convert_xml_to_yolo(xml_path, 600, 600)
        with open(lbl_dst / (img_path.stem + ".txt"), "w") as f:
            f.write("\n".join(lines))
        converted += 1

    print(f"[{split_name}] Converted: {converted} | Skipped: {skipped}")

if __name__ == "__main__":
    process_split(RAW_TRAIN, "train")
    process_split(RAW_TEST,  "test")
    print("\n✅ Dataset ready!")