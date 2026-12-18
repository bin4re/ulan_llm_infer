#!/bin/bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
# Granite-4.2-3B W4A8 interactive chat
exec $ROOT/runtime/bin/open_rknpu2_lm_infer \
  -m $ROOT/models/Granite-4.2-3B-W4A8-Mixed-QQQ-SQ-RK3588 \
  --ctx-size 4096 \
  chat "$@"
