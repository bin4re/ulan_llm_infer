#!/bin/bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
set -e
mkdir -p "$ROOT/expert-stores/minicpmv47"
exec $ROOT/runtime/bin/open_rknpu2_lm_infer \
  -m $ROOT/models/MiniCPM-V-4.7-35B-A3B-QQQ-W4A8-Mixed-CT-RK3588 \
  --ctx-size 8192 \
  --expert-storage stream \
  --expert-store $ROOT/expert-stores/minicpmv47 \
  --expert-cache-percent 8 \
  --expert-buffered-io \
  --spec-type draft-dspark \
  --spec-draft-model $ROOT/models/MiniCPM-V-4.7-35B-A3B-DSpark \
  --spec-draft-n-max 3 \
  serve --host 127.0.0.1 --port 8080 --api-key local \
  --tool-call-parser tool-call-json
