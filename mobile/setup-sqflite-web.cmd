@echo off
setlocal EnableExtensions
cd /d "%~dp0"

if not exist "web" mkdir web

if exist "web\sqlite3.wasm" (
  echo [OK] sqlite3.wasm ya existe
  goto :done
)

echo [INFO] Descargando sqlite3.wasm para SQLite en Chrome...
echo        (requerido una sola vez, ~800 KB)
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ProgressPreference = 'SilentlyContinue'; ^
   [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; ^
   $url = 'https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-3.1.2/sqlite3.wasm'; ^
   $out = Join-Path '%CD%' 'web\sqlite3.wasm'; ^
   Invoke-WebRequest -Uri $url -OutFile $out -UseBasicParsing; ^
   if (-not (Test-Path $out)) { exit 1 }; ^
   Write-Host '[OK] Descargado:' $out"

if errorlevel 1 (
  echo.
  echo [ERROR] No se pudo descargar sqlite3.wasm
  echo Intenta manualmente: dart run sqflite_common_ffi_web:setup
  pause
  exit /b 1
)

:done
echo.
echo SQLite web listo.
exit /b 0
