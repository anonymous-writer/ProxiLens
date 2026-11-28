#!/usr/bin/env bash
set -euo pipefail

EXTENSIONS=(
  "proxilens-input@local"
  "proxilens-polkit-hotkey@local"
)
for UUID in "${EXTENSIONS[@]}"; do
    gnome-extensions disable "${UUID}" 2>/dev/null || true
    rm -rf -- "${HOME}/.local/share/gnome-shell/extensions/${UUID}"
    printf '[ProxiLens] Entfernt: %s\\n' "${UUID}"
done
