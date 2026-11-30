# 0014. Guide first-run setup with an assistant and Bonjour discovery

- Status: Accepted, opening the popover in step 7 superseded by [0016](0016-point-to-the-menu-bar-icon-after-setup.md)
- Date: 2026-11-30

## Context

A single address field assumes the user knows their Home Assistant address and understands what the app does. Many users don't remember the address or port. Home Assistant announces itself on the local network via Bonjour (mDNS) as `_home-assistant._tcp`, which the Home Assistant Companion App uses to find instances automatically.

## Decision

First-run setup is a step-by-step assistant in its own window. Each step has **Back** and **Continue**, the user can close the assistant at any time and reopen it from Settings. Progress is kept until setup is complete.

1. **Welcome:** One sentence on what the app does, a picture of the popover under the menu bar, **Continue**, and **Try the demo**.
2. **Find Home Assistant:** The app browses for `_home-assistant._tcp` and lists the instances it finds with name and address. The user picks one or chooses **Enter address manually**. If none is found after a few seconds, the app says so and offers manual entry. The address is checked as described in [ADR 0012](0012-connection-errors-and-certificate-trust.md) and [the sign-in edge cases](../sign-in-edge-cases.md).
3. **Certificate:** Only if the certificate isn't trusted, the trust dialog from ADR 0012.
4. **Sign in:** The Home Assistant sign-in page in a web view.
5. **Away from home (optional):** External address, prefilled from the Home Assistant configuration if available. **Skip** is allowed. If an external address is entered, the user signs in there too.
6. **Choose a dashboard:** List of dashboards and views (see [ADR 0013](0013-remember-dashboard-and-handle-runtime-errors.md)).
7. **Done:** Shows where the menu bar icon is, offers **Launch at login**, and opens the popover.

Bonjour discovery needs `NSBonjourServices` with `_home-assistant._tcp` and an `NSLocalNetworkUsageDescription` in German and English in `Info.plist`. The app asks for local network access only when the user reaches step 2.

## Consequences

- Most users connect without typing an address.
- The welcome step explains the app before asking for anything.
- The local network permission prompt appears in context, so users understand why it's needed.
- The assistant is more code than a single form. Every step needs a UI test in demo mode and snapshot tests in both languages and themes.
