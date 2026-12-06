@echo off
setlocal
title LavaFacil - Backend GraphQL
cd /d "%~dp0"

set "PROYECTO=Proyecto2\03-Backend-GraphQL\LavaFacil.GraphQL"
set "PUERTO=5125"
set "URL=http://localhost:%PUERTO%/graphql"

echo ============================================
echo   LavaFacil - Backend GraphQL
echo ============================================
echo.

where dotnet >nul 2>nul
if errorlevel 1 (
    echo ERROR: no se encontro el comando "dotnet".
    pause
    exit /b 1
)

if not exist "%PROYECTO%\LavaFacil.GraphQL.csproj" (
    echo ERROR: no se encontro el proyecto "%PROYECTO%".
    pause
    exit /b 1
)

set "OCUPADO="
for /f "tokens=2" %%p in ('netstat -ano ^| findstr /i "LISTENING" ^| findstr /c:":%PUERTO% "') do set "OCUPADO=%%p"
if defined OCUPADO (
    echo El puerto %PUERTO% ya esta en uso por el proceso PID %OCUPADO%.
    echo Ejecuta Detener.cmd y vuelve a intentar.
    pause
    exit /b 1
)

if not exist "%PROYECTO%\appsettings.Development.json" (
    echo AVISO: no existe appsettings.Development.json en el backend GraphQL.
    echo Copia appsettings.Development.example.json, completa las tres cadenas
    echo de conexion y guardalo con ese nombre antes de usar GraphQL.
    echo.
)

echo Iniciando GraphQL en %URL% ...
echo Para detener todo usa Detener.cmd
echo.
cd /d "%~dp0%PROYECTO%"
dotnet run
echo.
echo Backend GraphQL detenido.
pause
