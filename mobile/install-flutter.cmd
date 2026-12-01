@echo off
setlocal EnableExtensions EnableDelayedExpansion

REM ============================================================
REM  Kingdom Quest - Instalador de Flutter SDK (Windows)
REM  Basado en: https://docs.flutter.dev/install/custom
REM ============================================================

set "FLUTTER_ROOT=C:\dev\flutter"
set "FLUTTER_BIN=%FLUTTER_ROOT%\bin"
set "FLUTTER_ZIP=%TEMP%\flutter_windows_stable.zip"
set "FLUTTER_URL=https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.44.4-stable.zip"

echo.
echo ========================================
echo   Instalador Flutter - Kingdom Quest
echo ========================================
echo.

REM --- Ya instalado? ---
if exist "%FLUTTER_BIN%\flutter.bat" (
  echo [OK] Flutter ya existe en %FLUTTER_ROOT%
  goto :add_path
)

REM --- Crear carpeta ---
if not exist "C:\dev" mkdir "C:\dev"
if exist "%FLUTTER_ROOT%" (
  echo [INFO] Limpiando instalacion incompleta...
  rmdir /s /q "%FLUTTER_ROOT%" 2>nul
)

echo [1/4] Descargando Flutter 3.44.4 stable...
echo       URL: %FLUTTER_URL%
echo       Esto puede tardar varios minutos (~1 GB)
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ProgressPreference = 'SilentlyContinue'; ^
   [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; ^
   Invoke-WebRequest -Uri '%FLUTTER_URL%' -OutFile '%FLUTTER_ZIP%' -UseBasicParsing; ^
   if (-not (Test-Path '%FLUTTER_ZIP%')) { exit 1 }"

if errorlevel 1 (
  echo [ERROR] No se pudo descargar Flutter.
  echo         Verifica tu conexion a internet e intenta de nuevo.
  pause
  exit /b 1
)

echo [2/4] Extrayendo en C:\dev ...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "Expand-Archive -Path '%FLUTTER_ZIP%' -DestinationPath 'C:\dev' -Force"

if not exist "%FLUTTER_BIN%\flutter.bat" (
  echo [ERROR] La extraccion fallo. Revisa espacio en disco en C:\
  pause
  exit /b 1
)

del "%FLUTTER_ZIP%" 2>nul
echo [OK] Flutter extraido en %FLUTTER_ROOT%

:add_path
echo [3/4] Agregando Flutter al PATH del usuario...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$flutterBin = '%FLUTTER_BIN%'; ^
   $userPath = [Environment]::GetEnvironmentVariable('Path', 'User'); ^
   if ($userPath -notlike ('*' + $flutterBin + '*')) { ^
     [Environment]::SetEnvironmentVariable('Path', $userPath + ';' + $flutterBin, 'User'); ^
     Write-Host '[OK] PATH actualizado'; ^
   } else { ^
     Write-Host '[OK] Flutter ya estaba en PATH'; ^
   }"

REM Usar flutter de la instalacion local en esta sesion
set "PATH=%FLUTTER_BIN%;%PATH%"

echo [4/4] Verificando instalacion...
echo.

"%FLUTTER_BIN%\flutter.bat" --version
if errorlevel 1 (
  echo [ERROR] flutter --version fallo
  pause
  exit /b 1
)

echo.
echo Ejecutando flutter doctor (primera vez descarga Dart SDK)...
"%FLUTTER_BIN%\flutter.bat" doctor

echo.
echo ========================================
echo   INSTALACION COMPLETADA
echo ========================================
echo.
echo IMPORTANTE: Cierra esta ventana y abre CMD NUEVO.
echo Luego ejecuta:
echo.
echo   cd "c:\Users\Jawy\Desktop\Mis Proyectos\HolyQuests\mobile"
echo   setup.cmd
echo   flutter run -d chrome
echo.
echo Docs: https://docs.flutter.dev/install/custom
echo.
pause
