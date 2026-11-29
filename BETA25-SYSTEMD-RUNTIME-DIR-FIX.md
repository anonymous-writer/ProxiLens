# Beta25 – Policy-Dienst Runtime-Verzeichnis

## Diagnose

Auf dem betroffenen Rechner scheitert `proxilens-policy.service` mit:

- `status=226/NAMESPACE`
- `Failed to set up mount namespacing: /run/proxilens-policy: No such file or directory`

Die Unit enthielt `ReadWritePaths=/run/proxilens-policy`, aber systemd legt dadurch das Verzeichnis nicht an. Beim Aufbau der Sandbox/Mount-Namespace schlägt der Dienst deshalb fehl, bevor das Go-Programm startet. Der Socket kann folglich nicht entstehen.

## Korrektur

In `packaging/systemd/system/proxilens-policy.service` sind ergänzt:

```ini
RuntimeDirectory=proxilens-policy
RuntimeDirectoryMode=0755
```

Systemd legt damit `/run/proxilens-policy` vor dem Start und vor dem Namespace-Setup an. Der Policy-Daemon kann darin `auth.sock` erzeugen. Das Verzeichnis wird beim Stoppen des Dienstes von systemd verwaltet.

Der bestehende Schutz `ProtectSystem=strict`, `ProtectHome=true` und `ReadWritePaths=/run/proxilens-policy` bleibt erhalten.

## Prüfung

Der GitHub-Workflow prüft zusätzlich, dass die beiden RuntimeDirectory-Einstellungen tatsächlich im gebauten DEB-Servicefile enthalten sind.
