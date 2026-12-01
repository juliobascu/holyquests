@echo off
setlocal
cd /d "%~dp0"
call "%~dp0flutter-path.cmd"
echo Generando PNG placeholder para skins...
call "%~dp0dart-direct.cmd" pub get
call "%~dp0dart-direct.cmd" run tools\generate_skin_placeholders.dart
echo.
echo Listo en assets\skins\default\
pause
