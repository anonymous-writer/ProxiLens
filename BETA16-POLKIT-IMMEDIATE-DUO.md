# ProxiLens Beta 16 – Polkit Duo sofort starten (Test-Patch)

## Ziel und Umfang

Diese Änderung betrifft ausschließlich den PAM-Dienst `polkit-1`.
Der bestehende sudo-TTY-Sofortpfad (`sudo_immediate_tty`) und der sudo-
Fallbackpfad werden nicht geändert.

Beim Polkit-PAM-Aufruf wird die Verbindung zum root-eigenen Policy-Dienst
zuerst aufgebaut. Damit startet der Duo-Push, bevor PAM die nächste
Eingabe vom Polkit-Agenten anfordert. Anschließend zeigt der vorhandene
Polkit-Agent die PAM-Textmeldung und Eingabeaufforderung:

- `Enter`: auf die laufende Duo-Bestätigung warten
- `P`: Duo-Verbindung schließen und mit `PAM_IGNORE` an `common-auth`
  übergeben (Ubuntu-Passwort)

Der Policy-Dienst beobachtet den Abbruch der authentifizierten Unix-Socket-
Verbindung. Bei EOF wird der Duo-Kontext abgebrochen, damit die Push-Abfrage
nicht bis zum Timeout weiterläuft.

## Wichtige Einschränkung

Dies ist bewusst **kein eigener GTK-Polkit-Agent**. Die vorhandene
Polkit-Agent-Oberfläche zeigt PAM-Textmeldungen und die PAM-Eingabeaufforderung.
Ob der verwendete GNOME-Agent eine leere Eingabe per Enter zulässt und die
Textmeldung wie erwartet darstellt, muss auf dem Zielsystem getestet werden.

Der Policy-Dienst prüft weiterhin den Kernel-Peer (`SO_PEERCRED`) und den
Polkit-Helper. Diese Änderung fügt keinen eigenständigen Freigabe- oder
Grant-Kanal hinzu. Eine Duo-Freigabe erfolgt weiterhin nur über die laufende
PAM-Konversation und deren Antwort `ALLOW`.

## Build auf Ubuntu

Im Projektverzeichnis:

```bash
sudo apt install build-essential libpam0g-dev
make -C pam clean all
```

Oder:

```bash
./scripts/build-pam-module.sh
```

Das Build-Skript kompiliert nur. Es installiert nichts.

## Vor dem Installieren

1. Sicherstellen, dass ein zweiter Administratorzugang oder eine Recovery-
   Möglichkeit verfügbar ist.
2. Bestehende PAM-Datei sichern:
   `sudo cp -a /usr/lib/x86_64-linux-gnu/security/pam_proxilens.so /usr/lib/x86_64-linux-gnu/security/pam_proxilens.so.beta16-backup`
3. Erst nach erfolgreichem Build das Modul manuell kopieren.
4. Eine zweite lokale Sitzung geöffnet lassen. sudo und Polkit getrennt testen.

## Erwarteter Test

`pkexec mc` sollte die Meldung über den bereits gestarteten Duo-Push anzeigen.
Während der Push läuft:
- Enter/leere Eingabe: Duo-Ergebnis abwarten.
- `P`: die ProxiLens-PAM-Regel gibt `PAM_IGNORE` zurück; danach soll
  `common-auth` das Ubuntu-Passwort prüfen.

Bei Duo-Deny, Netzwerkfehler oder Timeout darf es keine Duo-Freigabe geben.
Der Passwortweg ist ausschließlich die explizite Auswahl `P`.

## Rollback

Das gesicherte Modul zurückkopieren und die Polkit-Konfiguration nicht
verändern. Bei PAM-Problemen keine weiteren Tests in der einzigen aktiven
Desktop-Sitzung durchführen.
