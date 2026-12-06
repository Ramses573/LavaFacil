@echo off
setlocal
title LavaFacil - Iniciar sitio web
cd /d "%~dp0"

set "PROYECTO=LavaFacil.Web"
set "PUERTO=5088"
set "URL=http://127.0.0.1:%PUERTO%"

echo ============================================
echo   LavaFacil - Sitio web + API
echo ============================================
echo.

REM --- 1. Requisitos -----------------------------------------------------------
where dotnet >nul 2>nul
if errorlevel 1 (
    echo ERROR: no se encontro el comando "dotnet".
    echo Instala el SDK de .NET 9 y vuelve a intentarlo.
    pause
    exit /b 1
)

if not exist "%PROYECTO%\%PROYECTO%.csproj" (
    echo ERROR: no se encontro "%PROYECTO%\%PROYECTO%.csproj".
    echo Ejecuta este archivo desde la raiz del repositorio.
    pause
    exit /b 1
)

REM --- 2. Puerto libre ---------------------------------------------------------
set "OCUPADO="
for /f "tokens=2" %%p in ('netstat -ano ^| findstr /i "LISTENING" ^| findstr /c:":%PUERTO% "') do set "OCUPADO=%%p"
if defined OCUPADO (
    echo El puerto %PUERTO% ya esta en uso por el proceso PID %OCUPADO%.
    echo Cierra esa ventana o ejecuta Detener.cmd y vuelve a intentar.
    pause
    exit /b 1
)

REM --- 3. Pruebas del comprobante PDF -----------------------------------------
echo [1/2] Ejecutando pruebas del comprobante PDF...
dotnet run --project "Tests\ComprobantePdf.Pruebas" -c Release -- "%TEMP%\LavaFacil-ComprobantePdf"
if errorlevel 1 (
    echo.
    echo PRUEBA FALLIDA. No se inicia la aplicacion.
    pause
    exit /b 1
)
echo Prueba correcta.
echo.

REM --- 4. Sitio web ------------------------------------------------------------
echo [2/2] Iniciando el sitio web en %URL%
echo       Primera vez: la app pide los datos de conexion a SQL Server.
echo       Para detener todo usa Detener.cmd
echo.
cd /d "%~dp0%PROYECTO%"
dotnet run
if errorlevel 1 (
    echo.
    echo La aplicacion termino con error. Revisa el mensaje anterior.
)
echo.
echo Sitio web detenido.
pause
