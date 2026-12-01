@echo off

REM Agrega Flutter al PATH de esta sesion y define FLUTTER_ROOT

if exist "F:\flutter\bin\flutter.bat" (

  set "PATH=F:\flutter\bin;%PATH%"

  set "FLUTTER_ROOT=F:\flutter"

)

if exist "C:\dev\flutter\bin\flutter.bat" (

  set "PATH=C:\dev\flutter\bin;%PATH%"

  if not defined FLUTTER_ROOT set "FLUTTER_ROOT=C:\dev\flutter"

)

