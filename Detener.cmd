@echo off
setlocal
title LavaFacil - Detener todo
cd /d "%~dp0"

set "MODO=%~1"
if /i "%MODO%"=="sql" goto :confirmar_sql
if /i "%MODO%"=="todo" goto :confirmar_sql

echo ============================================
echo   LavaFacil - detener sitio web y GraphQL
echo ============================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Tools\Detener-LavaFacil.ps1"
echo.
echo Tip: "Detener.cmd sql" tambien detiene los servicios de SQL Server.
echo.
pause
exit /b 0

:confirmar_sql
echo ============================================
echo   LavaFacil - detener TODO (incluye SQL Server)
echo ============================================
echo Se detendran el sitio web, el backend GraphQL y los servicios de
echo SQL Server. La base LavaFacil dejara de estar disponible hasta que
echo vuelvas a iniciar el servicio (services.msc o "net start").
echo.
choice /c SN /m "Continuar? [S=Si, N=No]"
if errorlevel 2 goto :cancelado
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Tools\Detener-LavaFacil.ps1" -DetenerSql
echo.
echo Para volver a levantar SQL Server: abre services.msc y ejecuta el
echo servicio "SQL Server (MSSQLSERVER)" (o el de tu instancia).
echo.
pause
exit /b 0

:cancelado
echo Operacion cancelada.
pause
exit /b 1
