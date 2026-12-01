@echo off

echo ========================================

echo   Flutter + PowerShell (AllSigned)

echo ========================================

echo.

echo Tu PC tiene politica AllSigned por Group Policy.

echo NO se puede cambiar con Set-ExecutionPolicy.

echo.

echo SOLUCION: usar Git Bash en lugar de PowerShell.

echo Flutter en Bash usa scripts .sh, no .ps1.

echo.

echo Pasos:

echo   1. Instala Git for Windows si no lo tienes:

echo      https://git-scm.com/download/win

echo   2. En CMD, carpeta mobile:

echo        run-chrome.cmd

echo      ^(ya usa Git Bash automaticamente si esta instalado^)

echo.

echo Alternativa manual:

echo   flutter-bash.cmd pub get

echo   flutter-bash.cmd run -d chrome

echo.

echo Si necesitas PowerShell para otra cosa, pide a IT

echo que permita scripts en F:\flutter\bin\internal\

echo.

pause

