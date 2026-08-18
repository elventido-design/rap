# MIRA TU VIDA 22 — versión Bash

Esta versión reemplaza los archivos `.bat` por scripts Bash.

## Instalación y ejecución

```bash
chmod +x INSTALAR_Y_EJECUTAR.sh SETUP_GOOGLE_MAPS.sh run.sh
./INSTALAR_Y_EJECUTAR.sh
```

El instalador intenta detectar/instalar Python 3 y sus dependencias, y comprobar `gcloud`.

## Google Cloud / Street View

Con Google Cloud CLI instalado y autenticado:

```bash
./SETUP_GOOGLE_MAPS.sh
```

El script crea un proyecto, habilita Maps Embed API, permite vincular Billing y crea una API key restringida al servicio de Maps Embed.

**No compartas `google_maps_key.txt` ni tu API key.**

## Ejecución directa

```bash
./run.sh
```
