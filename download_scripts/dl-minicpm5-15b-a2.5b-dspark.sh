#!/bin/bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
set -u
D=$ROOT/models/MiniCPM5-15B-A2.5B-DSpark
mkdir -p "$D"
for f in config.json model.safetensors README.md; do
  if [ -s "$D/$f" ]; then echo "skip $f"; continue; fi
  echo "get $f"
  curl -sL --retry 3 --retry-delay 2 -C - -o "$D/$f" "https://hf-mirror.com/openbmb/MiniCPM5-15B-A2.5B-DSpark/resolve/main/$f" || echo "FAIL $f"
done
echo "DSPARK_DONE $(du -sh $D | cut -f1)"
