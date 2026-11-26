#!/usr/bin/env bash
# Package each directory in src/ as dist/<name>.alfredworkflow (a zip of the folder contents).
# Works on macOS and Linux (needs bash, python3, zip).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p dist
for d in src/*/; do
  name=$(python3 -I -c 'import plistlib,sys;print(plistlib.load(open(sys.argv[1],"rb"))["name"])' "$d/info.plist")
  out="$PWD/dist/$name.alfredworkflow"
  rm -f "$out"
  (cd "$d" && zip -qr "$out" . -x '.DS_Store')
  echo "built $out"
done
