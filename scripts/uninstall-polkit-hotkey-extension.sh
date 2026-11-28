#!/usr/bin/env bash
set -euo pipefail

UUID="proxilens-polkit-hotkey@local"
TARGET_DIR="${HOME}/.local/share/gnome-shell/extensions/${UUID}"

if command -v gnome-extensions >/dev/null 2>&1; then
    gnome-extensions disable "${UUID}" 2>/dev/null || true
fi
rm -rf -- "${TARGET_DIR}"
echo "ProxiLens-Polkit-Hotkey wurde für diesen Benutzer entfernt."
echo "GNOME Shell verwendet weiterhin seinen ursprünglichen Polkit-Agenten."
