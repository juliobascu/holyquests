@echo off
setlocal EnableExtensions

call "%~dp0flutter-path.cmd"

where flutter >nul 2>&1
if errorlevel 1 (
  echo.
  echo [ERROR] Flutter no encontrado.
  echo.
  echo Agrega al PATH: F:\flutter\bin
  echo O ejecuta desde CMD:
  echo   set PATH=F:\flutter\bin;%%PATH%%
  echo.
  pause
  exit /b 1
)

cd /d "%~dp0"

echo Flutter: 
flutter --version
echo.

echo [1/3] Generando plataformas Flutter...
flutter create . --project-name kingdom_quest --org com.kingdomquest
if errorlevel 1 (
  echo [ERROR] flutter create fallo
  pause
  exit /b 1
)

echo [2/3] Instalando dependencias...
flutter pub get
if errorlevel 1 (
  echo [ERROR] flutter pub get fallo
  pause
  exit /b 1
)

echo [3/3] Habilitando soporte web...
flutter config --enable-web

echo.
echo ========================================
echo   LISTO - Kingdom Quest
echo ========================================
echo.
flutter devices
echo.
echo Ejecuta: run-chrome.cmd
echo.
pause
