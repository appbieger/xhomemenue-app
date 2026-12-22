# XHome Menue user guide

XHome Menue shows your Home Assistant dashboard in the macOS menu bar. Requires macOS 14 Sonoma or later.

> The screenshots in this guide are generated automatically by the UI tests in demo mode (see [ADR 0015](adr/0015-user-guide-with-generated-screenshots.md)). Until a screen is built, its image is missing.

[Deutsche Version](benutzerhandbuch.md)

## Open your dashboard

Click the house icon in the menu bar. The popover opens with your dashboard. Click anywhere outside the popover to close it.

To open it from any app with the keyboard, record a **Keyboard shortcut** in **Settings** under **General**. Pressing it again closes the popover.

Drag the handle at the bottom right to resize the popover.

![Popover with the demo dashboard](screenshots/en-light/01-popover.png)

## Set up the app

When you start XHome Menue for the first time, the setup assistant opens. Use **Back** and **Continue** to move between steps. You can close the assistant at any time and reopen it in **Settings**.

1. **Welcome:** Read what the app does. Choose **Continue**, or **Try the demo** to explore a sample home without a server.

   ![Welcome step](screenshots/en-light/02-setup-welcome.png)

2. **Find Home Assistant:** The app lists the Home Assistant instances on your network. Select yours, or enter the address below the list. macOS asks once for access to your local network.

   ![Found instances](screenshots/en-light/03-setup-find.png)

3. **Certificate:** This step appears only if your Home Assistant uses a self-signed certificate. Check the fingerprint and choose **Trust this certificate**.

   ![Certificate trust dialog](screenshots/en-light/04-setup-certificate.png)

4. **Sign in:** Sign in on the regular Home Assistant page.
5. **Away from home:** Optionally enter your external address, for example from Home Assistant Cloud. Choose **Skip** if you only use the app at home.
6. **Choose a dashboard:** Select the dashboard that opens from the menu bar.

   ![Dashboard choice](screenshots/en-light/05-setup-dashboard.png)

7. **Done:** Turn on **Launch at login** if you like. Then click the icon in the menu bar.

   ![Done step](screenshots/en-light/06-setup-done.png)

## Switch dashboards

Choose a dashboard or view from the picker at the top of the popover. The arrow buttons next to it go back and forward through the pages you visited. Next time you open the popover, it shows the dashboard you used last. To always start on the same dashboard, change **When opening, show** in **Settings**.

To keep dashboards at hand, open one and choose **Add to favorites** in the picker. Your favorites appear below the header, and ⌘1 to ⌘9 switch between them. To remove one, open it and choose **Remove from favorites**.

![Dashboard picker](screenshots/en-light/07-dashboard-picker.png)

## Show your FRITZ!Box and UniFi devices

XHome Menue shows everything on your Home Assistant dashboard, including your FRITZ!Box and your UniFi devices. The app doesn't connect to them directly, you set them up in Home Assistant:

1. In Home Assistant, add the matching integration: [FRITZ!Box Tools](https://www.home-assistant.io/integrations/fritz/) for the router, [FRITZ!SmartHome](https://www.home-assistant.io/integrations/fritzbox/) for smart plugs and thermostats, [UniFi Network](https://www.home-assistant.io/integrations/unifi/) for your network, or [UniFi Protect](https://www.home-assistant.io/integrations/unifiprotect/) for cameras.
2. Put the devices on a dashboard.
3. Choose this dashboard at the top of the popover.

## Settings

Open **Settings** with the gear button in the popover header.

Under **Connection**:

- **Local address** and **External address:** The app uses the local address at home and the external address everywhere else.
- **Home network:** While you're at home, choose **Add current network**. From then on, the app uses the local address only there, so no other device in a foreign network can answer. For the Wi-Fi name, macOS asks for location permission. The app never reads your location. A cable is recognized by its network adapter, so add it only if the adapter stays at home.
- **Trusted certificates:** Review and remove certificates you trusted.

![Connection settings](screenshots/en-light/08-settings.png)

Under **General**:

- **When opening, show:** **Last shown dashboard** or **Always this dashboard**.
- **Popover size:** **Small**, **Medium**, or **Large**. After you dragged the handle, it shows **Custom**.
- **Keyboard shortcut:** Choose **Record** and press a key together with ⌘ or ⌃.
- **Launch at login**
- **Sign out**

![General settings](screenshots/en-light/12-settings-general.png)

## When something goes wrong

The app tells you what happened and what to do next.

| Message | What to do |
| --- | --- |
| Home Assistant isn't reachable | Check that Home Assistant runs and your Mac is online. The app retries automatically. |
| Your Mac isn't on your home network | Enter an external address in **Settings**, or add this network as a home network. If you are at home, check that macOS allows location services for XHome Menue. |
| Sign-in expired | Choose **Sign in again**. |
| This isn't your Home Assistant | You may be on a network with its own login page, for example in a hotel. Open **Settings** to check the address. |
| The dashboard doesn't load | Choose **Reload**. |

![Home Assistant isn't reachable](screenshots/en-light/09-error-unreachable.png)

![Sign-in expired](screenshots/en-light/10-error-sign-in-expired.png)

If nothing is set up yet, the popover offers **Open Settings** and **Try the demo**.

![Empty state](screenshots/en-light/11-empty-state.png)

## Get help

Ask questions in [GitHub Discussions](https://github.com/appbieger/xhomemenue-app/discussions). Report bugs with **Give feedback** in the app or in [GitHub Issues](https://github.com/appbieger/xhomemenue-app/issues).
