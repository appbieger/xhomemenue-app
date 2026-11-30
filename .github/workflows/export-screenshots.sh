#!/bin/bash
# Exports the screenshots of ScreenshotUITests from a result bundle into docs/screenshots (ADR 0015).
set -euo pipefail
bundle=$1
out=$(mktemp -d)
xcrun xcresulttool export attachments --path "$bundle" --output-path "$out"
jq -r '.[].attachments[] | [.exportedFileName, .suggestedHumanReadableName] | @tsv' "$out/manifest.json" |
  while IFS=$'\t' read -r file name; do
    if [[ $name =~ ^((de|en)-(light|dark))-([0-9]{2}-[a-z-]+)_ ]]; then
      mkdir -p "docs/screenshots/${BASH_REMATCH[1]}"
      cp "$out/$file" "docs/screenshots/${BASH_REMATCH[1]}/${BASH_REMATCH[4]}.png"
    fi
  done
