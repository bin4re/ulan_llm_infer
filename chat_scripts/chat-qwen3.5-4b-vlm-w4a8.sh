#!/bin/bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
# Qwen3.5-4B W4A8 interactive chat (vision model; MTP intentionally off)
exec $ROOT/runtime/bin/open_rknpu2_lm_infer \
  -m $ROOT/models/Qwen3.5-4B-W4A8-Mixed-QQQ-Rot-RK3588 \
  --ctx-size 4096 \
  chat "$@"
