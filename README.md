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
- **Build from source:** Free. Clone this repository and build it with Xcode. See [Build from source](#build-from-source).

## Build from source

Requires Xcode 27. Open `XHomeMenue.xcodeproj`, select the **XHomeMenue** scheme, and press **Run**. The app appears in the menu bar, not in the Dock.

### Tests

Run all tests with **Product > Test** or:

```sh
xcodebuild test -project XHomeMenue.xcodeproj -scheme XHomeMenue -destination platform=macOS
```

Record new snapshot reference images only for intended UI changes, on the macOS version of the CI runner (see the `runner` input of the [shared tests workflow](https://github.com/appbieger/mac-app-kit/blob/v1/.github/workflows/tests.yml)). The sandboxed app can't write them, so recording runs without entitlements. The test run reports a failure while recording:

```sh
TEST_RUNNER_SNAPSHOT_TESTING_RECORD=all xcodebuild test -project XHomeMenue.xcodeproj -scheme XHomeMenue -destination platform=macOS -only-testing:XHomeMenueSnapshotTests CODE_SIGN_ENTITLEMENTS=
```

### App Store screenshots

Run `fastlane/store-screenshots.sh` on a Mac with a Retina display after visible UI changes and check the images in `fastlane/store/` (see [ADR 0017](docs/adr/0017-compose-app-store-screenshots-locally.md)).

## Feedback

Report bugs and request features in [GitHub Issues](https://github.com/appbieger/xhomemenue-app/issues). Ask setup questions in [GitHub Discussions](https://github.com/appbieger/xhomemenue-app/discussions). There is no email support.

## Documentation

- [User guide](docs/user-guide.md) · [Benutzerhandbuch](docs/benutzerhandbuch.md)
- [Roadmap](docs/roadmap.md)
- [Architecture](docs/architecture.md)
- [Architecture decision records](docs/adr/)
- [Demo dashboard prototype](demo-dashboard/index.html)

## License

The source code is licensed under the [MIT License](LICENSE).

The name "XHome Menue" and the app icon are **not** covered by the MIT License. You may not use them to publish or distribute your own build of this app, for example in the Mac App Store.

XHome Menue is an independent project and isn't affiliated with or endorsed by the Home Assistant project or Nabu Casa.
