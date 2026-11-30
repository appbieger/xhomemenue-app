# 0002. Show the Home Assistant frontend in a web view

- Status: Accepted
- Date: 2026-11-30

## Context

Existing menu bar apps for Home Assistant rebuild controls natively: a list of favorite entities with switches and sliders. Users who already built dashboards have to set everything up again, and cameras, custom cards, and layouts aren't available.

An earlier version of this app was a small browser for several home services. It was too much effort to maintain.

## Decision

The popover shows the real Home Assistant frontend in a `WKWebView`. The user picks one dashboard or view. The app doesn't rebuild any controls.

## Consequences

- Every card type works, including cameras and custom cards from HACS.
- The app stays small: no entity model, no per-domain controls.
- The look inside the popover is defined by Home Assistant and the user's theme, not by the app.
- The app depends on the structure of the Home Assistant frontend (see [ADR 0003](0003-hide-header-with-injected-css.md)).
