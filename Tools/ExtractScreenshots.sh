#!/bin/bash
set -euo pipefail
if [[ $# -ne 2 ]]; then
  printf 'Usage: %s Tests.xcresult destination\n' "$0" >&2
  exit 2
fi
mkdir -p "$2"
temp=$(mktemp -d)
xcrun xcresulttool export attachments --path "$1" --output-path "$temp" --filter '*.png'
jq -r '.[] | .attachments[] | [.suggestedHumanReadableName,.exportedFileName] | @tsv' "$temp/manifest.json" |
  while IFS=$'\t' read -r title file; do
    if [[ $title =~ ^(en|ja)-[[:alnum:]-]+_[0-9]+_[A-Fa-f0-9-]+\.png$ ]]; then
      name=$(printf '%s' "$title" | cut -d_ -f1)
      cp "$temp/$file" "$2/$name.png"
    fi
  done
# The temp directory belongs to this export only.
find "$temp" -depth -delete
swift Tools/StoreGallery.swift "$2"
