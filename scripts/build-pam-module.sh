#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
command -v make >/dev/null 2>&1 || { echo "Fehlt: make" >&2; exit 1; }
test -f "$ROOT/pam/src/pam_proxilens.c" || { echo "PAM-Quelle fehlt" >&2; exit 1; }
make -C "$ROOT/pam" clean all
echo "PAM-Modul gebaut: $ROOT/pam/pam_proxilens.so"
echo "Nur kompiliert; NICHT installiert."
