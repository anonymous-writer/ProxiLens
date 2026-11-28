# Beta20 – Polkit: Duo automatisch, P als kurze Ausweichoption

## Zielverhalten

- Der Policy-Dienst startet Duo wie bisher und sendet `READY` erst nach erfolgreicher Annahme durch Duo.
- GNOME Shell erkennt den fokussierten ProxiLens-PAM-Dialog.
- Nach einer Auswahlfrist von 2,5 Sekunden sendet die Erweiterung automatisch `D` an den vorhandenen PAM-Auswahldialog.
- Wird innerhalb dieser Frist `P` gedrückt, sendet die Erweiterung sofort `P`; PAM schließt die Duo-Verbindung und fällt auf `common-auth` (Ubuntu-Passwort) zurück.
- Enter oder D wählen Duo sofort.
- Nach Ablauf der Frist wartet PAM nur noch auf das Duo-Ergebnis. `P` ist dann absichtlich nicht mehr aktiv.

## Geänderte Dateien

- `gnome-extension/proxilens-polkit-hotkey@local/extension.js`: überwacht den fokussierten ProxiLens-Eintrag, wählt Duo nach 2,5 Sekunden automatisch und lässt P innerhalb dieses kurzen Zeitfensters als Passwort-Fallback zu.
- `pam/src/pam_proxilens.c`: aktualisiert nur den Hinweistext des Polkit-Auswahldialogs. Socket-Protokoll, PAM-Entscheidung und sudo-TTY-Pfad bleiben unverändert.

Der Policy-Dienst und der Duo-Client wurden nicht geändert.

## Installation und Test

1. PAM-Modul mit `./scripts/build-pam-module.sh` bauen.
2. GNOME-Erweiterung mit `./scripts/install-polkit-hotkey-extension.sh` aktualisieren.
3. Unter Wayland vollständig abmelden und erneut anmelden, damit GNOME Shell die Erweiterung neu lädt.
4. PAM-Modul gemäß lokaler Installationsroutine aktualisieren.
5. Mit `pkexec /usr/bin/id` testen: ohne Tastendruck sollte nach Genehmigung des Duo-Pushs automatisch `uid=0(root)` erscheinen. Innerhalb der ersten 2,5 Sekunden P drücken sollte auf Ubuntu-Passwort wechseln. Danach ist P absichtlich nicht mehr verfügbar.

## Sicherheit und Grenzen

Die Erweiterung erteilt keine Berechtigung. Sie sendet lediglich die bereits vom PAM-Modul erwartete Auswahl `D` oder `P`; die eigentliche Authentifizierungsentscheidung trifft weiterhin PAM anhand der Socket-Antwort des root-eigenen Policy-Dienstes. Wenn die Erweiterung nicht geladen ist, bleibt der manuelle Dialog mit Enter/D als Fallback bestehen.

## Teststatus

Quellcodeänderung eingearbeitet. Ein Test innerhalb einer laufenden GNOME Shell 50.1-Sitzung ist in dieser Erstellungsumgebung nicht möglich und muss auf dem Zielsystem erfolgen.
