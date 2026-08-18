# MIRA TU VIDA 22 — V5 LOCAL GTA · STREET VIEW REAL

Esta versión mantiene toda la interfaz dentro de `http://localhost:5000`.

## Por qué aparecía “www.google.com rechazó la conexión”

La versión anterior intentaba poner la página normal de Google Maps dentro de un `iframe`. Google no permite esa incrustación de su página normal, por eso el navegador mostraba el rechazo de conexión.

## Solución

Ahora el panel usa el método oficial **Google Maps Embed API / Street View**. Sigue apareciendo dentro de la ventana de `localhost:5000`, pero requiere una clave de Google Maps.

### Configuración

1. Crea una API key en Google Cloud.
2. Habilita **Maps Embed API**.
3. Copia la clave.
4. Abre `static/config.js`.
5. Ponla así:

`window.GOOGLE_MAPS_API_KEY = 'TU_CLAVE';`

6. Ejecuta `run.bat`.
7. Abre `http://localhost:5000`.
8. Pulsa **MI UBICACIÓN EN VIVO**.

La aplicación solicita la ubicación real al navegador y actualiza la panorámica según las coordenadas. La vista predeterminada sigue siendo **primera persona / Street View**.

## Sin clave

La aplicación no intenta saltarse las protecciones de Google. Si no hay clave, muestra un aviso dentro del mismo panel explicando qué falta; no abre otra ventana ni te redirige.
