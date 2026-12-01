@echo off
setlocal EnableExtensions

cd /d "%~dp0"
call "%~dp0flutter-path.cmd"

where flutter >nul 2>&1
if errorlevel 1 (
  echo Flutter no encontrado. Agrega F:\flutter\bin al PATH.
  pause
  exit /b 1
)

if not exist "web\icons" (
  echo [INFO] Configurando proyecto para web...
  call "%~dp0flutter-bash.cmd" create . --project-name kingdom_quest --org com.kingdomquest --platforms=web
)

echo [INFO] Dependencias...
call "%~dp0dart-direct.cmd" pub get
if errorlevel 1 call "%~dp0flutter-bash.cmd" pub get
if errorlevel 1 (
  echo [ERROR] flutter pub get fallo
  pause
  exit /b 1
)

call "%~dp0setup-sqflite-web.cmd"
if errorlevel 1 exit /b 1

echo.
echo Iniciando Kingdom Quest en Chrome...
echo (La primera compilacion puede tardar 1-2 minutos)
echo.
call "%~dp0flutter-bash.cmd" run -d chrome
if errorlevel 1 (
  echo.
  echo [ERROR] La app no pudo iniciarse. Revisa los errores arriba.
  pause
  exit /b 1
)
