#!/bin/bash
# Captures the app and composes the App Store screenshots into fastlane/store. Needs a Retina display, and uses the
# mouse and the screen for about two minutes.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
TEST_RUNNER_STORE_SCREENSHOTS=1 xcodebuild test -quiet -project XHomeMenue.xcodeproj -scheme XHomeMenue \
  -destination platform=macOS -only-testing:XHomeMenueUITests/StoreScreenshotUITests \
  -resultBundlePath "$work/result.xcresult"
xcrun xcresulttool export attachments --path "$work/result.xcresult" --output-path "$work/raw" >/dev/null
mkdir "$work/captures"
jq -r '.[].attachments[] | [.exportedFileName, .suggestedHumanReadableName] | @tsv' "$work/raw/manifest.json" |
  while IFS=$'\t' read -r file name; do
    if [[ $name == store-* ]]; then cp "$work/raw/$file" "$work/captures/${name%%_*}.png"; fi
  done
swift fastlane/compose-store-screenshots.swift "$work/captures" assets/menubar-icon.svg fastlane/store
