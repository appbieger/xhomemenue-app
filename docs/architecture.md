# Architecture

XHome Menue is a native Swift and SwiftUI app with `MenuBarExtra`. It shows the Home Assistant frontend in a `WKWebView` instead of rebuilding controls.

```mermaid
flowchart LR
  subgraph App["XHome Menue (macOS)"]
    Icon["Menu bar icon"] -->|click| Popover["Popover with WKWebView"]
    Settings["Settings"]
  end
  subgraph HA["User's Home Assistant"]
    Frontend["Dashboard frontend"]
    API["REST and WebSocket API"]
  end
  Popover -->|loads dashboard| Frontend
  Settings -->|reads dashboards| API
```

- The popover loads the selected dashboard URL and hides the header and sidebar with injected CSS. See [ADR 0003](adr/0003-hide-header-with-injected-css.md).
- Settings load the list of dashboards through the API.
- The global shortcut opens a panel with the same content, because no public API opens the popover. Both share one web view. See [ADR 0020](adr/0020-open-a-panel-with-the-global-shortcut.md).
- A right-click on the icon opens a native menu. An event monitor catches the click, because `MenuBarExtra` has no right-click. See [ADR 0021](adr/0021-open-a-menu-with-a-right-click-on-the-icon.md).
- Credentials live in the Keychain. The web session lives in the persistent `WKWebView` data store.

## Switching between internal and external address

At home the app uses the internal address, away from home the external one, without the user changing anything. The model is the [Home Assistant Companion App](https://companion.home-assistant.io/docs/getting_started/connection-security-level): it detects the home network by Wi-Fi name (SSID), on the Mac also by hardware address for wired connections, and in its most secure mode it uses the unencrypted internal address only there.

### Flow

1. The app watches network changes with `NWPathMonitor` and also checks every time the popover opens.
2. If a home network is defined and the Mac isn't on it, the app unloads a page from the internal address and uses the external one.
3. Otherwise it requests the internal address with a short timeout, for example `/manifest.json`. If Home Assistant answers, the app stays internal, otherwise it switches to the external address.
4. On a switch, the popover reloads the same dashboard view under the other address.
5. The footer shows which connection is active: **local** or **external**.

### Stages

- **MVP:** Reachability check of the internal address, no permissions needed.
- **Stage 2 (version 1.1):** Home network by Wi-Fi name and hardware address. macOS requires location permission to read the Wi-Fi name, and the app asks for it only when the user adds a network. See [ADR 0019](adr/0019-use-the-local-address-only-on-the-home-network.md).

### Notes

- **Two sign-ins:** The browser stores the Home Assistant sign-in per address. Internal and external are two addresses, so the user signs in once for each. First-run setup walks through both.
- **Security:** An unencrypted internal address such as `http://192.168.1.10:8123` can point to a different device on a foreign network. With a home network defined, the app uses the internal address only there.
- **Prefill:** Check whether the app can read the internal and external address from the Home Assistant configuration after the first sign-in.

## Demo mode

App Review has no Home Assistant. The app therefore ships an interactive demo dashboard that runs without a server, credentials, or internet. See [ADR 0006](adr/0006-bundled-offline-demo-dashboard.md).

- First-run setup offers **Try the demo** next to **Connect and sign in**.
- The demo dashboard is a single HTML file with CSS and JavaScript inside the app bundle. The popover loads it like a real dashboard. No local web server.
- Everything reacts instantly. State lives in memory until the app quits.
- A **Demo** badge in the footer makes clear that no real devices are controlled.
- It uses its own design, without the Home Assistant logo or name.

Prototype: [`demo-dashboard/index.html`](../demo-dashboard/index.html). It contains lights with dimming, fans with three speeds, covers that move, a thermostat, a scene, live power figures, a door lock, and a simulated camera.

The demo also produces the App Store screenshots and the landing page images.
