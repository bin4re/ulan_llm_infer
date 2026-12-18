#!/bin/bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
# MiniCPM-V 4.7 35B-A3B: streaming experts + DSpark 3 + expert skipping, interactive chat
# Expert skip threshold default 0.1; set EXPERT_MIN_WEIGHT=0 to disable.
W="${EXPERT_MIN_WEIGHT:-0.1}"
mkdir -p "$ROOT/expert-stores/minicpmv47"
exec $ROOT/runtime/bin/open_rknpu2_lm_infer \
  -m $ROOT/models/MiniCPM-V-4.7-35B-A3B-QQQ-W4A8-Mixed-CT-RK3588 \
  --ctx-size 4096 \
  --expert-storage stream \
  --expert-store $ROOT/expert-stores/minicpmv47 \
  --expert-cache-percent 8 \
  --expert-buffered-io \
  --expert-min-weight "$W" \
  --spec-type draft-dspark \
  --spec-draft-model $ROOT/models/MiniCPM-V-4.7-35B-A3B-DSpark \
  --spec-draft-n-max 3 \
  chat "$@"
