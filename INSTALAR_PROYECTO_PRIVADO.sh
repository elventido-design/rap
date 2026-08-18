#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

echo "=========================================================="
echo " MIRA TU VIDA 22 - INSTALACION PRIVADA"
echo "=========================================================="
echo
echo "Este instalador NO sube config.json ni static/config.js a Git."
echo "La API key queda únicamente en tu entorno local."
echo

if ! command -v python3 >/dev/null 2>&1; then
  echo "[1/8] Python3 no está instalado."
  echo "Instalalo desde el administrador de paquetes de tu sistema y reintentá."
  exit 1
fi
echo "[1/8] Python3: OK"

echo "[2/8] Creando entorno virtual..."
python3 -m venv .venv
# shellcheck disable=SC1091
source .venv/bin/activate

echo "[3/8] Instalando dependencias..."
python -m pip install --upgrade pip >/dev/null
if [[ -f requirements.txt ]]; then
  python -m pip install -r requirements.txt
fi

echo "[4/8] Preparando configuración privada..."
if [[ ! -f config.json ]]; then
  cp config.example.json config.json
fi
chmod 600 config.json

echo
echo "=========================================================="
echo " COPIÁ TU API KEY DE GOOGLE MAPS"
echo "=========================================================="
echo
echo "Cuando estés listo, presioná ENTER."
read -r
echo
echo "Se abrirá nano con config.json."
echo "Pegá tu key en google_maps_api_key y guardá:"
echo "  Ctrl+O  -> ENTER -> Ctrl+X"
echo
read -r -p "Presioná ENTER para abrir nano..." _
nano config.json

echo
echo "[5/8] Validando config.json..."
python - <<'PY'
import json, sys
from pathlib import Path
p=Path("config.json")
try:
    data=json.loads(p.read_text())
except Exception as e:
    print(f"[ERROR] config.json no es JSON válido: {e}")
    sys.exit(1)
key=str(data.get("google_maps_api_key","")).strip()
if not key:
    print("[ERROR] google_maps_api_key está vacío.")
    sys.exit(1)
if not key.startswith("AIza"):
    print("[AVISO] La clave no empieza por 'AIza'. Verificá que hayas pegado una API key de Google.")
print("[OK] Configuración privada válida.")
PY

echo "[6/8] Generando static/config.js privado..."
python - <<'PY'
import json
from pathlib import Path
data=json.loads(Path("config.json").read_text())
key=str(data.get("google_maps_api_key","")).strip()
project=str(data.get("google_cloud_project_id","")).strip()
Path("static").mkdir(exist_ok=True)
Path("static/config.js").write_text(
    "window.GOOGLE_MAPS_API_KEY = " + json.dumps(key) + ";\n"
    "window.GOOGLE_MAPS_PROJECT_ID = " + json.dumps(project) + ";\n",
    encoding="utf-8"
)
PY
chmod 600 static/config.js

echo "[7/8] Comprobando que los secretos estén ignorados por Git..."
git check-ignore -q config.json && echo "      config.json: IGNORADO"
git check-ignore -q static/config.js && echo "      static/config.js: IGNORADO"

echo "[8/8] Iniciando MIRA TU VIDA 22..."
echo
echo "Servidor: http://127.0.0.1:5000"
echo "La configuración privada NO se agrega al repositorio."
echo

exec python app.py
