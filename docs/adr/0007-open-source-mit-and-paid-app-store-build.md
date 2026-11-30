# 0007. Open source under MIT, paid build in the Mac App Store

- Status: Accepted
- Date: 2026-11-30

## Context

The Home Assistant community values open source. At the same time, a signed build with automatic updates is a real convenience that some users pay for.

## Decision

- The source code is public on GitHub under the MIT License.
- A signed build is sold in the Mac App Store as a one-time purchase, as an update to the existing XHome Menue listing.
- The name "XHome Menue" and the app icon aren't covered by the MIT License, as stated in the README.

## Consequences

- Anyone can build the app for free from source.
- Others may reuse the code, but not publish it under the XHome Menue name and icon.
- The repository must never contain credentials or private data.
