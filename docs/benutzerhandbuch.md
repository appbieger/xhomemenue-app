# XHome Menue Benutzerhandbuch

XHome Menue zeigt dein Home-Assistant-Dashboard in der macOS-Menüleiste. Voraussetzung ist macOS 14 Sonoma oder neuer.

> Die Screenshots in diesem Handbuch erzeugen die UI-Tests automatisch im Demo-Modus (siehe [ADR 0015](adr/0015-user-guide-with-generated-screenshots.md)). Solange ein Screen noch nicht gebaut ist, fehlt sein Bild.

[English version](user-guide.md)

## Dashboard öffnen

Klicke auf das Haus-Symbol in der Menüleiste. Das Popover öffnet sich mit deinem Dashboard. Ein Klick außerhalb des Popovers schließt es.

Willst du es aus jeder App mit der Tastatur öffnen, nimm in den **Einstellungen** unter **Allgemein** ein **Tastenkürzel** auf. Drückst du es noch einmal, schließt sich das Popover.

Zieh am Griff unten rechts, um die Größe des Popovers zu ändern.

![Popover mit dem Demo-Dashboard](screenshots/de-light/01-popover.png)

## App einrichten

Beim ersten Start öffnet sich der Einrichtungsassistent. Mit **Zurück** und **Weiter** wechselst du zwischen den Schritten. Du kannst den Assistenten jederzeit schließen und in den **Einstellungen** wieder öffnen.

1. **Willkommen:** Lies, was die App macht. Wähle **Weiter** oder **Demo ausprobieren**, um ein Beispiel-Zuhause ohne Server zu erkunden.

   ![Schritt Willkommen](screenshots/de-light/02-setup-welcome.png)

2. **Home Assistant finden:** Die App listet die Home-Assistant-Instanzen in deinem Netzwerk. Wähle deine aus oder gib die Adresse unter der Liste ein. macOS fragt einmal nach dem Zugriff auf dein lokales Netzwerk.

   ![Gefundene Instanzen](screenshots/de-light/03-setup-find.png)

3. **Zertifikat:** Dieser Schritt erscheint nur, wenn dein Home Assistant ein selbstsigniertes Zertifikat nutzt. Prüfe den Fingerabdruck und wähle **Diesem Zertifikat vertrauen**.

   ![Dialog für das Zertifikat](screenshots/de-light/04-setup-certificate.png)

4. **Anmelden:** Melde dich auf der normalen Home-Assistant-Seite an.
5. **Unterwegs:** Trag bei Bedarf deine externe Adresse ein, zum Beispiel von Home Assistant Cloud. Wähle **Überspringen**, wenn du die App nur zu Hause nutzt.
6. **Dashboard wählen:** Wähle das Dashboard, das sich aus der Menüleiste öffnet.

   ![Dashboard wählen](screenshots/de-light/05-setup-dashboard.png)

7. **Fertig:** Schalte bei Bedarf **Beim Anmelden starten** ein. Klicke danach auf das Symbol in der Menüleiste.

   ![Schritt Fertig](screenshots/de-light/06-setup-done.png)

## Dashboard wechseln

Wähle oben im Popover ein Dashboard oder eine Ansicht aus. Mit den Pfeilen daneben gehst du durch die besuchten Seiten vor und zurück. Beim nächsten Öffnen zeigt das Popover das zuletzt genutzte Dashboard. Soll es immer mit demselben Dashboard starten, ändere **Beim Öffnen anzeigen** in den **Einstellungen**.

Damit du wichtige Dashboards schnell erreichst, öffne eines und wähle in der Auswahl **Zu Favoriten hinzufügen**. Deine Favoriten stehen unter der Kopfzeile, mit ⌘1 bis ⌘9 wechselst du zwischen ihnen. Zum Entfernen öffne das Dashboard und wähle **Aus Favoriten entfernen**.

![Dashboard-Auswahl](screenshots/de-light/07-dashboard-picker.png)

## FRITZ!Box und UniFi anzeigen

