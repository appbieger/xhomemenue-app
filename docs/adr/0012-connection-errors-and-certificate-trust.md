# 0012. Handle connection errors and trust self-signed certificates per host

- Status: Accepted
- Date: 2026-11-30

## Context

Connecting to Home Assistant fails in many ways: a typo in the address, a missing port or scheme, a host that doesn't resolve, a server that doesn't answer, a server that isn't Home Assistant, or a TLS certificate the system doesn't trust. Many Home Assistant instances use a self-signed certificate or a certificate for a different host name. Users must be able to connect to those instances, but the app must not silently accept any certificate.

## Decision

### Address input

- The app normalizes what the user types: adds `http://` when no scheme is given, keeps an explicit port, removes trailing slashes and paths.
- Before signing in, the app checks the address: it must resolve, answer, and identify as Home Assistant (for example by requesting `/manifest.json`).

### Error states

Each failure gets its own localized message (German and English) with a concrete next step, never a raw system error:

| Failure | Message tells the user |
| --- | --- |
| Invalid address | The format is wrong, with an example of a valid address |
| Host not found | The name doesn't resolve, check spelling or network |
| No answer or timeout | Home Assistant doesn't respond, check that it runs and the port is right |
| Not Home Assistant | Something answers, but it isn't Home Assistant |
| Untrusted certificate | The certificate isn't trusted, with the option below |
| Expired certificate | The certificate has expired |
| Host name mismatch | The certificate belongs to a different host |
| Sign-in failed or cancelled | Sign-in didn't complete, try again |

### Untrusted and self-signed certificates

- When a certificate isn't trusted by the system, the app shows a native dialog with the host name, the certificate's subject, its validity period, and its SHA-256 fingerprint.
- The user can choose **Trust this certificate**. The app then stores the fingerprint for exactly this host and port.
- From then on, the app accepts only a certificate with that exact fingerprint for that host. If the fingerprint changes, the app warns again and doesn't connect until the user confirms.
- Trusted fingerprints can be reviewed and removed in Settings.
- The same check applies to the web view (`WKNavigationDelegate` authentication challenges) and to the app's own requests (`URLSession` delegate).
- The app never disables certificate validation globally and never trusts a certificate without the user's confirmation.

### Tests

All of the above is core logic with unit tests: address normalization, error classification for every row of the table, fingerprint storage, matching, and change detection. Certificate handling is tested with test certificates in the test bundle, never with real hosts.

## Consequences

- Users with self-signed certificates can connect after one deliberate confirmation.
- A changed certificate, which can mean an attack or a renewed certificate, is never accepted silently.
- Connections over plain HTTP to local addresses need App Transport Security exceptions for local networking and web content. Those exceptions are documented in the Xcode project and kept as narrow as possible.
