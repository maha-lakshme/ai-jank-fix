#!/usr/bin/env bash
# Downloads the float32 and 8-bit versions of the SAME model (MobileNetV2 1.0 224,
# 1001 ImageNet classes) plus the matching labels into assets/models/.
# Run from anywhere:  bash tool/download_models.sh
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p assets/models
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

base="https://storage.googleapis.com/download.tensorflow.org/models/tflite_11_05_08"
echo "Downloading MobileNetV2 float32…"
curl -fL "$base/mobilenet_v2_1.0_224.tgz" -o "$tmp/float.tgz"
echo "Downloading MobileNetV2 8-bit (uint8 quantised)…"
curl -fL "$base/mobilenet_v2_1.0_224_quant.tgz" -o "$tmp/quant.tgz"
mkdir -p "$tmp/float" "$tmp/quant"
tar -xzf "$tmp/float.tgz" -C "$tmp/float"
tar -xzf "$tmp/quant.tgz" -C "$tmp/quant"
cp "$(find "$tmp/float" -name '*.tflite' | head -1)" assets/models/mobilenet_v2_float.tflite
cp "$(find "$tmp/quant" -name '*.tflite' | head -1)" assets/models/mobilenet_v2_quant.tflite

echo "Downloading labels (1001 lines, line 0 = background)…"
curl -fL "https://storage.googleapis.com/download.tensorflow.org/models/tflite/mobilenet_v1_1.0_224_quant_and_labels.zip" -o "$tmp/labels.zip"
unzip -o -q "$tmp/labels.zip" -d "$tmp/labels"
cp "$(find "$tmp/labels" -name '*.txt' | head -1)" assets/models/labels.txt

ls -lh assets/models
echo "Done. If a URL has moved, get the same files from Kaggle Models (MobileNet V2, TFLite) and keep these file names."
