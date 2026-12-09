@echo off
setlocal
rem ============================================================
rem  LavaFacil - Revierte la carga masiva de demostracion
rem  Borra solo las filas insertadas por 10_CargaMasiva_DatosReales.sql
rem ============================================================

set SERVIDOR=127.0.0.1,1433
rem Para la laptop cambiar por:  set SERVIDOR=LAPTOP-D0TECCJR\LAVAFACIL2022
set BASE=LavaFacil
set AUTH=-E -C -I

cd /d "%~dp0"

sqlcmd -S %SERVIDOR% %AUTH% -f 65001 -d %BASE% -b -i "11_Reversa_CargaMasiva.sql"
if errorlevel 1 goto error

echo.
echo Reversa completada: la base queda como estaba antes de la carga.
goto fin

:error
echo.
echo ERROR: no se pudo revertir. Verifique que la base tenga la carga aplicada.

:fin
pause
endlocal
