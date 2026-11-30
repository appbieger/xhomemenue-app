# 0005. Switch between internal and external address

- Status: Accepted
- Date: 2026-11-30

## Context

Users reach Home Assistant through an internal address at home and an external address elsewhere. The Home Assistant Companion App decides by Wi-Fi name (SSID) and, on the Mac, by hardware address. Reading the Wi-Fi name on macOS requires location permission.

## Decision

- **MVP:** On every network change (`NWPathMonitor`) and every time the popover opens, the app requests the internal address with a short timeout. If Home Assistant answers, it uses the internal address, otherwise the external one.
- **Stage 2:** The user can define a home network by Wi-Fi name and hardware address. When one is defined, the app uses the internal address only on that network.

On a switch, the popover reloads the same view under the other address. The footer shows the active connection.

## Consequences

- The MVP needs no location permission.
- Without a defined home network, an internal address can point to a different device on a foreign network. Stage 2 closes this gap.
- The sign-in is stored per address, so the user signs in once for each address. First-run setup walks through both.
