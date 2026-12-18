#!/bin/bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
set -e
exec $ROOT/runtime/bin/open_rknpu2_lm_infer \
  -m $ROOT/models/MiniCPM5-15B-A2.5B-W4A8-Mixed-QQQ-SQ-RK3588 \
  --ctx-size 8192 \
  --spec-type draft-dspark \
  --spec-draft-model $ROOT/models/MiniCPM5-15B-A2.5B-DSpark \
  --spec-draft-n-max 3 \
  serve --host 127.0.0.1 --port 8080 --api-key local \
  --tool-call-parser minicpm5
