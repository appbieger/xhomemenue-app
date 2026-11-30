# 0003. Hide header and sidebar with injected CSS

- Status: Accepted
- Date: 2026-11-30

## Context

In a small popover, the Home Assistant header and sidebar take space and lead users away from the dashboard. The popular kiosk mode is a HACS add-on that we can't expect every user to install.

## Decision

The app injects its own CSS into the web view to hide the header and sidebar. All selectors live in one file.

## Consequences

- Works for every user without extra installation.
- A change in the Home Assistant frontend can break the selectors. We test after every Home Assistant release and fix the one file.
