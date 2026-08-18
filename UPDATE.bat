@echo off
setlocal EnableExtensions EnableDelayedExpansion

title MIRA TU VIDA 22 - GIT LOGIN + ACTUALIZAR

echo ==========================================================
echo          MIRA TU VIDA 22 - GIT LOGIN
echo ==========================================================
echo.

if not exist ".git" (
    echo [ERROR] Esta carpeta no es un repositorio Git.
    echo.
    pause
    exit /b 1
)

REM ==========================================================
REM 1. LOGIN / IDENTIDAD GIT
REM ==========================================================

echo [1/7] CONFIGURAR IDENTIDAD DE GIT
echo ----------------------------------------------------------
echo.

set "GIT_USER="
set /p "GIT_USER=Usuario / nombre de Git: "

if "%GIT_USER%"=="" (
    echo.
    echo [ERROR] Debes introducir un usuario/nombre.
    pause
    exit /b 1
)

set "GIT_EMAIL="
set /p "GIT_EMAIL=Email de Git: "

if "%GIT_EMAIL%"=="" (
    echo.
    echo [ERROR] Debes introducir un email.
    pause
    exit /b 1
)

echo.
echo Configurando identidad para ESTE repositorio...

git config user.name "%GIT_USER%"
git config user.email "%GIT_EMAIL%"

if errorlevel 1 (
    echo [ERROR] No se pudo configurar Git.
    pause
    exit /b 1
)

echo.
echo Usuario: %GIT_USER%
echo Email:   %GIT_EMAIL%
echo.

REM ==========================================================
REM 2. COMPROBAR REMOTO
REM ==========================================================

echo [2/7] VERIFICANDO REPOSITORIO REMOTO
echo ----------------------------------------------------------

git remote -v

echo.

if errorlevel 1 (
    echo [ERROR] No se pudo comprobar el remoto.
    pause
    exit /b 1
)

REM ==========================================================
REM 3. ESTADO
REM ==========================================================

echo [3/7] ESTADO ACTUAL
echo ----------------------------------------------------------

git status --short

echo.

REM ==========================================================
REM 4. AGREGAR
REM ==========================================================

echo [4/7] AGREGANDO CAMBIOS
echo ----------------------------------------------------------

git add .

if errorlevel 1 (
    echo [ERROR] No se pudieron agregar los archivos.
    pause
    exit /b 1
)

echo.

REM ==========================================================
REM 5. PROTECCION DE SECRETOS
REM ==========================================================

echo [5/7] COMPROBANDO ARCHIVOS PRIVADOS
echo ----------------------------------------------------------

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
    echo [PELIGRO] ARCHIVO PRIVADO DETECTADO
    echo ==========================================================
    echo.
    echo El commit fue cancelado para proteger tus credenciales.
    echo.
    echo Archivos preparados:
    git diff --cached --name-only
    echo.

    git reset

    pause
    exit /b 1
)

echo OK - No se detectaron archivos privados.
echo.

REM ==========================================================
REM 6. COMMIT
REM ==========================================================

echo [6/7] CREANDO COMMIT
echo ----------------------------------------------------------

set "MESSAGE="
set /p "MESSAGE=Mensaje del commit [Actualizacion MIRA TU VIDA 22]: "

if "%MESSAGE%"=="" (
    set "MESSAGE=Actualizacion MIRA TU VIDA 22"
)

git commit -m "%MESSAGE%"

if errorlevel 1 (
    echo.
    echo [AVISO] No habia cambios nuevos para crear un commit.
)

echo.

REM ==========================================================
REM 7. PUSH
REM ==========================================================

echo [7/7] SUBIENDO AL REPOSITORIO
echo ----------------------------------------------------------

for /f "delims=" %%B in ('git branch --show-current') do set "BRANCH=%%B"

if "%BRANCH%"=="" (
    set "BRANCH=main"
)

echo Rama: %BRANCH%
echo.

git push origin "%BRANCH%"

if errorlevel 1 (
    echo.
    echo ==========================================================
    echo [ERROR] NO SE PUDO HACER PUSH
    echo ==========================================================
    echo.
    echo La identidad Git ya fue configurada.
    echo.
    echo Si GitHub solicita autenticacion, completala y
    echo vuelve a ejecutar el script.
    echo.
    pause
    exit /b 1
)

echo.
echo ==========================================================
echo          REPOSITORIO ACTUALIZADO
echo ==========================================================
echo.
echo Usuario: %GIT_USER%
echo Email:   %GIT_EMAIL%
echo Rama:    %BRANCH%
echo Commit:  %MESSAGE%
echo.
echo La configuracion privada NO fue subida.
echo.
pause