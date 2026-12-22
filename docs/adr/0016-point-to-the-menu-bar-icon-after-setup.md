# 0016. Point to the menu bar icon after setup

- Status: Accepted, the ruling against a second popover window superseded by [0020](0020-open-a-panel-with-the-global-shortcut.md)
- Date: 2026-11-30

## Context

[ADR 0014](0014-setup-assistant-with-bonjour-discovery.md) says the last step of the setup assistant opens the popover. SwiftUI offers no public API to open a `MenuBarExtra` window on macOS 14. Getting at its status item relies on private details, which can break with any macOS update and risks rejection in App Review. Replacing `MenuBarExtra` with an own `NSStatusItem` and popover would contradict [ADR 0010](0010-require-macos-14.md) and add code to maintain.

## Decision

The last step shows the menu bar icon and asks the user to click it. It doesn't open the popover. This supersedes only that part of step 7 in ADR 0014, everything else there stays in force.

## Consequences

- No private API and no second implementation of the popover.
- The user learns where the icon is, but needs one more click after setup.
- If a later macOS version offers a public API, a new ADR can bring back opening the popover.
