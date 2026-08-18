# Configuración automática de Google Maps / Street View

1. Instala Google Cloud CLI (`gcloud`) si todavía no lo tenés.
2. Ejecutá `SETUP_GOOGLE_MAPS.bat`.
3. Si `gcloud` necesita autenticación, se abrirá el flujo oficial de Google.
4. El script crea un proyecto nuevo `MIRA TU VIDA 22-XXXX`, habilita `Maps Embed API` y crea una API key.
5. Si tenés una cuenta de facturación abierta, el script te pide su ID para vincularla al proyecto.
6. La key se guarda automáticamente en `static/config.js`.
7. Ejecutá `RUN.bat` y abrí `http://localhost:5000`.

## Importante

- El script **no pide ni guarda tu contraseña de Google**.
- No puede saltarse requisitos de Google Cloud ni crear facturación por vos.
- Si no vinculás billing, Google puede impedir el uso del Maps Embed API.
- Antes de publicar el proyecto, restringí la API key a las APIs necesarias.
- La clave queda en `static/config.js`, por lo que esta versión está pensada para uso local.

## Instalación automática

Ejecutá `INSTALAR_Y_EJECUTAR.bat`. El script comprueba Internet y, si faltan, instala Python mediante winget, pip, las dependencias de `requirements.txt` y Google Cloud CLI. Después inicia la aplicación local.

Para crear/configurar la API de Google, ejecutá `SETUP_GOOGLE_MAPS.bat` después de tener `gcloud` instalado y autenticado.
