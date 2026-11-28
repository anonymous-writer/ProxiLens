#!/usr/bin/env bash
set -euo pipefail

UUID="proxilens-polkit-hotkey@local"
SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)/gnome-extension/${UUID}"
TARGET_DIR="${HOME}/.local/share/gnome-shell/extensions/${UUID}"

if [[ ! -f "${SOURCE_DIR}/extension.js" || ! -f "${SOURCE_DIR}/metadata.json" ]]; then
    echo "ProxiLens-Polkit-Erweiterung nicht gefunden: ${SOURCE_DIR}" >&2
    exit 1
fi

if ! command -v gnome-extensions >/dev/null 2>&1; then
    echo "gnome-extensions wurde nicht gefunden. Bitte in einer GNOME-Sitzung ausführen." >&2
    exit 1
fi

shell_version="$(gnome-shell --version 2>/dev/null | awk '{print $3}')"
if [[ "${shell_version%%.*}" != "50" ]]; then
    echo "Diese Testversion ist für GNOME Shell 50.x vorgesehen; gefunden: ${shell_version:-unbekannt}" >&2
    exit 1
fi

mkdir -p "${TARGET_DIR}"
install -m 0644 "${SOURCE_DIR}/extension.js" "${TARGET_DIR}/extension.js"
install -m 0644 "${SOURCE_DIR}/metadata.json" "${TARGET_DIR}/metadata.json"

gnome-extensions enable "${UUID}"
echo
echo "ProxiLens-Polkit-Hotkey wurde für diesen Benutzer installiert und aktiviert."
echo "Unter Wayland wird die Erweiterung nach Ab- und erneuter Anmeldung geladen."
echo "Es wurden weder Polkit-Agent noch PAM-Konfiguration systemweit ersetzt."
