# 0021. Open a menu with a right-click on the icon

- Status: Accepted
- Date: 2026-12-24

## Context

Settings, feedback, and quit are only reachable inside the popover. Mac users expect them on a right-click on the menu bar icon. `MenuBarExtra` shows either a window or a menu and has no right-click. SwiftUI gives no public access to its `NSStatusItem`, and an own status item would mean a second implementation of the popover (see [ADR 0016](0016-point-to-the-menu-bar-icon-after-setup.md)).

## Decision

- A local event monitor (`NSEvent.addLocalMonitorForEvents`) catches right-clicks and Control-clicks on the window that holds the `NSStatusBarButton`, and opens an `NSMenu` below it. All other clicks go on to `MenuBarExtra`.
- The menu has **About XHome Menue**, **Check for updates…**, **Settings**, **Give feedback**, and **Quit**. The menu in the popover stays.
- **Check for updates…** opens the app's page in the Mac App Store, which offers the update if there is one. The app makes no request of its own and has no updater.

## Consequences

- Only public API, and `MenuBarExtra` stays.
- The monitor relies on macOS delivering the clicks on the icon to the app. If a later version stops that, only the right-click stops working. A UI test covers it.
- Builds from source also lead to the App Store page, although they don't get updates from there.
