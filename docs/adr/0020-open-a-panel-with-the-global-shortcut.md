# 0020. Open a panel with the global shortcut

- Status: Accepted
- Date: 2026-12-22

## Context

The roadmap asks for a global keyboard shortcut that opens the popover. SwiftUI has no public API to open the window of a `MenuBarExtra` ([ADR 0016](0016-point-to-the-menu-bar-icon-after-setup.md)). Up to macOS 26, a simulated click on the status bar button works. On macOS 27, the button has no action anymore, and only the private `_beginExpandedInterfaceSession:` of `NSStatusItem` opens the window. Private API risks rejection in App Review.

## Decision

- The shortcut opens an `NSPanel` with the same `PopoverView`, at the position of the popover. It closes on the shortcut, on Escape, and on a click outside.
- The popover and the panel share the web view. The one that gets the keyboard focus shows it.
- If the popover is open, the shortcut closes it with SwiftUI's `dismiss`.
- Carbon's `RegisterEventHotKey` registers the shortcut. It's the only public API for this that needs no permission. A shortcut needs ⌘ or ⌃, so it doesn't take a normal key away from other apps.

This supersedes only the part of ADR 0016 that rules out a second window for the popover. The last setup step still points to the icon.

## Consequences

- Only public API, and the same behavior on every macOS version.
- The menu bar icon isn't highlighted while the panel is open.
- If macOS offers a public API to open the popover, the panel can go.
