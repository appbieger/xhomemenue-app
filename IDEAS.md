# Ideas

Ideas outside the MVP. Nothing here is planned until it moves to the [roadmap](docs/roadmap.md).

## Auto-discovery

Find Home Assistant instances on the local network automatically, like the Home Assistant Companion App does. Home Assistant announces itself via Bonjour (mDNS) as `_home-assistant._tcp`. First-run setup could list the instances it finds, so the user picks one instead of typing an address. Needs the Bonjour service declared in `Info.plist` and the local network permission.
