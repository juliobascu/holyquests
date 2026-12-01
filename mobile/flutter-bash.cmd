@echo off

REM Ejecuta Flutter via Git Bash (scripts .sh) para evitar PowerShell AllSigned.

setlocal EnableExtensions EnableDelayedExpansion



if not defined FLUTTER_ROOT call "%~dp0flutter-path.cmd"



set "BASH_EXE="

if exist "C:\Program Files\Git\bin\bash.exe" set "BASH_EXE=C:\Program Files\Git\bin\bash.exe"

if not defined BASH_EXE if exist "C:\Program Files (x86)\Git\bin\bash.exe" (

  set "BASH_EXE=C:\Program Files (x86)\Git\bin\bash.exe"

)



if not defined BASH_EXE (

  echo [INFO] Git Bash no encontrado; usando flutter.bat ^(PowerShell^)...

  flutter %*

  exit /b !ERRORLEVEL!

)



if not defined FLUTTER_ROOT (

  echo [ERROR] FLUTTER_ROOT no definido. Revisa flutter-path.cmd

  exit /b 1

)



call :WinToMsys "%CD%" BASH_CD

call :WinToMsys "%FLUTTER_ROOT%" BASH_FLUTTER



"%BASH_EXE%" --login -c "export FLUTTER_ROOT='!BASH_FLUTTER!' && cd '!BASH_CD!' && bash '!BASH_FLUTTER!/bin/flutter' %*"

exit /b !ERRORLEVEL!



:WinToMsys

set "WP=%~1"

set "LETTER=!WP:~0,1!"

set "REST=!WP:~3!"

set "REST=!REST:\=/!"

set "%~2=/!LETTER!/!REST!"

exit /b 0

