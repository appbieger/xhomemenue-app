# 0013. Remember the last dashboard and handle runtime errors

- Status: Accepted
- Date: 2026-11-30

## Context

A Home Assistant instance has several dashboards, each with several views, and each has its own URL path, for example `/lovelace/0` or `/dashboard-cameras/front`. Users want the popover to open where they left off. If they switch to the camera dashboard, the next click on the menu bar icon should show the camera dashboard again.

After the first setup, things still go wrong while the app runs: the sign-in expires, Home Assistant restarts, a saved dashboard is deleted, the page stays blank, or something that isn't Home Assistant answers.

## Decision

### Choosing and remembering the dashboard

- The popover header has a dashboard picker. It lists the dashboards and their views from the Home Assistant WebSocket API (`lovelace/dashboards/list` and each dashboard's config).
- The app stores the path of the last shown view per Home Assistant instance, not the full URL. It applies the path to whichever address is active (internal or external, see [ADR 0005](0005-internal-external-address-switching.md)).
- The app also records navigation inside the web view. When the user follows a link or a card that leads to another dashboard view, that path becomes the last shown view.
- Only paths of dashboards and views count. Pages such as `/config`, `/profile`, or `/auth/...` are never stored.
- Settings offer **When opening, show:** **Last shown dashboard** (default) or **Always this dashboard** with a fixed choice.

### Runtime errors

Each case is detected by the app and handled with a native, localized message (German and English) and one clear action. The popover never shows a blank page or an unexplained Home Assistant error page.

| Situation | How the app detects it | What the user sees |
| --- | --- | --- |
| Sign-in expired or revoked | Navigation to `/auth/authorize` or a sign-in page | "Sign-in expired" with **Sign in again** |
| Home Assistant unreachable or restarting | Failed reachability check or navigation error | "Home Assistant isn't reachable" with automatic retry and **Try again** |
| Saved dashboard no longer exists | Path is missing from the dashboard list | Falls back to the default dashboard, with a short notice |
| Page stays blank or loads too long | No content after a timeout | "The dashboard doesn't load" with **Reload** |
| Web content process crashed | `webViewWebContentProcessDidTerminate` | Reloads automatically once, then shows **Reload** |
| Unexpected page, for example a captive portal | Host or response doesn't match the configured Home Assistant | "This isn't your Home Assistant" with **Open Settings** |
| Certificate changed | See [ADR 0012](0012-connection-errors-and-certificate-trust.md) | Certificate warning |

### Tests

Dashboard path storage, filtering of non-dashboard paths, fallback for deleted dashboards, the open-behavior setting, and the detection logic for every row of the table are core logic with unit tests. UI tests cover switching dashboards and reopening the popover in demo mode, and the sign-in-expired state with a simulated response.

## Consequences

- The popover opens where the user left off, at home and away.
- Every known failure has a defined state, so the app never looks broken without explanation.
- The app depends on the Home Assistant WebSocket API for the dashboard list. Changes to that API need a test update.
