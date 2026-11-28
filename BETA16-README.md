# Beta 16 – Polkit Duo sofort

Beta 16 ändert den Polkit-PAM-Ablauf: Die Verbindung zum Policy-Dienst wird
vor der PAM-Eingabeaufforderung aufgebaut, sodass Duo bereits läuft, wenn der
Dialog die Auswahl anzeigt. `P` schließt die Verbindung und übergibt an
`common-auth`; Enter/leere Eingabe wartet auf Duo. Der Policy-Dienst bricht
seine Duo-Abfrage bei geschlossenem PAM-Socket ab.

Der sudo-Pfad wird nicht geändert.

Build und Test: siehe `BETA16-POLKIT-IMMEDIATE-DUO.md`.
Dies ist ein Test-Patch, kein fertig validiertes Release. Auf dem Zielsystem
kompilieren und zuerst in einer abgesicherten Testsitzung prüfen.
