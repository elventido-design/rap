@echo off
setlocal EnableExtensions EnableDelayedExpansion
title MIRA TU VIDA 22 - SUBIR A GIT

echo.
echo ============================================================
echo   MIRA TU VIDA 22 - SUBIR REPOSITORIO A GIT
echo ============================================================
echo.

where git >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git no esta instalado o no esta en PATH.
    echo Instala Git for Windows y vuelve a ejecutar este script.
    echo.
    pause
    exit /b 1
)

echo Git detectado:
git --version
echo.

set /p GIT_URL="Pega la URL de tu repositorio GitHub/GitLab (HTTPS o SSH): "
if "%GIT_URL%"=="" (
    echo [ERROR] No se ingreso una URL.
    pause
    exit /b 1
)

set /p BRANCH="Nombre de rama [main]: "
if "%BRANCH%"=="" set "BRANCH=main"

echo.
echo [1/6] Inicializando repositorio...
if not exist ".git" git init
if errorlevel 1 goto :fail

echo.
echo [2/6] Configurando rama %BRANCH%...
git branch -M "%BRANCH%"
if errorlevel 1 goto :fail

echo.
echo [3/6] Agregando archivos...
git add .
if errorlevel 1 goto :fail

echo.
echo [4/6] Creando commit...
git diff --cached --quiet
if errorlevel 1 (
    git commit -m "MIRA TU VIDA 22 - primera version"
    if errorlevel 1 goto :fail
) else (
    echo No hay cambios nuevos para commitear.
)

echo.
echo [5/6] Configurando repositorio remoto...
git remote get-url origin >nul 2>&1
if errorlevel 1 (
    git remote add origin "%GIT_URL%"
) else (
    git remote set-url origin "%GIT_URL%"
)
if errorlevel 1 goto :fail

echo.
echo [6/6] Subiendo repositorio...
echo.
echo Si Git solicita autenticacion, usa las credenciales/token de tu proveedor.
echo.
git push -u origin "%BRANCH%"
if errorlevel 1 goto :fail

echo.
echo ============================================================
echo   REPOSITORIO SUBIDO CORRECTAMENTE
echo ============================================================
echo.
echo URL: %GIT_URL%
echo Rama: %BRANCH%
echo.
echo En Google Cloud Shell podras clonarlo con:
echo.
echo   git clone %GIT_URL%
echo.
pause
exit /b 0

:fail
echo.
echo ============================================================
echo   ERROR DURANTE LA SUBIDA
echo ============================================================
echo Revisa el mensaje anterior. No se modificaron tus credenciales.
echo.
pause
exit /b 1
