@echo off
setlocal
cd /d "%~dp0"

echo === Prueba del comprobante PDF ===
dotnet run --project "Tests\ComprobantePdf.Pruebas" -c Release -- "%TEMP%\LavaFacil-ComprobantePdf"
if errorlevel 1 (
    echo.
    echo PRUEBA FALLIDA. No se inicia la aplicacion.
    pause
    exit /b 1
)
echo Prueba correcta.
echo.

cd /d "%~dp0LavaFacil.Web"
dotnet run
pause
