#!/usr/bin/env bash
set -Eeuo pipefail

echo "=========================================================="
echo " MIRA TU VIDA 22 - CONFIGURAR STREET VIEW"
echo " GOOGLE CLOUD SHELL"
echo "=========================================================="

command -v gcloud >/dev/null 2>&1 || { echo "[ERROR] gcloud no está disponible."; exit 1; }

ACCOUNT="$(gcloud auth list --filter=status:ACTIVE --format='value(account)' | head -n1)"
[[ -n "$ACCOUNT" ]] || { echo "[ERROR] No hay una cuenta autenticada."; exit 1; }

PROJECT_ID="$(gcloud config get-value project 2>/dev/null)"
if [[ -z "$PROJECT_ID" || "$PROJECT_ID" == "(unset)" ]]; then
  read -r -p "PROJECT_ID: " PROJECT_ID
  gcloud config set project "$PROJECT_ID" >/dev/null
fi

gcloud projects describe "$PROJECT_ID" >/dev/null

MAPS_SERVICE="maps-embed-backend.googleapis.com"
DISPLAY_NAME="MIRA TU VIDA 22 Localhost"

echo "[1/6] Cuenta: $ACCOUNT"
echo "[2/6] Proyecto: $PROJECT_ID"
echo "[3/6] Comprobando Maps Embed API..."

if ! gcloud services list --enabled --project="$PROJECT_ID" --format='value(config.name)' | grep -Fxq "$MAPS_SERVICE"; then
  if ! gcloud services enable "$MAPS_SERVICE" --project="$PROJECT_ID"; then
    echo
    echo "Google requiere aceptar los términos de Maps."
    echo "Abrí: https://console.developers.google.com/terms/maps"
    echo "Aceptalos con la cuenta: $ACCOUNT"
    read -r -p "Presioná ENTER para reintentar..."
    gcloud services enable "$MAPS_SERVICE" --project="$PROJECT_ID"
  fi
fi

echo "      API habilitada."
echo "[4/6] Buscando API key..."

KEY_RESOURCE="$(gcloud services api-keys list --project="$PROJECT_ID" --filter="displayName="$DISPLAY_NAME"" --format='value(name)' | head -n1)"

if [[ -z "$KEY_RESOURCE" ]]; then
  echo "      No existe. Creando..."
  gcloud services api-keys create --project="$PROJECT_ID" --display-name="$DISPLAY_NAME" --api-target="service=$MAPS_SERVICE" >/dev/null
  for _ in {1..15}; do
    KEY_RESOURCE="$(gcloud services api-keys list --project="$PROJECT_ID" --filter="displayName="$DISPLAY_NAME"" --format='value(name)' | head -n1)"
    [[ -n "$KEY_RESOURCE" ]] && break
    sleep 2
  done
fi

[[ -n "$KEY_RESOURCE" ]] || { echo "[ERROR] No se encontró el recurso de la API key."; exit 1; }

echo "      $KEY_RESOURCE"
echo "[5/6] Obteniendo keyString..."

KEY_STRING="$(gcloud services api-keys get-key-string "$KEY_RESOURCE" --project="$PROJECT_ID" --format='value(keyString)')"
[[ -n "$KEY_STRING" ]] || { echo "[ERROR] Google no devolvió la key."; exit 1; }

echo "[6/6] Buscando el proyecto local..."

APP_DIR=""
if [[ -d "./static" ]]; then
  APP_DIR="$PWD"
else
  while IFS= read -r d; do
    if [[ -d "$d/static" ]]; then APP_DIR="$d"; break; fi
  done < <(find "$HOME" -maxdepth 4 -type d -name static 2>/dev/null | sed 's#/static$##' | head -n 20)
fi

if [[ -z "$APP_DIR" ]]; then
  read -r -p "Ruta absoluta de tu proyecto (ej. ~/mira-tu-vida-22): " APP_DIR
fi

APP_DIR="$(cd "$APP_DIR" && pwd)"
mkdir -p "$APP_DIR/static"

cat > "$APP_DIR/static/config.js" <<EOF
window.GOOGLE_MAPS_API_KEY = "$KEY_STRING";
window.GOOGLE_MAPS_PROJECT_ID = "$PROJECT_ID";
EOF

chmod 600 "$APP_DIR/static/config.js"

mkdir -p "$HOME/mira-tu-vida-22-config"
chmod 700 "$HOME/mira-tu-vida-22-config"
cp "$APP_DIR/static/config.js" "$HOME/mira-tu-vida-22-config/google_maps_config.js"
chmod 600 "$HOME/mira-tu-vida-22-config/google_maps_config.js"

echo
echo "=========================================================="
echo " LISTO"
echo "=========================================================="
echo "Proyecto: $PROJECT_ID"
echo "Aplicación: $APP_DIR"
echo "Configuración: $APP_DIR/static/config.js"
echo
echo "La API key ya quedó conectada a tu aplicación."
echo "Reiniciá tu servidor y abrí localhost:5000."
echo "=========================================================="
