@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\package-workshop.ps1" -Upload
set "RESULT=%ERRORLEVEL%"
echo.
if not "%RESULT%"=="0" (
  echo Workshop publication failed. Read the error above.
) else (
  echo Steam upload step finished. Verify the Workshop page.
)
pause
exit /b %RESULT%