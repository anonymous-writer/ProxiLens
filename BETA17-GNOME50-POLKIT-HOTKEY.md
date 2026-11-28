# Beta17 – GNOME 50 Polkit Duo-Hotkey (Teststand)

## Was geändert wurde

- GNOME Shell bleibt der registrierte Polkit-Authentifizierungsagent. Es wird
  **kein zweiter Agent** registriert und keine GNOME-Systemdatei überschrieben.
- Eine separate GNOME-Shell-Erweiterung ergänzt ausschließlich den
  ProxiLens-PAM-Auswahldialog:
  - `P` wird ohne Enter an PAM übermittelt und wählt Ubuntu-Passwort.
  - `Enter` wird ohne weitere Eingabe als „auf Duo warten“ an PAM übermittelt.
- Das PAM-Modul wartet bei `polkit-1` auf `READY` vom Policy-Dienst. Der Dienst
  startet den Duo-Push vor dieser Bestätigung. Dadurch wird der Dialog erst
  nach dem Start des Pushs angezeigt.
- Bei `P` schließt PAM den authentifizierten Socket. Der Policy-Dienst erkennt
  EOF und bricht die Duo-Anfrage ab.
- Der etablierte sudo-Socket-Ablauf bleibt ohne READY-Handshake. Die
  `sudo_immediate_tty()`-Implementierung wurde nicht geändert.

## Wichtige Einschränkung

Dies ist ein **Beta-Teststand**, kein auf deinem Ubuntu-System getesteter Release.
Die Erweiterung hängt sich in die GNOME-Shell-Ereignisweiterleitung ein und
muss in GNOME Shell 50.1 praktisch getestet werden. Falls die Erweiterung nicht
geladen wird, bleibt die normale PAM-Eingabe verfügbar: `P` kann dann
ersatzweise mit Enter abgeschickt werden. Der Duo-/Polkit-Pfad bleibt
fail-closed.

## Build

```bash
./scripts/build-pam-module.sh
go test ./...
go build -o proxilens-policy ./cmd/proxilens-policy
```

Go 1.27 wird laut `go.mod` benötigt.

## Erweiterung nur für den angemeldeten Benutzer installieren

```bash
./scripts/install-polkit-hotkey-extension.sh
```

Danach unter Wayland abmelden und erneut anmelden. Die Erweiterung lässt sich
mit dem Rollback-Skript entfernen:

```bash
./scripts/uninstall-polkit-hotkey-extension.sh
```

## Installation der PAM-/Policy-Änderung

Nicht blind die Dateien einzeln austauschen. PAM-Modul und Policy-Dienst
müssen als zusammengehörige Version installiert werden. Vor einer Installation:

1. Eine zweite Root-Sitzung offen halten.
2. Bestehende PAM-Datei und `/etc/pam.d/polkit-1` sichern.
3. Policy-Dienst aktualisieren und starten.
4. PAM-Modul installieren.
5. Mit einem unkritischen Polkit-Vorgang testen.
6. Erst danach weitere privilegierte Vorgänge testen.

Die vorhandene sudo-Konfiguration nicht verändern. Bei Problemen die zuvor
gesicherten Dateien zurückspielen und die GNOME-Erweiterung deaktivieren.

## Dateien

- `gnome-extension/proxilens-polkit-hotkey@local/`: GNOME-Shell-Erweiterung
- `pam/src/pam_proxilens.c`: READY-Handshake und P/D-Auswahl
- `cmd/proxilens-policy/main.go`: READY nach Start des Duo-Pushs
- `scripts/install-polkit-hotkey-extension.sh`: benutzerspezifische Installation
- `scripts/uninstall-polkit-hotkey-extension.sh`: Rollback der Erweiterung
