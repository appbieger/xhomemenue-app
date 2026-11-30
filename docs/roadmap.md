# Roadmap

## MVP

- Menu bar icon. One click opens the popover, a click outside closes it.
- Dashboard without the header and sidebar, content only.
- Setup assistant: welcome, find Home Assistant via Bonjour or enter the address, trust the certificate if needed, sign in, optional external address, choose a dashboard, done (see [ADR 0014](adr/0014-setup-assistant-with-bonjour-discovery.md)).
- Dashboard picker in the popover header with all dashboards and views. The popover reopens on the last shown dashboard, or on a fixed one if the user prefers (see [ADR 0013](adr/0013-remember-dashboard-and-handle-runtime-errors.md)).
- Defined states for runtime errors: expired sign-in, unreachable Home Assistant, deleted dashboard, blank page, crashed web content, unexpected page (see ADR 0013).
- Three popover sizes: small, medium, and large.
- The session persists, no repeated sign-in.
- Launch at login.
- Automatic switch between internal and external address, based on a reachability check (see [Architecture](architecture.md)).
- Built-in offline demo dashboard (see [Architecture](architecture.md)).
- **Give feedback** menu item that opens a prefilled GitHub issue.
- **Quit** command, since the app has no Dock icon and no app menu.
- Clear connection error messages with a next step for each failure, and per-host trust for self-signed certificates (see [ADR 0012](adr/0012-connection-errors-and-certificate-trust.md)).
- Helpful empty state: when nothing is set up yet, the popover explains in one sentence what's missing and offers **Open Settings** and **Try the demo**, never an empty dashboard placeholder.
- All texts in German and English, including error messages, dialogs, and the empty state.

## Stage 2

- Several favorite dashboards, switchable in the popover.
- Home network defined by Wi-Fi name and hardware address.
- Global keyboard shortcut to open the popover.
- Freely resizable popover.

## Stage 3

- One live value next to the menu bar icon, for example the outdoor temperature.
- Dashboard in a detached floating window.
- Several Home Assistant instances.

## Screens

1. **Popover:** Header with dashboard picker and buttons for reload, open in Home Assistant, and settings. The dashboard below. A footer shows the connection: local, external, or demo.
2. **Setup assistant:** Seven steps with **Back** and **Continue**: welcome with **Try the demo**, list of found Home Assistant instances with manual entry, certificate (if needed), sign-in, optional external address, dashboard choice, and done.
3. **Settings:** Local address, external address, home network (Wi-Fi chips with **+ Current Wi-Fi**), start dashboard, popover size, launch at login, and sign out.

## Build order

1. Create the Xcode project: SwiftUI app with `MenuBarExtra`, no Dock icon.
2. Set up the test targets and a GitHub Actions workflow that runs all tests with coverage on every push (see [ADR 0011](adr/0011-automated-tests-coverage-and-snapshots.md)).
3. Build the popover with a `WKWebView` that loads a fixed dashboard URL.
3. Hide the header and sidebar with injected CSS.
4. Add the settings window for address, start dashboard, and popover size.
5. Load the dashboard list through the Home Assistant API.
6. Persist sign-in and session, add launch at login.
7. Add the internal/external switch and the demo dashboard.
8. Set up sandbox and entitlements for the App Store, test with TestFlight.
9. Automate the release: App Store texts in `fastlane/metadata/`, screenshots from UI tests in demo mode, build and upload with fastlane in GitHub Actions (see [ADR 0009](adr/0009-automate-release-with-fastlane.md)).

## Known risks

- **Frontend updates:** If Home Assistant changes the structure of its frontend, the CSS that hides the header can break. Keep that CSS in one place and test it after every Home Assistant release.
- **Local network:** macOS asks for permission to access local addresses. The app explains this dialog.
