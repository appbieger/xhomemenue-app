# 0004. Use Apple frameworks only

- Status: Accepted
- Date: 2026-11-30

## Context

The app is small and maintained by one person. Every third-party dependency adds updates, license checks, and supply-chain risk.

## Decision

The app uses Swift, SwiftUI, and Apple frameworks only (`WebKit`, `Network`, `Security`, `ServiceManagement`, and similar). A third-party dependency needs a new ADR.

## Consequences

- No package management overhead and no third-party licenses to track.
- Some features take more code than with a library, for example a global keyboard shortcut.