XHome Menue zeigt alles, was auf deinem Home-Assistant-Dashboard liegt, also auch deine FRITZ!Box und deine UniFi-Geräte. Die App verbindet sich nicht direkt mit ihnen, die Einrichtung passiert in Home Assistant:

1. Füge in Home Assistant die passende Integration hinzu: [FRITZ!Box Tools](https://www.home-assistant.io/integrations/fritz/) für den Router, [FRITZ!SmartHome](https://www.home-assistant.io/integrations/fritzbox/) für Steckdosen und Thermostate, [UniFi Network](https://www.home-assistant.io/integrations/unifi/) für dein Netzwerk oder [UniFi Protect](https://www.home-assistant.io/integrations/unifiprotect/) für Kameras.
2. Leg die Geräte auf ein Dashboard.
3. Wähle dieses Dashboard oben im Popover aus.

## Einstellungen

Öffne die **Einstellungen** mit dem Zahnrad oben im Popover.

Unter **Verbindung**:

- **Lokale Adresse** und **Externe Adresse:** Zu Hause nutzt die App die lokale Adresse, sonst die externe.
- **Heimnetz:** Wähle zu Hause **Aktuelles Netzwerk hinzufügen**. Ab dann nutzt die App die lokale Adresse nur noch dort, und in einem fremden Netz kann kein anderes Gerät antworten. Für den WLAN-Namen fragt macOS nach der Ortungsberechtigung. Die App fragt deinen Standort nie ab. Ein Kabel erkennt die App am Netzwerkadapter, trag es also nur ein, wenn der Adapter zu Hause bleibt.
- **Vertraute Zertifikate:** Zertifikate prüfen und entfernen, denen du vertraut hast.

![Einstellungen für die Verbindung](screenshots/de-light/08-settings.png)

Unter **Allgemein**:

- **Beim Öffnen anzeigen:** **Zuletzt angezeigtes Dashboard** oder **Immer dieses Dashboard**.
- **Größe des Popovers:** **Klein**, **Mittel** oder **Groß**. Hast du am Griff gezogen, steht hier **Eigene**.
- **Tastenkürzel:** Wähle **Aufnehmen** und drücke eine Taste zusammen mit ⌘ oder ⌃.
- **Beim Anmelden starten**
- **Abmelden**

![Allgemeine Einstellungen](screenshots/de-light/12-settings-general.png)

## Wenn etwas nicht klappt

Die App sagt dir, was passiert ist und was du tun kannst.

| Meldung | Was du tust |
| --- | --- |
| Home Assistant ist nicht erreichbar | Prüfe, ob Home Assistant läuft und dein Mac online ist. Die App versucht es automatisch erneut. |
| Dein Mac ist nicht in deinem Heimnetz | Trage in den **Einstellungen** eine externe Adresse ein oder füge dieses Netzwerk als Heimnetz hinzu. Bist du zu Hause, prüfe, ob macOS XHome Menue die Ortungsdienste erlaubt. |
| Anmeldung abgelaufen | Wähle **Erneut anmelden**. |
| Das ist nicht dein Home Assistant | Du bist vielleicht in einem Netzwerk mit eigener Anmeldeseite, zum Beispiel im Hotel. Prüfe die Adresse in den **Einstellungen**. |
| Das Dashboard lädt nicht | Wähle **Neu laden**. |

![Home Assistant ist nicht erreichbar](screenshots/de-light/09-error-unreachable.png)

![Anmeldung abgelaufen](screenshots/de-light/10-error-sign-in-expired.png)

Ist noch nichts eingerichtet, bietet das Popover **Einstellungen öffnen** und **Demo ausprobieren** an.

![Leerer Zustand](screenshots/de-light/11-empty-state.png)

## Hilfe

Stell Fragen in den [GitHub Discussions](https://github.com/appbieger/xhomemenue-app/discussions). Melde Fehler über **Feedback geben** in der App oder in den [GitHub Issues](https://github.com/appbieger/xhomemenue-app/issues).
