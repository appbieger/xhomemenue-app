# 0006. Ship an offline demo dashboard

- Status: Accepted
- Date: 2026-11-30

## Context

App Review has no Home Assistant server. Apple also reviews apps that mostly show web content more strictly. Prospective users want to try the app before connecting their server.

## Decision

The app bundles an interactive demo dashboard: one HTML file with CSS and JavaScript, loaded into the same web view as a real dashboard. No local web server, no network, no credentials. State lives in memory until the app quits. First-run setup offers **Try the demo**, and the footer shows a **Demo** badge. The demo uses its own design, without the Home Assistant name or logo.

## Consequences

- Reviewers and users can try every interaction right away.
- App Store screenshots and landing page images come from the demo.
- The demo is a second small codebase to keep in sync with the app's look.
