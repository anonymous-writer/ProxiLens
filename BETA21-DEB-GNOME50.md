# Beta21 – Debian-Paket enthält die Polkit-Hotkey-Erweiterung

## Was geändert wurde

Die GNOME-Shell-50-Erweiterung `proxilens-polkit-hotkey@local` wird jetzt zusätzlich systemweit im Debian-Paket abgelegt:

- `/usr/share/gnome-shell/extensions/proxilens-polkit-hotkey@local/extension.js`
- `/usr/share/gnome-shell/extensions/proxilens-polkit-hotkey@local/metadata.json`

Die Quelldateien bleiben außerdem wie bisher unter `/usr/libexec/proxilens/gnome-extension/` verfügbar, damit das vorhandene benutzerbezogene Installationsskript weiterhin funktioniert.

Das Test-Workflow `test-deb-amd64.yml` prüft nach dem Paketbau ausdrücklich, dass beide Erweiterungsdateien und das Installationsskript im DEB enthalten sind. Fehlt eine Datei, schlägt der Workflow fehl.

## Aktivierung nach DEB-Installation

Das DEB installiert die Erweiterung systemweit, aktiviert sie aber nicht automatisch für alle Benutzer. Das ist absichtlich so: Paketinstallation läuft als root und soll nicht ungefragt GNOME-Einstellungen aller Benutzer ändern.

Nach der Installation in der GNOME-Sitzung als normaler Benutzer ausführen:

```bash
gnome-extensions enable proxilens-polkit-hotkey@local
```

Anschließend unter Wayland ab- und wieder anmelden. Alternativ kann das mitgelieferte Skript aus dem Projekt-/Paketpfad verwendet werden:

```bash
/usr/libexec/proxilens/scripts/install-polkit-hotkey-extension.sh
```

Das Skript installiert die Erweiterung für den aktuellen Benutzer und aktiviert sie.

## GitHub Actions

Auf GitHub den Workflow **Test DEB (AMD64)** manuell über Actions starten. Das erzeugte `.deb` liegt anschließend als Actions-Artefakt vor. Der Workflow baut auf `ubuntu-24.04` und prüft die Paketstruktur; er testet nicht das Laufzeitverhalten innerhalb einer GNOME-Shell-Sitzung.

## Hinweis

Der Workflow ist ausdrücklich ein AMD64-Testpaket. Die bestehende Debian-Regel installiert das PAM-Modul unter dem AMD64-spezifischen Multiarch-Pfad `x86_64-linux-gnu`. Ein ARM64-DEB benötigt dafür eine architekturabhängige Anpassung, bevor es als ARM64-Paket freigegeben wird.
