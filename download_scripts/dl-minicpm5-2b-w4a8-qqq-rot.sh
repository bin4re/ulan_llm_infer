#!/bin/bash
set -u
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
M=MiniCPM5-2B-W4A8-Mixed-QQQ-Rot-RK3588
D="$ROOT/models/$M"
mkdir -p "$D"
curl -s "https://hf-mirror.com/api/models/happyme531/$M" -o "/tmp/$M.json"
jq -r '.siblings[].rfilename' "/tmp/$M.json" | grep -v '^quantization/' > "/tmp/$M.files"
echo "[$M] files: $(wc -l < "/tmp/$M.files")"
while read -r f; do
  [ -z "$f" ] && continue
  mkdir -p "$D/$(dirname "$f")"
  if [ -s "$D/$f" ]; then echo "skip $f"; continue; fi
  echo "get $f $(date +%H:%M:%S)"
  curl -sL --retry 3 --retry-delay 2 -o "$D/$f" "https://hf-mirror.com/happyme531/$M/resolve/main/$f" || echo "FAIL $f"
done < "/tmp/$M.files"
echo "[$M] DONE $(du -sh "$D" | cut -f1)"
