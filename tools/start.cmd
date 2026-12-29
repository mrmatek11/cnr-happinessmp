@echo off
rem Wlacza proces kont Argon2id, czeka na gotowosc i uruchamia serwer. Katalog tools lezy obok settings.xml.
setlocal
cd /d "%~dp0.."
if not exist settings.xml echo Skopiuj katalog tools obok settings.xml serwera.& pause & exit /b 1
if not exist .venv\Scripts\python.exe py -3 -m venv .venv
.venv\Scripts\python.exe -c "import argon2" 2>nul || .venv\Scripts\python.exe -m pip install -r tools\requirements-auth.txt
if errorlevel 1 echo Nie udalo sie przygotowac Pythona. Zainstaluj go z python.org.& pause & exit /b 1

call :find
if defined AUTH echo Port 19471 jest zajety. Zamknij poprzedni proces kont.& pause & exit /b 1
start "" /b .venv\Scripts\python.exe tools\cnr_auth.py
for /l %%i in (1,1,15) do if not defined AUTH ping -n 2 127.0.0.1 >nul & call :find
if not defined AUTH echo Proces kont nie wystartowal.& pause & exit /b 1

.\HappinessMP.Server.exe
taskkill /f /pid %AUTH% >nul
exit /b

:find
set "AUTH="
for /f "tokens=5" %%p in ('netstat -ano ^| findstr /r /c:"127\.0\.0\.1:19471 *0\.0\.0\.0:0"') do set "AUTH=%%p"
exit /b
