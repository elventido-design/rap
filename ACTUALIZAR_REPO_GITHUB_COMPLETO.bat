@echo off
setlocal EnableExtensions EnableDelayedExpansion

title MIRA TU VIDA 22 - GITHUB LOGIN + COMMIT + PUSH

echo ==========================================================
echo       MIRA TU VIDA 22 - GITHUB / GIT
echo ==========================================================
echo.

REM ==========================================================
REM 0. COMPROBAR GIT
REM ==========================================================
where git >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git no esta instalado o no esta en PATH.
    pause
    exit /b 1
)

if not exist ".git" (
    echo [ERROR] Esta carpeta no es un repositorio Git.
    echo Ejecuta este BAT dentro de la carpeta del proyecto.
    pause
    exit /b 1
)

REM ==========================================================
REM 1. CONFIGURAR IDENTIDAD DEL COMMIT
REM ==========================================================
echo [1/8] IDENTIDAD DEL COMMIT
echo ----------------------------------------------------------
echo.

set "GIT_USER="
set /p "GIT_USER=Usuario / nombre de Git: "

if "%GIT_USER%"=="" (
    echo [ERROR] Debes indicar un nombre.
    pause
    exit /b 1
)

set "GIT_EMAIL="
set /p "GIT_EMAIL=Email de Git: "

if "%GIT_EMAIL%"=="" (
    echo [ERROR] Debes indicar un email.
    pause
    exit /b 1
)

git config user.name "%GIT_USER%"
git config user.email "%GIT_EMAIL%"

echo.
echo Identidad configurada SOLO para este repositorio:
echo   Nombre: %GIT_USER%
echo   Email : %GIT_EMAIL%
echo.

REM ==========================================================
REM 2. MOSTRAR REMOTO
REM ==========================================================
echo [2/8] REPOSITORIO REMOTO
echo ----------------------------------------------------------

git remote -v

echo.

for /f "delims=" %%R in ('git remote get-url origin 2^>nul') do set "REMOTE_URL=%%R"

if not defined REMOTE_URL (
    echo [ERROR] No existe el remoto "origin".
    echo Configuralo con:
    echo git remote add origin URL_DEL_REPOSITORIO
    pause
    exit /b 1
)

echo Remoto detectado:
echo %REMOTE_URL%
echo.

REM ==========================================================
REM 3. GITHUB CLI
REM ==========================================================
echo [3/8] AUTENTICACION DE GITHUB
echo ----------------------------------------------------------

where gh >nul 2>&1
if errorlevel 1 (
    echo.
    echo [AVISO] GitHub CLI ^(gh^) no esta instalado.
    echo.
    echo El BAT puede continuar usando las credenciales de Git,
    echo pero no puede verificar automaticamente la cuenta GitHub.
    echo.
    choice /C SN /N /M "Continuar sin GitHub CLI? [S/N]: "
    if errorlevel 2 (
        echo Operacion cancelada.
        pause
        exit /b 1
    )
    set "GH_AVAILABLE=0"
) else (
    set "GH_AVAILABLE=1"

    echo Cuenta(s) de GitHub detectadas:
    gh auth status

    echo.
    choice /C SN /N /M "Quieres cerrar la sesion GitHub actual y entrar con otra? [S/N]: "

    if errorlevel 1 if not errorlevel 2 (
        echo.
        echo Cerrando sesion GitHub...
        gh auth logout
        echo.
        echo Iniciando nueva autenticacion...
        gh auth login
    )

    echo.
    echo Comprobando autenticacion...
    gh auth status

    if errorlevel 1 (
        echo.
        echo [ERROR] No hay una autenticacion valida de GitHub.
        pause
        exit /b 1
    )
)

REM ==========================================================
REM 4. COMPROBAR BRANCH
REM ==========================================================
echo.
echo [4/8] RAMA ACTUAL
echo ----------------------------------------------------------

for /f "delims=" %%B in ('git branch --show-current') do set "BRANCH=%%B"

if not defined BRANCH (
    echo [ERROR] No se pudo detectar la rama.
    pause
    exit /b 1
)

echo Rama: %BRANCH%
echo.

