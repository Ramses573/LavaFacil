# Carga Masiva LavaFacil

Carpeta con archivos CSV, formato BCP y script de carga para poblar la base `LavaFacil` con datos reales del proyecto.

## Contenido
- `dbo_*.csv` — 10 tablas dbo, 6 filas cada una (datos oficiales del backup)
- `carga_masiva.fmt` — Formato BCP 14.0 con mapeo exacto de columnas
- `cargar_datos.bat` — Script Windows que ejecuta `bcp` en orden correcto (respeta FK)

## Uso rápido
```cmd
cd "PROYECTO 3\Entrega Final\05_Carga_Masiva"
.\cargar_datos.bat
```

Las rutas del `.bat` son relativas a la carpeta del script (`%~dp0`), así que se
puede ejecutar desde cualquier ubicación.

## Requisitos
- `bcp.exe` y `sqlcmd.exe` en PATH (instalado con SQL Server Client Tools / SSMS)
- Acceso a la instancia configurada en `cargar_datos.bat`
  (por defecto `madrenzo.tail8f3798.ts.net,1433`)
- Base de datos `LavaFacil` ya creada (estructura desde `01_Script_Base_Datos/LavaFacil_Final.sql`)

La autenticación se controla con la variable `AUTH` al inicio del `.bat`:

```bat
set AUTH=-T                                     REM Windows / Trusted
set AUTH=-U ramses_proyecto -P TU_CLAVE         REM SQL Server
```

## Qué carga (orden de dependencias)
1. Servicios (padre de DetallePedido, Promociones)
2. Clientes (padre de Pedidos, Usuarios)
3. Empleados (padre de Usuarios)
4. Inventario
5. Promociones (hija de Servicios)
6. Pedidos (hija de Clientes)
7. DetallePedido (hija de Pedidos + Servicios)
8. Pagos (hija de Pedidos)
9. Recolecciones (hija de Pedidos)
10. Usuarios (hija de Clientes + Empleados)

## Verificación
Al final el script ejecuta un conteo por tabla. Debe dar 6 filas en cada tabla dbo.

## Nota
Los CSV usan UTF-8 con BOM (codepage 65001). Fechas en formato `yyyy-MM-dd HH:mm:ss.fff`. Booleanos como 1/0.