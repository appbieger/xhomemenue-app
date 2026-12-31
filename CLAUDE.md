# XHome Menue

macOS menu bar app that shows a user-selected Home Assistant dashboard in a popover. Roadmap and scope: `docs/roadmap.md`. Architecture: `docs/architecture.md`. Decisions: `docs/adr/`.

This app follows the appbieger Mac app standards: https://github.com/appbieger/mac-app-kit/blob/v1/STANDARDS.md (kit version 1, see ADR 0018). Read them at the start of every session. They cover scope, language, technology, tests, screenshots, release, ADRs, and working rules. The rules below only add to them.

Two principles apply to every change: keep it simple (KISS), and for logic, data, and bug fixes write the failing test first (TDD). Details: **Principles** in the standards.

## App-specific rules

- Data goes only to the user's own Home Assistant.
- Core logic that needs unit tests: address switching, address normalization, connection error classification, certificate trust (ADR 0012), remembered dashboard path and runtime error detection (ADR 0013), every case in `docs/sign-in-edge-cases.md`, settings, dashboard URLs, and injected CSS.
- Test against the developer's own Home Assistant, with test addresses kept out of the repository.
- Every user-visible change also updates the screens in `ScreenshotUITests` (ADR 0015) and, for App Store screens, needs a run of `fastlane/store-screenshots.sh` (ADR 0017).
