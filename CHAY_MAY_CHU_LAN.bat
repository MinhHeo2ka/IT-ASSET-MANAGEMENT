@echo off
chcp 65001 >nul
title IT Asset Management - Cai dat va Khoi chay May chu LAN

:: Neu chua co quyen Admin va chua thu nang quyen, thu xin quyen Admin; neu nguoi dung tu choi / bi IT khoa UAC thi van chay tiep binh thuong!
net session >nul 2>&1
if %errorLevel% neq 0 (
    if "%~1" neq "--no-elevate" (
        echo Dang yeu cau quyen Administrator de tu dong mo Firewall LAN cong 3000/4000...
        powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Start-Process -FilePath '%~f0' -ArgumentList '--no-elevate' -Verb RunAs -ErrorAction Stop } catch { exit 99 }"
        if not errorlevel 99 exit /b
        echo [Thong bao] Tiep tuc chay o che do nguoi dung thuong...
    )
)

cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0SETUP_AND_START_LAN.ps1"
