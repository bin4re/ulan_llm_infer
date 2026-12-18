#!/bin/bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
set -e
exec $ROOT/runtime/bin/open_rknpu2_lm_infer \
  -m $ROOT/models/Qwen3.5-4B-W4A8-Mixed-QQQ-Rot-RK3588 \
  --ctx-size 32768 \
  serve --host 127.0.0.1 --port 8080 --api-key local \
  --tool-call-parser tool-call-json
