#!/bin/bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
set -u
R=happyme531/MiniCPM-V-4.7-35B-A3B-QQQ-W4A8-Mixed-CT-RK3588
NAME=MiniCPM-V-4.7-35B-A3B-QQQ-W4A8-Mixed-CT-RK3588
D="$ROOT/models/$NAME"
B=https://hf-mirror.com
mkdir -p "$D"
cd "$D"
echo "=== $R (hf-mirror direct) -> $D ==="
curl -sL "$B/api/models/$R" -o "/tmp/$NAME.json"
jq -r '.siblings[].rfilename' "/tmp/$NAME.json" > "/tmp/$NAME.files"
while read -r f; do
  [ -z "$f" ] && continue
  [ "$f" = ".gitattributes" ] && continue
  if [ -s "$f" ]; then echo "skip $f"; continue; fi
  echo "get $f $(date +%H:%M:%S)"
  curl -sS -L --retry 5 --retry-delay 3 -C - -o "$f" "$B/$R/resolve/main/$f" || echo "FAIL $f"
done < "/tmp/$NAME.files"
echo "DONE $R $(du -sh "$D" | cut -f1)"
