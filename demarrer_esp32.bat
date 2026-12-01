@echo off
REM Double-clic = lance TOUT le projet : serveur web + detecteur IA connecte a l'ESP32-CAM.

set SCRIPT=%~dp0start_all.ps1
if exist "%~dp0drowsiness-system-v3\start_all.ps1" set SCRIPT=%~dp0drowsiness-system-v3\start_all.ps1

REM IP de l'ESP32-CAM ("auto" = detecte <reseau_local>.200 automatiquement, ou indiquez une IP fixe)
set ESP32_IP=auto

echo ========================================================
echo   Lancement Driver Safety Monitor (ESP32-CAM + Web)
echo   IP ESP32-CAM : %ESP32_IP%
echo ========================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Esp32 %ESP32_IP%
pause
