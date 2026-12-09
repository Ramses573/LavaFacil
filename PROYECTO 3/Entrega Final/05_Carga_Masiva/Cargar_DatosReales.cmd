@echo off
setlocal
rem ============================================================
rem  LavaFacil - Carga masiva de datos realistas para demostracion
rem  Agrega 2.500 clientes, 10.000 pedidos, pagos, recolecciones,
rem  18 insumos y 6 promociones SIN borrar los datos existentes.
rem  Requiere sqlcmd (SQL Server Client Tools).
rem  -f 65001 es obligatorio: el script usa acentos en UTF-8.
rem ============================================================

set SERVIDOR=127.0.0.1,1433
rem Para la laptop cambiar por:  set SERVIDOR=LAPTOP-D0TECCJR\LAVAFACIL2022
set BASE=LavaFacil
rem Windows/Trusted:  set AUTH=-E -C -I
rem SQL:              set AUTH=-U ramses_proyecto -P TU_CLAVE
set AUTH=-E -C -I

cd /d "%~dp0"

echo.
echo Servidor: %SERVIDOR%   Base: %BASE%
echo.

sqlcmd -S %SERVIDOR% %AUTH% -f 65001 -d %BASE% -b -i "10_CargaMasiva_DatosReales.sql"
if errorlevel 1 goto error

echo.
echo Carga completada. Para revertirla ejecute Revertir_DatosReales.cmd
goto fin

:error
echo.
echo ERROR: la carga no se aplico. La transaccion se revirtio completa.

:fin
pause
endlocal
