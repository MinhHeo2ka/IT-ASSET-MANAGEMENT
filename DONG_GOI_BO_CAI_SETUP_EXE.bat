@echo off
chcp 65001 >nul
title IT Asset Management - Dong goi Bo cai dat Setup.exe (Offline + ON LAN)
cd /d "%~dp0"

echo ==================================================================
echo   DANG DONG GOI BO CAI WINDOWS: IT-Asset-Management-Setup.exe
echo ==================================================================

if not exist "node_modules\@electric-sql\pglite" (
    echo [1/3] Cai dat thu vien Node.js va Co so du lieu nhung...
    call npm install
)

echo [2/3] Khoi tao Prisma Client Windows...
call npm run db:generate

echo [3/3] Bien dich va xuat file IT-Asset-Management-Setup.exe...
call npm run build:desktop

echo.
echo ==================================================================
echo   HOAN TAT! File cai dat nam tai:
echo   apps\desktop\release\IT-Asset-Management-Setup.exe
echo ==================================================================
explorer "%~dp0apps\desktop\release"
pause
