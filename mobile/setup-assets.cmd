@echo off

setlocal EnableExtensions

cd /d "%~dp0"

call "%~dp0flutter-path.cmd"



echo === Kingdom Quest: generar assets placeholder ===

echo.



call "%~dp0dart-direct.cmd" pub get

if errorlevel 1 (

  echo [WARN] dart pub get fallo; probando flutter-bash...

  call "%~dp0flutter-bash.cmd" pub get

)



echo.

echo [1/2] Skins PNG...

call "%~dp0dart-direct.cmd" run tools\generate_skin_placeholders.dart

if errorlevel 1 (

  echo [ERROR] No se pudieron generar PNG. Revisa que exista dart.exe.

  pause

  exit /b 1

)



echo.

echo [2/2] Sonidos WAV...

call "%~dp0dart-direct.cmd" run tools\generate_sound_placeholders.dart

if errorlevel 1 (

  echo [ERROR] No se pudieron generar sonidos.

  pause

  exit /b 1

)



echo.

echo === Listo en assets\skins\default\ y assets\sounds\default\ ===

echo Reinicia run-chrome.cmd con R (hot restart) o cierra y abre de nuevo.

pause

