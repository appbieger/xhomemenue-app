# 0017. Compose App Store screenshots on a Retina Mac

- Status: Accepted
- Date: 2026-12-01

## Context

[ADR 0015](0015-user-guide-with-generated-screenshots.md) uses the user guide screenshots from the CI runner for the App Store as well. The runner's display has a single resolution, and its small images on a plain canvas look blurry and don't explain the app.

## Decision

- `fastlane/store-screenshots.sh` runs a separate UI test class on a Retina Mac, in German and English, with the demo dashboard. The app covers the desktop while it's captured, so no private content shows through. Demo controls are hidden. Release builds ignore these modes.
- `fastlane/compose-store-screenshots.swift` places the captures on a drawn desktop with a caption, using SwiftUI only.
- The results live in `fastlane/store/` and are committed after a visual check. The release workflow uploads them instead of the user guide screenshots.

This supersedes only the sentence on App Store screenshots in ADR 0015, and the automatic capture of App Store screenshots in [ADR 0009](0009-automate-release-with-fastlane.md). The user guide stays as it is.

## Consequences

- Sharp images that show the app in the menu bar, checked before they are published.
- A UI change needs one manual run of the script, which takes about two minutes.
- The committed images can go out of date if nobody runs the script.
