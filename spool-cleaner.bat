@echo off
setlocal
title Pulizia coda di stampa - Spooler

rem --- Richiede i privilegi di amministratore ---
fltmc >nul 2>&1
if errorlevel 1 (
    echo Richiesta dei privilegi di amministratore...
    set "SELF=%~f0"
    powershell -NoProfile -Command "Start-Process -FilePath $env:SELF -Verb RunAs"
    if errorlevel 1 (
        echo Privilegi non concessi. Nessuna modifica effettuata.
        pause
    )
    exit /b
)

set "CODA=%SystemRoot%\System32\spool\PRINTERS"

mode con: cols=64 lines=30

rem --- Colori ANSI (Windows 10 e 11) ---
for /f %%a in ('echo prompt $E^| cmd') do set "ESC=%%a"
set "R=%ESC%[0m"
set "CIANO=%ESC%[96m"
set "VERDE=%ESC%[92m"
set "GIALLO=%ESC%[93m"
set "ROSSO=%ESC%[91m"
set "GRIGIO=%ESC%[90m"
set "LINEA=  ============================================================"

cls
echo.
echo %CIANO%%LINEA%
echo.
echo               S P O O L     C L E A N E R
echo          Pulizia della coda di stampa di Windows
echo.
echo %GRIGIO%                    made by lfarricelli%CIANO%
echo.
echo %LINEA%%R%
echo.
echo   %GIALLO%Verranno eliminate TUTTE le stampe in coda, di tutti gli utenti.%R%
echo.
choice /C SN /M "  Continuare"
if errorlevel 2 exit /b

echo.
echo   %GRIGIO%[1/3]%R% Arresto del servizio Spooler...
net stop spooler /y >nul 2>&1
sc query spooler | "%SystemRoot%\System32\find.exe" "STOPPED" >nul
if errorlevel 1 (
    echo.
    echo   %ROSSO%[ERRORE]%R% Lo Spooler non si e' arrestato. Nessun file eliminato.
    goto fine
)

echo         %VERDE%[ OK ]%R%
echo   %GRIGIO%[2/3]%R% Pulizia dei file nella coda...
del /Q /F "%CODA%\*" >nul 2>&1
set "RESIDUI="
for /f %%F in ('dir /b /a-d "%CODA%" 2^>nul') do set "RESIDUI=1"

if defined RESIDUI (
    echo         %GIALLO%[ PARZIALE ]%R%
) else (
    echo         %VERDE%[ OK ]%R%
)
echo   %GRIGIO%[3/3]%R% Riavvio del servizio Spooler...
net start spooler >nul 2>&1
if errorlevel 1 (
    echo.
    echo   %ROSSO%[ERRORE]%R% Lo Spooler non si e' riavviato. Riavvia il computer.
    goto fine
)

echo         %VERDE%[ OK ]%R%
echo.
echo %LINEA%
if defined RESIDUI (
    echo   %GIALLO%ATTENZIONE: alcuni file non sono stati eliminati.%R%
) else (
    echo   %VERDE%OPERAZIONE COMPLETATA%R%
)
echo %LINEA%

:fine
echo.
pause
