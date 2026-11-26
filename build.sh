#!/usr/bin/env bash
# Package each directory in src/ as dist/<name>.alfredworkflow (a zip of the folder contents).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p dist
for d in src/*/; do
  name=$(/usr/libexec/PlistBuddy -c "Print :name" "$d/info.plist")
  out="$PWD/dist/$name.alfredworkflow"
  rm -f "$out"
  (cd "$d" && zip -qr "$out" . -x '.DS_Store')
  echo "built $out"
done
