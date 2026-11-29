# Beta24 – DEB-Installationskorrekturen

## Analyse des hochgeladenen DEB

Das geprüfte `ProxiLens-v2.1.0-beta.2-linux-amd64.deb` enthält bereits:

- beide GNOME-Erweiterungen unter `/usr/share/gnome-shell/extensions/<UUID>/`
- beide Erweiterungsquellen unter `/usr/libexec/proxilens/gnome-extension/<UUID>/`
- `pam_proxilens.so` unter `/usr/lib/x86_64-linux-gnu/security/`
- `proxilens-policy` unter `/usr/libexec/proxilens/`
- `proxilens-policy.service` unter `/usr/lib/systemd/system/`
- die Polkit-PAM- und GNOME-Installationsskripte unter `/usr/libexec/proxilens/scripts/`

Die Dateien fehlen also nicht im untersuchten DEB. Die Fehler entstehen beim Registrieren/Aktivieren der systemweit paketierten GNOME-Erweiterung und möglicherweise beim Zeitpunkt, zu dem der Policy-Socket nach dem Dienststart geprüft wird.

## Änderungen in Beta24

1. `scripts/install-polkit-hotkey-extension.sh`
   - nutzt nun `gnome-extensions pack` und `gnome-extensions install --force`, wie der Sperrbildschirm-Installer.
   - installiert/registriert die Erweiterung im Benutzerprofil und aktiviert sie.
2. `internal/app/dashboard.go`
   - Installieren/Aktivieren ruft immer das passende GNOME-Installationsskript auf.
   - Die GUI versucht nicht mehr, eine nur systemweit vorhandene Erweiterung direkt mit `gnome-extensions enable` zu aktivieren. Das vermeidet den Fehler „Erweiterung existiert nicht“, wenn die laufende Shell die neue Systemkopie noch nicht eingelesen hat.
3. `scripts/install-polkit-pam-proxilens.sh`
   - wartet bis zu 5 Sekunden auf den Socket nach dem Start des Policy-Dienstes.
   - wenn der Socket fehlt, gibt es jetzt systemctl-Status und Journalmeldungen aus.

## Unverändert

- `sudo`-PAM-Installationsskript und sudoers
- Duo-Client und Policy-Authentifizierungslogik
- die beiden GNOME-Erweiterungs-UUIDs und deren Funktion

## Hinweis zur Duo-Konfiguration

Das DEB enthält absichtlich keine `/etc/proxilens/duo.conf` mit Zugangsdaten. Vor der Polkit-PAM-Integration muss die Duo-Konfiguration über die ProxiLens-GUI synchronisiert werden. Der Policy-Dienst kann ohne root-eigene Duo-Konfiguration den Socket nicht bereitstellen.

## Teststatus

Die Paketliste des hochgeladenen DEB wurde mit `dpkg-deb --contents` geprüft. Die Shell-Skripte wurden syntaktisch geprüft. Der vollständige Go-/Debian-Build muss durch GitHub Actions erfolgen.
