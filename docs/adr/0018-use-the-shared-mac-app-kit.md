# 0018. Use the shared mac-app-kit for CI, release, and standards

- Status: Accepted
- Date: 2026-12-01

## Context

The rules and the pipeline from ADRs 0009, 0011, 0015, and 0017 now serve several apps. They live in [appbieger/mac-app-kit](https://github.com/appbieger/mac-app-kit), so that a fix reaches every app.

## Decision

- The **Tests** and **Release** workflows call the kit's reusable workflows (`@v1`).
- `fastlane/Fastfile` imports the kit's release lane (`~> 1.0`). The bundle identifier stays in `fastlane/Appfile`.
- `CLAUDE.md` links the kit's `STANDARDS.md` and keeps only the rules specific to this app.
- The decisions in the earlier ADRs stay in force. Only the location of the implementation changes.

## Consequences

- Pipeline fixes come from the kit. `.github/workflows/export-screenshots.sh` is removed.
- CI and release depend on the public `appbieger/mac-app-kit` repository and its `v1` tag.
