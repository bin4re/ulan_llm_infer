#!/bin/bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
# MiniCPM5-15B-A2.5B: tuned cache + DSpark 3 + expert skipping, interactive chat
# Expert skip threshold default 0.1; set EXPERT_MIN_WEIGHT=0 to disable.
W="${EXPERT_MIN_WEIGHT:-0.1}"
exec $ROOT/runtime/bin/open_rknpu2_lm_infer \
  -m $ROOT/models/MiniCPM5-15B-A2.5B-W4A8-Mixed-QQQ-SQ-RK3588 \
  --ctx-size 4096 \
  --spec-type draft-dspark \
  --spec-draft-model $ROOT/models/MiniCPM5-15B-A2.5B-DSpark \
  --spec-draft-n-max 3 \
  --expert-min-weight "$W" \
  chat "$@"
