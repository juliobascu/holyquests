@echo off
setlocal
cd /d "%~dp0"
call "%~dp0flutter-path.cmd"
echo Generando sonidos placeholder (WAV + MP3 si hay ffmpeg)...
call "%~dp0dart-direct.cmd" run tools\generate_sound_placeholders.dart
echo.
echo Sonidos en assets\sounds\default\
echo Reemplaza con los MP3 de tu diseñador cuando los tengas.
pause
