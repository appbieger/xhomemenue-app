# XHome Menue

macOS menu bar app that shows a user-selected Home Assistant dashboard in a popover. Roadmap and scope: `docs/roadmap.md`. Architecture: `docs/architecture.md`. Decisions: `docs/adr/`.

## Scope

Build only what the MVP in `docs/roadmap.md` lists. Put any extra idea in `IDEAS.md` instead of the code.

## Language

- Code, identifiers, comments, commit messages, and docs are in English.
- UI strings never live in code. They go in a String Catalog (`Localizable.xcstrings`) with German and English from the first version.
- Follow the Swift API Design Guidelines.

## Technology

- Deployment target: macOS 14 Sonoma (see ADR 0010).
- Swift and SwiftUI, Apple frameworks only. Ask before adding any third-party dependency.
- App Sandbox on, only the entitlements the app needs.
- Credentials live in the Keychain, never in files or the repository.
- No tracking and no analytics. Data goes only to the user's own Home Assistant.

## Tests

- New or changed core logic comes with unit tests. Core logic: address switching, address normalization, connection error classification, certificate trust (ADR 0012), remembered dashboard path and runtime error detection (ADR 0013), every case in `docs/sign-in-edge-cases.md`, settings, dashboard URLs, injected CSS.
- Main flows have UI tests that run in demo mode.
- The app's own views have snapshot tests in light and dark mode, German and English. Record new reference images only for intended UI changes and say so in the commit.
- Until version 1.0 is live: before a commit, build and run only the unit and snapshot tests. GitHub Actions runs the UI tests after the push. Don't wait for it, but check the result before the session ends and fix failures. After 1.0: run all tests before every commit.
- Don't commit with failing tests.
- No fixed coverage percentage, but coverage of the core logic must not drop (see ADR 0011).

## Architecture decisions

- Write an ADR in `docs/adr/` before any change to architecture, dependencies, security, or distribution. Use `docs/adr/template.md`.
- Never rewrite an accepted ADR. Supersede it with a new one and set the old one to `Superseded`.
- If you want to deviate from an ADR, write the new ADR first and ask for approval.

## Working rules

- Work in small steps. The app must build after every step, then commit.
- Until the first App Store release, commit directly to `main`. Pull requests start after the first release.
- This repository is public and MIT licensed. Never commit credentials, addresses, tokens, or other private data, not even temporarily.
- Ask before anything that costs money.
- Don't publish anything and don't upload to App Store Connect or TestFlight without approval.
- Test against the developer's own Home Assistant, with test addresses kept out of the repository.
- Every user-visible change updates `docs/user-guide.md` and `docs/benutzerhandbuch.md` in the same commit, and the screens in `ScreenshotUITests` (ADR 0015).
- End every session with a short summary: what you built and how to try it.
