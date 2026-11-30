# Sign-in edge cases

Every case below needs defined behavior and a test (unit test for the logic, UI test where noted). Messages are localized in German and English. Related decisions: [ADR 0012](adr/0012-connection-errors-and-certificate-trust.md) and [ADR 0013](adr/0013-remember-dashboard-and-handle-runtime-errors.md).

## Address input

| Case | Expected behavior |
| --- | --- |
| Empty field | **Connect** is disabled |
| Leading or trailing spaces | Trimmed |
| No scheme, for example `homeassistant.local:8123` | `http://` is added |
| No port | Kept as entered, no port guessed |
| Path, query, or fragment, for example `…/lovelace/0?kiosk` | Removed, only scheme, host, and port remain |
| Trailing slash | Removed |
| Upper case in host | Lowercased |
| IPv4 address | Accepted |
| IPv6 address, for example `http://[fd00::10]:8123` | Accepted with brackets |
| `.local` host name | Accepted, resolved through Bonjour |
| Unsupported scheme, for example `ftp://` | Error: invalid address |
| Invalid characters or port out of range | Error: invalid address, with an example |

## Reaching the server

| Case | Expected behavior |
| --- | --- |
| Host doesn't resolve | Error: host not found |
| Connection refused | Error: no answer, check that Home Assistant runs and the port is right |
| Timeout | Same error after a fixed timeout, with **Try again** |
| No network at all | Error: Mac is offline, retry when the network returns |
| Local network permission denied | Explain the macOS setting and how to allow it |
| Server answers, but isn't Home Assistant | Error: not Home Assistant |
| HTTP redirects to HTTPS | Follow it and store the HTTPS address |
| Redirect to a different host | Don't follow silently, ask the user |
| Captive portal or hotel Wi-Fi login page | Error: not Home Assistant |
| Home Assistant still starting (HTTP 502 or 503) | Message: Home Assistant is starting, retry automatically |
| Home Assistant onboarding not finished | Message: finish setup in the browser first |

## Certificates

| Case | Expected behavior |
| --- | --- |
| Valid certificate | Connect without prompt |
| Self-signed certificate | Trust dialog with fingerprint, see ADR 0012 |
| Expired certificate | Error, trust only after explicit confirmation |
| Host name mismatch | Error, trust only after explicit confirmation |
| Trusted certificate changes | Warn again, don't connect until confirmed |
| User removes trust in Settings | Next connection shows the trust dialog again |

## Signing in

| Case | Expected behavior |
| --- | --- |
| Correct credentials | Signed in, dashboard list loads |
| Wrong credentials | Home Assistant shows its own error, the app stays on the sign-in page |
| Two-factor authentication | The Home Assistant page handles it, the app waits |
| User closes or cancels sign-in | Back to setup with **Sign in** |
| Sign-in via trusted networks auth provider | Works without password |
| Extra authentication in front, for example a reverse proxy login | The page is shown, sign-in continues after it |
| Sign-in takes very long | No timeout while the user is on the sign-in page |
| Internal and external address | Sign in once per address, setup walks through both |
| User without admin rights | Dashboard list may be limited, check what the API returns and show the dashboards the user can open |

## After signing in

| Case | Expected behavior |
| --- | --- |
| Session expired or token revoked | "Sign-in expired" with **Sign in again** |
| User deleted or password changed | Same as expired session |
| Home Assistant restarted | Reconnect automatically |
| Address changed in Settings | Old session isn't reused for the new address |
| **Sign out** in Settings | Web session and stored data for this instance are removed |
| App updated or Mac restarted | Session is still there |
