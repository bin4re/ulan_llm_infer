#!/bin/bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
set -u
R=openbmb/MiniCPM-V-4.7-35B-A3B-DSpark
D=$ROOT/models/MiniCPM-V-4.7-35B-A3B-DSpark
B=https://hf-mirror.com
mkdir -p "$D"
cd "$D"
echo "=== $R (hf-mirror direct) -> $D ==="
curl -sL "$B/api/models/$R" -o /tmp/dspark.json
jq -r '.siblings[].rfilename' /tmp/dspark.json > /tmp/dspark.files
while read -r f; do
  [ -z "$f" ] && continue
  [ "$f" = ".gitattributes" ] && continue
  if [ -s "$f" ]; then echo "skip $f"; continue; fi
  echo "get $f $(date +%H:%M:%S)"
  curl -sS -L --retry 5 --retry-delay 3 -C - -o "$f" "$B/$R/resolve/main/$f" || echo "FAIL $f"
done < /tmp/dspark.files
echo "DONE $R $(du -sh "$D" | cut -f1)"
