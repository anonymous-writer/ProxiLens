# Beta22 – Beide GNOME-Shell-Erweiterungen im DEB

## Enthaltene Erweiterungen

1. **ProxiLens Bildschirmsperre – Duo-Entsperrung**
   - UUID bleibt `proxilens-input@local`
   - Fügt die Duo-Schaltfläche und Statusanzeige zum GNOME-Sperrbildschirm hinzu.

2. **ProxiLens Polkit – Duo-Autowahl**
   - UUID bleibt `proxilens-polkit-hotkey@local`
   - Wählt Duo im ProxiLens-Polkit-Dialog nach 2,5 Sekunden automatisch; P wählt innerhalb dieses Zeitfensters Ubuntu-Passwort.

Die Anzeigenamen wurden verständlicher gemacht. Die UUIDs wurden bewusst nicht geändert, damit vorhandene GNOME-Einstellungen, Aktivierungen und Skripte kompatibel bleiben.

## DEB-Installation

Beide Erweiterungen werden systemweit unter `/usr/share/gnome-shell/extensions/` installiert. Das DEB aktiviert sie nicht automatisch für Benutzer.

Nach Installation des Pakets als betroffener Desktop-Benutzer ausführen:

```bash
/usr/libexec/proxilens/scripts/install-gnome-extensions.sh
```

Das Skript prüft GNOME Shell 50, kopiert beide Erweiterungen in das Benutzerprofil und aktiviert beide UUIDs. Danach unter Wayland ab- und wieder anmelden.

Zum Entfernen aus dem Benutzerprofil:

```bash
/usr/libexec/proxilens/scripts/uninstall-gnome-extensions.sh
```

Die bisherigen Einzelinstallationsskripte bleiben erhalten.

## GitHub Actions

`test-deb-amd64.yml` prüft jetzt, dass beide Erweiterungen und das kombinierte Installationsskript im erzeugten DEB enthalten sind.
