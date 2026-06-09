# ignore_for_file: avoid_print
"""Convert best .keras checkpoints to TFLite + JSON metadata for SagingAI."""

from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np

try:
    import tensorflow as tf
except ImportError:
    print("Install TensorFlow: pip install tensorflow")
    sys.exit(1)

ROOT = Path(__file__).resolve().parent.parent
ML = ROOT / "ml_source"
OUT = ROOT / "assets" / "models"

DISEASE_LABELS = [
    "healthy",
    "black_sigatoka",
    "panama_wilt",
    "anthracnose",
    "fruit_scarring",
]

RIPENESS_LABELS = ["unripe", "ripe", "overripe", "rotten"]

LEAF_CLASS_INDICES = [0, 1, 2, 3]
FRUIT_CLASS_INDICES = [0, 4]


def convert(name: str, keras_path: Path, tflite_name: str, labels: list[str], preprocess: str) -> None:
    print(f"\n=== {name} ===")
    print(f"Loading {keras_path} ...")
    model = tf.keras.models.load_model(keras_path)
    print(f"Input shape: {model.input_shape}, output: {model.output_shape}")

    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    # Float32 + TFLITE_BUILTINS only — best compatibility with tflite_flutter on Android.
    converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS]
    converter.target_spec.supported_types = [tf.float32]
    tflite_bytes = converter.convert()

    tflite_path = OUT / tflite_name
    tflite_path.write_bytes(tflite_bytes)
    print(f"Wrote {tflite_path} ({len(tflite_bytes) / 1_048_576:.1f} MB)")

    meta = {
        "input_width": 224,
        "input_height": 224,
        "preprocess": preprocess,
        "labels": labels,
    }
    meta_path = OUT / tflite_name.replace(".tflite", "_meta.json")
    meta_path.write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print(f"Wrote {meta_path}")

    # Quick sanity: random input
    if preprocess == "scale_0_1":
        sample = np.random.rand(1, 224, 224, 3).astype(np.float32)
    else:
        sample = np.random.rand(1, 224, 224, 3).astype(np.float32) * 255.0

    keras_out = model.predict(sample, verbose=0)[0]
    interp = tf.lite.Interpreter(model_path=str(tflite_path))
    interp.allocate_tensors()
    inp = interp.get_input_details()[0]
    out = interp.get_output_details()[0]
    interp.set_tensor(inp["index"], sample.astype(np.float32))
    interp.invoke()
    tflite_out = interp.get_tensor(out["index"])[0]
    diff = float(np.max(np.abs(keras_out - tflite_out)))
    print(f"Keras vs TFLite max diff: {diff:.6f}")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)

    disease_keras = ML / "MobileNetV2_final.keras"
    ripeness_keras = ML / "ripeness_EfficientNetB0_final.keras"

    if not disease_keras.exists():
        print(f"Missing {disease_keras}")
        sys.exit(1)
    if not ripeness_keras.exists():
        print(f"Missing {ripeness_keras}")
        sys.exit(1)

    convert(
        "Disease / defect (MobileNetV2)",
        disease_keras,
        "disease_mobilenetv2.tflite",
        DISEASE_LABELS,
        "scale_0_1",
    )
    convert(
        "Ripeness (EfficientNetB0)",
        ripeness_keras,
        "ripeness_efficientnet.tflite",
        RIPENESS_LABELS,
        "scale_0_255",
    )

    routing = {
        "disease": {
            "tflite": "disease_mobilenetv2.tflite",
            "meta": "disease_mobilenetv2_meta.json",
            "modes": {
                "leaf": {"class_indices": LEAF_CLASS_INDICES},
                "fruit": {"class_indices": FRUIT_CLASS_INDICES},
            },
        },
        "ripeness": {
            "tflite": "ripeness_efficientnet.tflite",
            "meta": "ripeness_efficientnet_meta.json",
            "modes": {"ripeness": {}},
        },
    }
    (OUT / "scan_routing.json").write_text(json.dumps(routing, indent=2), encoding="utf-8")
    print("\nDone.")


if __name__ == "__main__":
    main()
