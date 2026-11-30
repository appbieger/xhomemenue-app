<p align="center"><img src="assets/icon.png" width="128" alt="XHome Menue icon"></p>

# XHome Menue

XHome Menue puts your Home Assistant dashboard in the macOS menu bar. Click the icon and the dashboard you picked opens in a compact popover: your home overview, your cameras, or any other view from the Home Assistant sidebar.

The app doesn't rebuild your controls. It shows the real Home Assistant frontend, so every card you already use works, including cameras and custom cards from HACS.

> **Status:** In development. The first version isn't released yet.

## Features (first version)

- One click on the menu bar icon opens your dashboard, a click outside closes it.
- Shows only the dashboard content, without the Home Assistant header and sidebar.
- Pick the start dashboard from a list of your dashboards and views.
- Three popover sizes: small, medium, and large.
- Switches between your internal and external address automatically.
- Built-in offline demo, so you can try the app without a Home Assistant server.
- Launch at login.

## Get the app

Requires macOS 14 Sonoma or later.

- **Mac App Store:** A signed build with automatic updates will be available as a paid download.
- **Build from source:** Free. Clone this repository and build it with Xcode. Build instructions follow with the first version.

## Feedback

Report bugs and request features in [GitHub Issues](https://github.com/appbieger/xhomemenue-app/issues). Ask setup questions in [GitHub Discussions](https://github.com/appbieger/xhomemenue-app/discussions). There is no email support.

## Documentation

- [Roadmap](docs/roadmap.md)
- [Architecture](docs/architecture.md)
- [Architecture decision records](docs/adr/)
- [Demo dashboard prototype](demo-dashboard/index.html)

## License

The source code is licensed under the [MIT License](LICENSE).

The name "XHome Menue" and the app icon are **not** covered by the MIT License. You may not use them to publish or distribute your own build of this app, for example in the Mac App Store.

XHome Menue is an independent project and isn't affiliated with or endorsed by the Home Assistant project or Nabu Casa.
