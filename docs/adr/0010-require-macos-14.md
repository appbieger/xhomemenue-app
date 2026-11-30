# 0010. Require macOS 14 Sonoma or later

- Status: Accepted
- Date: 2026-11-30

## Context

Older macOS versions lack parts of the modern SwiftUI APIs the app relies on. Supporting them means version checks and alternative code paths, which goes against keeping the app small.

## Decision

The deployment target is macOS 14 Sonoma. The app uses `MenuBarExtra`, the Observation framework (`@Observable`), and `SettingsLink` without fallbacks.

## Consequences

- One code path, no availability checks for these APIs.
- Macs that can't run macOS 14 can't use the app.
