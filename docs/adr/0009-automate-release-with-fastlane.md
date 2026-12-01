# 0009. Automate builds, screenshots, and App Store uploads with fastlane

- Status: Accepted, capturing the App Store screenshots superseded by [0017](0017-compose-app-store-screenshots-locally.md); implementation moved to the shared kit by [0018](0018-use-the-shared-mac-app-kit.md)
- Date: 2026-11-30

## Context

Every release needs a signed build, screenshots in two languages, and updated App Store texts. Doing this by hand in App Store Connect is slow and error-prone for a one-person project.

## Decision

- App Store texts (description, subtitle, keywords, release notes, support URL) live in the repository under `fastlane/metadata/`, one folder per language (German and English).
- UI tests launch the app in demo mode ([ADR 0006](0006-bundled-offline-demo-dashboard.md)) and capture the screenshots in both languages.
- [fastlane](https://docs.fastlane.tools) builds and signs the app and uploads build, texts, and screenshots through the App Store Connect API.
- A Git tag such as `v1.0.0` starts the workflow in GitHub Actions.
- Submitting for review stays a manual step in App Store Connect.
- The App Store Connect API key, signing certificate, and provisioning profile are stored as GitHub secrets, never in the repository.

[ADR 0004](0004-apple-frameworks-only.md) applies to the app itself. fastlane is a build tool and doesn't ship with the app.

## Consequences

- A release takes one tag and one click.
- App Store texts are reviewed and versioned like code.
- Screenshots always match the current version of the app.
- The workflow depends on fastlane and on GitHub-hosted macOS runners. Check runner costs before setting up the workflow.
