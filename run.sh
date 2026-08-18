#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
PYEXE=""
for candidate in python3 python; do
  if command -v "$candidate" >/dev/null 2>&1; then PYEXE="$candidate"; break; fi
done
[[ -n "$PYEXE" ]] || { echo '[ERROR] Python 3 no esta instalado. Ejecuta ./INSTALAR_Y_EJECUTAR.sh'; exit 1; }
exec "$PYEXE" app.py
