#!/usr/bin/env bash
set -Eeuo pipefail

UUID="proxilens-polkit-hotkey@local"
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ ! -f "${ROOT}/go.mod" && -d "${ROOT}/gnome-extension" ]]; then :; fi
SOURCE="${ROOT}/gnome-extension/${UUID}"
WORK="$(mktemp -d)"
PACKAGE="${WORK}/${UUID}.shell-extension.zip"
TARGET="${HOME}/.local/share/gnome-shell/extensions/${UUID}"

log() { printf '[ProxiLens] %s\\n' "$*"; }
die() { printf '[ProxiLens] ERROR: %s\\n' "$*" >&2; exit 1; }
trap 'rm -rf -- "$WORK"' EXIT

command -v gnome-shell >/dev/null 2>&1 || die "GNOME Shell wurde nicht gefunden."
command -v gnome-extensions >/dev/null 2>&1 || die "gnome-extensions wurde nicht gefunden."
command -v python3 >/dev/null 2>&1 || die "Python 3 wird benötigt."

VERSION="$(gnome-shell --version | awk '{print $3}')"
[[ "${VERSION%%.*}" == "50" ]] || die "Diese Erweiterung unterstützt GNOME 50.x. Gefunden: ${VERSION:-unbekannt}"
[[ -d "$SOURCE" && -s "$SOURCE/metadata.json" && -s "$SOURCE/extension.js" ]] || die "Quellordner oder Erweiterungsdateien fehlen: $SOURCE"

python3 - "$SOURCE/metadata.json" "$UUID" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as f:
    metadata = json.load(f)
if metadata.get("uuid") != sys.argv[2]:
    raise SystemExit("UUID in metadata.json stimmt nicht.")
if "50" not in metadata.get("shell-version", []):
    raise SystemExit("GNOME 50 ist nicht als unterstützte Version eingetragen.")
PY

log "Erstelle GNOME-Erweiterungspaket ..."
gnome-extensions pack "$SOURCE" --force --out-dir="$WORK" ||
    die "GNOME-Erweiterungspaket konnte nicht erstellt werden."
[[ -s "$PACKAGE" ]] || die "Das erzeugte Erweiterungspaket fehlt."

log "Installiere und registriere die Erweiterung im Benutzerprofil ..."
gnome-extensions install --force "$PACKAGE" ||
    die "GNOME konnte die Polkit-Erweiterung nicht installieren."

[[ -s "$TARGET/metadata.json" ]] || die "GNOME hat die Erweiterung nicht im Benutzerprofil installiert."
gnome-extensions enable "$UUID" || die "GNOME konnte die Polkit-Erweiterung nicht aktivieren."

echo
echo "ProxiLens Polkit – Duo-Autowahl wurde installiert und aktiviert."
echo "Unter Wayland bitte abmelden und wieder anmelden."
