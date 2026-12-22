# 0019. Use the local address only on the home network

- Status: Accepted
- Date: 2026-12-22

## Context

[ADR 0005](0005-internal-external-address-switching.md) plans a home network defined by Wi-Fi name and hardware address. Without one, the app contacts the internal address in every network, where a different device can answer. macOS reveals the Wi-Fi name only to apps with location permission.

## Decision

- The user can add the current network in **Settings**: a Wi-Fi by its name, a cable by the hardware address of the Mac's network adapter, like the Home Assistant Companion App.
- With at least one home network, the app contacts the internal address only there. Without one, nothing changes.
- Away from home, the app unloads a page from the internal address, so it doesn't reconnect in a foreign network. Without an external address, it shows an error of its own.
- The app asks for location permission only when the user adds a network while on Wi-Fi. It needs the entitlement `com.apple.security.personal-information.location`. It never requests a location.
- If macOS doesn't reveal the Wi-Fi name, the app treats the network as foreign.
- Signing out also removes the home networks, because they belong to the instance.

## Consequences

- The gap named in ADR 0005 is closed for users who define a home network.
- A Wi-Fi name isn't proof: another network can use the same name. Only HTTPS protects against that.
- An adapter that the user carries along counts as home everywhere.
- With a VPN into the home network, the app uses the external address, because the Mac isn't on the home network.
- App Review sees a location permission, so the review notes explain it.