REM ==========================================================
REM 5. COMPROBAR SECRETOS ANTES DE GIT ADD
REM ==========================================================
echo [5/8] PROTECCION DE ARCHIVOS PRIVADOS
echo ----------------------------------------------------------

if not exist ".gitignore" (
    echo [AVISO] No existe .gitignore.
    echo Creando protecciones basicas...

    (
        echo config.json
        echo .env
        echo google_maps_key.txt
        echo static/config.js
        echo .venv/
        echo __pycache__/
    ) > .gitignore
)

git add .

set "SECRET_FOUND=0"

git diff --cached --name-only | findstr /I /R /C:"^config.json$" /C:"^.*[\\/]config.json$" >nul
if not errorlevel 1 set "SECRET_FOUND=1"

git diff --cached --name-only | findstr /I /R /C:"^\.env$" /C:"^.*[\\/]\.env$" >nul
if not errorlevel 1 set "SECRET_FOUND=1"

git diff --cached --name-only | findstr /I /C:"google_maps_key.txt" >nul
if not errorlevel 1 set "SECRET_FOUND=1"

git diff --cached --name-only | findstr /I /R /C:"^static[\\/]config.js$" >nul
if not errorlevel 1 set "SECRET_FOUND=1"

if "%SECRET_FOUND%"=="1" (
    echo.
    echo ==========================================================
    echo [PELIGRO] SE DETECTO CONFIGURACION PRIVADA
    echo ==========================================================
    echo.
    git diff --cached --name-only
    echo.
    echo Se cancela la operacion para proteger tu API key.
    git reset
    pause
    exit /b 1
)

echo.
echo OK - No se detectaron secretos preparados para subir.
echo.

REM ==========================================================
REM 6. VERIFICAR CAMBIOS
REM ==========================================================
echo [6/8] CAMBIOS PREPARADOS
echo ----------------------------------------------------------

git diff --cached --stat

echo.
git diff --cached --name-only

echo.

git diff --cached --quiet
if not errorlevel 1 (
    echo No hay cambios nuevos para crear un commit.
    echo Se intentara sincronizar la rama con el remoto.
    goto PUSH_SECTION
)

REM ==========================================================
REM 7. COMMIT
REM ==========================================================
echo [7/8] CREAR COMMIT
echo ----------------------------------------------------------

set "MESSAGE="
set /p "MESSAGE=Mensaje del commit [Actualizacion MIRA TU VIDA 22]: "

if "%MESSAGE%"=="" set "MESSAGE=Actualizacion MIRA TU VIDA 22"

git commit -m "%MESSAGE%"

if errorlevel 1 (
    echo.
    echo [ERROR] No se pudo crear el commit.
    git status
    pause
    exit /b 1
)

echo.
echo Commit creado correctamente.
echo.

REM ==========================================================
REM 8. PUSH
REM ==========================================================
:PUSH_SECTION

echo [8/8] PUSH A GITHUB
echo ----------------------------------------------------------
echo.

echo Remoto:
echo %REMOTE_URL%
echo Rama:
echo %BRANCH%
echo.

git push -u origin "%BRANCH%"

if errorlevel 1 (
    echo.
    echo ==========================================================
    echo [ERROR] GITHUB RECHAZO EL PUSH
    echo ==========================================================
    echo.
    echo El commit local NO se perdio.
    echo.
    echo Si aparece:
    echo   Permission denied
    echo   403
    echo   denied to OTRO_USUARIO
    echo.
    echo significa que Git esta usando una cuenta de GitHub
    echo diferente de la que tiene acceso al repositorio.
    echo.
    if "%GH_AVAILABLE%"=="1" (
        echo Ejecuta:
        echo   gh auth status
        echo.
        echo Para cambiarla:
        echo   gh auth logout
        echo   gh auth login
    ) else (
        echo Instala GitHub CLI ^(gh^) y vuelve a ejecutar este BAT.
    )
    echo.
    pause
    exit /b 1
)

echo.
echo ==========================================================
echo             TODO CORRECTO
echo ==========================================================
echo.
echo Git user : %GIT_USER%
echo Git email: %GIT_EMAIL%
echo Rama     : %BRANCH%
echo.
echo El repositorio fue actualizado correctamente.
echo.
echo Los archivos privados NO fueron enviados.
echo.
pause
