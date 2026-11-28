# Beta18 – Polkit/Duo-Handshake

## Änderung

Der Policy-Dienst sendet `READY` für `polkit-1` nicht mehr unmittelbar nach dem Start eines Duo-Goroutines. `READY` wird nun über den bereits vorhandenen Duo-Progress-Callback erst dann gesendet, wenn `POST /auth/v2/auth` erfolgreich war und Duo eine gültige Transaktions-ID zurückgegeben hat.

Damit wird die Polkit-Auswahl erst angezeigt, wenn Duo den Push-Request tatsächlich angenommen hat. Scheitert der Request davor, erhält PAM kein `READY` und kann nicht fälschlich den Eindruck vermitteln, der Push sei gestartet.

## Verhalten

- Polkit: Duo-Push wird gestartet; `READY` erst nach bestätigter Annahme durch Duo.
- `P`: Wechsel zum Ubuntu-Passwort bleibt unverändert.
- Enter: wartet weiterhin auf die Duo-Entscheidung.
- Duo-Allow: Policy-Dienst sendet `ALLOW`.
- sudo: bestehender TTY-/Hotkey-Pfad und PAM-Verhalten bleiben unverändert.

## Prüfung

`gofmt` wurde auf `cmd/proxilens-policy/main.go` ausgeführt. `go test ./...` konnte in der Erstellungsumgebung nicht ausgeführt werden, da das Projekt Go 1.27.0 anfordert und der Download der Toolchain wegen fehlender Netzwerkverbindung scheiterte.
