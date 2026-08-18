#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

say(){ printf '\n%s\n' "$*"; }

say '==============================================================='
say '       MIRA TU VIDA 22 - INSTALAR TODO Y EJECUTAR'
say '==============================================================='
printf '%s\n' 'Comprueba Internet, Python 3, pip, dependencias y gcloud.'
printf '%s\n' 'Usa los gestores de paquetes disponibles en tu sistema cuando sea posible.'

# Internet
if command -v curl >/dev/null 2>&1; then
  curl -fsS --max-time 8 https://www.google.com/generate_204 >/dev/null || { echo '[ERROR] No hay conexion a Internet.'; exit 1; }
elif command -v wget >/dev/null 2>&1; then
  wget -q --timeout=8 -O /dev/null https://www.google.com/generate_204 || { echo '[ERROR] No hay conexion a Internet.'; exit 1; }
else
  echo '[AVISO] No encuentro curl/wget; continuo sin comprobar Internet.'
fi
echo '[OK] Internet disponible.'

# Python installer helper
install_python(){
  echo '[1/4] Python no esta instalado. Intentando instalarlo...'
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y python3 python3-pip python3-venv
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y python3 python3-pip
  elif command -v yum >/dev/null 2>&1; then
    sudo yum install -y python3 python3-pip
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm python python-pip
  elif command -v brew >/dev/null 2>&1; then
    brew install python
  else
    echo '[ERROR] No encuentro un gestor de paquetes compatible. Instala Python 3 y vuelve a ejecutar.'
    exit 1
  fi
}

PYEXE=''
for candidate in python3 python; do
  if command -v "$candidate" >/dev/null 2>&1; then PYEXE="$candidate"; break; fi
done
[[ -n "$PYEXE" ]] || { install_python; hash -r; for candidate in python3 python; do command -v "$candidate" >/dev/null 2>&1 && { PYEXE="$candidate"; break; }; done; }
[[ -n "$PYEXE" ]] || { echo '[ERROR] Python sigue sin estar disponible.'; exit 1; }
echo "[OK] Python detectado: $($PYEXE --version 2>&1)"

say '[2/4] Preparando pip y dependencias...'
$PYEXE -m ensurepip --upgrade >/dev/null 2>&1 || true
$PYEXE -m pip install --upgrade pip
if [[ -f requirements.txt ]]; then
  $PYEXE -m pip install -r requirements.txt
else
  $PYEXE -m pip install Flask
fi
echo '[OK] Dependencias Python listas.'

say '[3/4] Comprobando Google Cloud CLI...'
if command -v gcloud >/dev/null 2>&1; then
  echo "[OK] gcloud detectado: $(gcloud version 2>/dev/null | head -n1)"
else
  echo 'gcloud no esta instalado. Intentando instalarlo...'
  if command -v brew >/dev/null 2>&1; then
    brew install --cask google-cloud-sdk || true
  elif command -v snap >/dev/null 2>&1; then
    sudo snap install google-cloud-cli --classic || true
  elif command -v apt-get >/dev/null 2>&1; then
    echo '[AVISO] Para Debian/Ubuntu, instala Google Cloud CLI siguiendo la documentacion oficial si el repositorio no esta configurado.'
  else
    echo '[AVISO] No pude instalar gcloud automaticamente en este sistema.'
  fi
  hash -r
  command -v gcloud >/dev/null 2>&1 && echo '[OK] Google Cloud CLI instalado.' || echo '[AVISO] gcloud no disponible; la app local puede ejecutarse igualmente.'
fi

say '[4/4] Comprobando configuracion local...'
mkdir -p static
if [[ ! -f static/config.js ]]; then
  cat > static/config.js <<'JS'
// Configuracion local de MIRA TU VIDA 22
window.GOOGLE_MAPS_API_KEY = '';
window.GOOGLE_MAPS_PROJECT_ID = '';
JS
  echo '[OK] static/config.js creado.'
else
  echo '[OK] static/config.js ya existe; no se sobrescribe.'
fi

say '==============================================================='
say '                 TODO ESTA PREPARADO'
say '==============================================================='

$PYEXE app.py &
SERVER_PID=$!
trap 'kill "$SERVER_PID" 2>/dev/null || true' EXIT
sleep 2

URL='http://127.0.0.1:5000'
echo "Servidor iniciado en $URL"
if command -v xdg-open >/dev/null 2>&1; then xdg-open "$URL" >/dev/null 2>&1 || true
elif command -v open >/dev/null 2>&1; then open "$URL" >/dev/null 2>&1 || true
fi

echo
echo 'Para configurar Google Maps/Street View ejecuta:'
echo '  ./SETUP_GOOGLE_MAPS.sh'
echo
echo 'Presiona Ctrl+C para detener el servidor.'
wait "$SERVER_PID"
