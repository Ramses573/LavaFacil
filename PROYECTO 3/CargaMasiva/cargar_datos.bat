@echo off
REM ============================================================================
REM Carga masiva de datos LavaFacil usando BCP
REM Uso: .\cargar_datos.bat
REM Requiere: bcp.exe en PATH (viene con SQL Server)
REM ============================================================================

set SERVER=DESKTOP-EEOH9C5\SQLEXPRESS
set DATABASE=LavaFacil
set FMTFILE=C:\Users\jm076\Desktop\LavaFacil\CargaMasiva\carga_masiva.fmt
set DATADIR=C:\Users\jm076\Desktop\LavaFacil\CargaMasiva
set CODEPAGE=65001

echo Cargando datos en %SERVER%.%DATABASE% ...

REM Orden: tablas padre primero, luego hijas (respeta FK)
echo [1/10] Servicios ...
bcp "dbo.Servicios" in "%DATADIR%\dbo_Servicios.csv" -S %SERVER% -d %DATABASE% -T -f "%FMTFILE%" -C %CODEPAGE% -q

echo [2/10] Clientes ...
bcp "dbo.Clientes" in "%DATADIR%\dbo_Clientes.csv" -S %SERVER% -d %DATABASE% -T -f "%FMTFILE%" -C %CODEPAGE% -q

echo [3/10] Empleados ...
bcp "dbo.Empleados" in "%DATADIR%\dbo_Empleados.csv" -S %SERVER% -d %DATABASE% -T -f "%FMTFILE%" -C %CODEPAGE% -q

echo [4/10] Inventario ...
bcp "dbo.Inventario" in "%DATADIR%\dbo_Inventario.csv" -S %SERVER% -d %DATABASE% -T -f "%FMTFILE%" -C %CODEPAGE% -q

echo [5/10] Promociones ...
bcp "dbo.Promociones" in "%DATADIR%\dbo_Promociones.csv" -S %SERVER% -d %DATABASE% -T -f "%FMTFILE%" -C %CODEPAGE% -q

echo [6/10] Pedidos ...
bcp "dbo.Pedidos" in "%DATADIR%\dbo_Pedidos.csv" -S %SERVER% -d %DATABASE% -T -f "%FMTFILE%" -C %CODEPAGE% -q

echo [7/10] DetallePedido ...
bcp "dbo.DetallePedido" in "%DATADIR%\dbo_DetallePedido.csv" -S %SERVER% -d %DATABASE% -T -f "%FMTFILE%" -C %CODEPAGE% -q

echo [8/10] Pagos ...
bcp "dbo.Pagos" in "%DATADIR%\dbo_Pagos.csv" -S %SERVER% -d %DATABASE% -T -f "%FMTFILE%" -C %CODEPAGE% -q

echo [9/10] Recolecciones ...
bcp "dbo.Recolectaciones" in "%DATADIR%\dbo_Recolecciones.csv" -S %SERVER% -d %DATABASE% -T -f "%FMTFILE%" -C %CODEPAGE% -q

echo [10/10] Usuarios ...
bcp "dbo.Usuarios" in "%DATADIR%\dbo_Usuarios.csv" -S %SERVER% -d %DATABASE% -T -f "%FMTFILE%" -C %CODEPAGE% -q

echo.
echo Carga completada. Verificando conteos ...
sqlcmd -S %SERVER% -d %DATABASE% -E -Q "SET NOCOUNT ON; SELECT t.name, COUNT(*) FROM sys.tables t JOIN sys.schemas s ON t.schema_id=s.schema_id WHERE t.is_ms_shipped=0 AND s.name='dbo' GROUP BY t.name ORDER BY t.name" -W
