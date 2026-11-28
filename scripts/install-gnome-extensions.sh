#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ ! -f "${ROOT}/go.mod" && -f "${ROOT}/source/go.mod" ]]; then ROOT="${ROOT}/source"; fi
EXT_ROOT="${ROOT}/gnome-extension"
EXTENSIONS=(
  "proxilens-input@local"
  "proxilens-polkit-hotkey@local"
)

die() { printf '[ProxiLens] ERROR: %s\\n' "$*" >&2; exit 1; }

command -v gnome-shell >/dev/null 2>&1 || die "GNOME Shell wurde nicht gefunden."
command -v gnome-extensions >/dev/null 2>&1 || die "gnome-extensions wurde nicht gefunden."
command -v python3 >/dev/null 2>&1 || die "Python 3 wird benötigt."

VERSION="$(gnome-shell --version | awk '{print $3}')"
[[ "${VERSION%%.*}" == "50" ]] || die "GNOME Shell 50.x erforderlich; gefunden: ${VERSION:-unbekannt}"

for UUID in "${EXTENSIONS[@]}"; do
    SOURCE="${EXT_ROOT}/${UUID}"
    TARGET="${HOME}/.local/share/gnome-shell/extensions/${UUID}"
    [[ -s "${SOURCE}/metadata.json" && -s "${SOURCE}/extension.js" ]] || die "Quelldateien fehlen: ${SOURCE}"
    python3 - "${SOURCE}/metadata.json" "${UUID}" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as f:
    data = json.load(f)
if data.get("uuid") != sys.argv[2]:
    raise SystemExit("UUID in metadata.json stimmt nicht.")
if "50" not in data.get("shell-version", []):
    raise SystemExit("GNOME 50 fehlt in shell-version.")
PY
    mkdir -p "${TARGET}"
    install -m 0644 "${SOURCE}/extension.js" "${TARGET}/extension.js"
    install -m 0644 "${SOURCE}/metadata.json" "${TARGET}/metadata.json"
    gnome-extensions enable "${UUID}"
    printf '[ProxiLens] Installiert und aktiviert: %s (%s)\\n' \
        "$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["name"])' "${SOURCE}/metadata.json")" "${UUID}"
done

echo
echo "Beide ProxiLens-GNOME-Erweiterungen sind für diesen Benutzer aktiviert."
echo "Unter Wayland bitte abmelden und erneut anmelden."
