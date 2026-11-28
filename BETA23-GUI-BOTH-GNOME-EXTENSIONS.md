# Beta23 – GUI-Verwaltung für beide GNOME-Erweiterungen

## Änderung

Die ProxiLens-GUI zeigt und verwaltet jetzt beide GNOME-Shell-Erweiterungen getrennt:

1. **GNOME-Sperrbildschirm – Duo-Entsperrung** (`proxilens-input@local`)
   - eigener Installations-/Aktivierungsstatus
   - eigener Installations- und Entfernen-Button

2. **GNOME Polkit – Duo-Autowahl** (`proxilens-polkit-hotkey@local`)
   - eigener Installations-/Aktivierungsstatus
   - eigener Installations- und Entfernen-Button

Der Wake-Agent bleibt als eigener Abschnitt darunter bestehen.

## Verhalten

- Die GUI prüft für jede UUID separat, ob `metadata.json` systemweit oder im Benutzerprofil vorhanden ist.
- Der Aktivierungsstatus wird separat mit `gnome-extensions list --enabled` geprüft.
- Ist eine Erweiterung installiert, aber deaktiviert, aktiviert der Installieren-Button sie direkt.
- Ist sie nicht installiert, wird das passende Einzelinstallationsskript aufgerufen.
- Entfernen verwendet das passende Deinstallationsskript.

Die Erweiterungs-UUIDs und deren eigentliche Funktion wurden nicht verändert.

## Teststatus

`gofmt` wurde erfolgreich ausgeführt. `go test ./...` konnte in der Erstellungsumgebung nicht laufen, weil Go 1.27.0 automatisch geladen werden müsste und die Umgebung keinen Netzwerkzugriff hat. Der GitHub-Actions-DEB-Workflow sollte nach dem Commit erneut ausgeführt werden.
