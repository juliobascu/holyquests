@echo off

setlocal EnableExtensions



cd /d "%~dp0"

call "%~dp0flutter-path.cmd"



echo === Flutter version (via Git Bash) ===

call "%~dp0flutter-bash.cmd" --version

echo.

echo === Flutter doctor ===

call "%~dp0flutter-bash.cmd" doctor

echo.

pause

