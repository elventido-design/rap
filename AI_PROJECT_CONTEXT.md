# MIRA TU VIDA 22 — CONTEXTO DE CONTINUIDAD PARA IA

## Objetivo
Continuar el proyecto MIRA TU VIDA 22 sin perder las decisiones tomadas en conversaciones anteriores.

## Estado actual
- Aplicación Flask local.
- Interfaz estilo HUD urbano/neón inspirada en GTA San Andreas.
- Puerto local: 5000.
- Página principal: templates/index.html.
- Estilos: static/style.css.
- Lógica: static/app.js.
- Street View se integra mediante Google Maps Embed API.
- La API key es PRIVADA y NO debe estar en Git.
- El repositorio contiene el código y el estilo, pero no credenciales.

## Google Cloud
- Usar Google Cloud Shell y gcloud.
- Servicio: maps-embed-backend.googleapis.com
- La cuenta/proyecto y API key se configuran en el entorno privado.
- Nunca pedir al usuario que publique su API key en el chat.
- Si la key fue expuesta, revocarla y crear otra.

## Instalación privada
Ejecutar:
```bash
bash FIX_BASH_FORMAT.sh
bash INSTALAR_PROYECTO_PRIVADO.sh
```
El instalador crea `.venv`, instala requirements, abre `nano config.json`, el usuario pega su API key y luego genera `static/config.js` localmente.
`config.json` y `static/config.js` están en `.gitignore`.

## Google Street View
La aplicación debe usar el endpoint oficial de Maps Embed para Street View, no intentar incrustar la página normal de google.com/maps.

## Funciones ya trabajadas
- 1ª, 2ª y 3ª persona conceptuales.
- GPS del navegador.
- Vista de primera persona/Street View dentro de la interfaz.
- Navegación local con modo CAMINANDO por defecto y opciones AUTO/MOTO.
- Selección de puerto y cámaras públicas como catálogo local.
- Datos abiertos de Buenos Aires como contenido local.
- Mail Creator Free como maqueta local, sin conexión automática a Temp-Mail.
- Animaciones, sombras y estética neón.
- Scripts Bash para Cloud Shell.
- Git para clonar el proyecto.

## Regla de continuidad
Antes de modificar arquitectura o eliminar funciones, leer este archivo y preservar la estética y las funciones existentes.
No introducir escaneo de cámaras privadas ni acceso no autorizado.
No subir credenciales, API keys, cookies o secretos al repositorio.

## Comandos típicos
```bash
git clone <REPO>
cd <REPO>
bash FIX_BASH_FORMAT.sh
bash INSTALAR_PROYECTO_PRIVADO.sh
```
