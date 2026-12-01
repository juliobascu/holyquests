@echo off

REM Llama a dart.exe del SDK de Flutter sin pasar por flutter.bat (evita .ps1).

setlocal EnableExtensions



if not defined FLUTTER_ROOT call "%~dp0flutter-path.cmd"



set "DART=%FLUTTER_ROOT%\bin\cache\dart-sdk\bin\dart.exe"

if not exist "%DART%" (

  echo [ERROR] No se encuentra dart.exe en:

  echo   %DART%

  echo.

  echo Ejecuta primero: flutter-bash.cmd doctor

  exit /b 1

)



"%DART%" %*

exit /b %ERRORLEVEL%

