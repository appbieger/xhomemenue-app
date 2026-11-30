# 0011. Run automated tests, coverage, and snapshot tests on every push

- Status: Accepted
- Date: 2026-11-30

## Context

The app is built largely with AI coding assistants. Automated tests are the safety net that catches regressions a session introduces without noticing. A fixed coverage percentage tends to produce tests that only exist to hit the number.

## Decision

- **Unit tests** (XCTest or Swift Testing) cover the core logic: internal/external address switching, settings and persistence, URL building for dashboards, and the injected CSS selectors.
- **UI tests** (XCUITest) run the main flows in demo mode: open the popover, first-run setup, settings, and switching dashboards.
- **Snapshot tests** compare the app's own native views pixel by pixel against reference images: first-run setup, settings, and the popover chrome, each in light and dark mode and in German and English. They use [swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing) as a test-only dependency. It doesn't ship with the app, so this is a narrow exception to [ADR 0004](0004-apple-frameworks-only.md).
- Snapshot tests never cover the content of a real Home Assistant dashboard, because that changes with every Home Assistant release and every user's setup. The demo dashboard is covered through the UI tests.
- **GitHub Actions** runs all tests on every push to `main` and reports code coverage for the app target in the job summary.
- **Coverage rule:** No fixed overall percentage. New or changed core logic comes with tests, and coverage of the core logic must not drop.

## Consequences

- Regressions in logic and in the app's own UI show up before a release.
- Intended UI changes need updated reference images, recorded on purpose and committed with the change.
- Snapshot results can differ slightly between macOS versions, so reference images are recorded on the same macOS version the CI runner uses.
- macOS runners for GitHub Actions are, as of today, free for public repositories. Check before setting up the workflow.
