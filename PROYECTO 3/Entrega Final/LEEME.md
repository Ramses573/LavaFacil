# LavaFácil — Entrega final (TI-156, III Cuatrimestre 2026)

Carpeta de entrega del **Proyecto Final**: script de la base de datos, backup,
código del sitio web y servicios, los 4 reportes en Power BI y la carga masiva.

| Carpeta | Contenido |
|---|---|
| `01_Script_Base_Datos/` | `LavaFacil_Final.sql` — script SSMS con estructura + datos + programación (14 tablas, 110 procedimientos, 38 índices, 12 FK, 2 triggers). Crea la base si no existe. |
| `02_Backup/` | `LavaFacil.bak` — backup completo (SQL Server 2022, comprimido, con CHECKSUM). Verificado con `RESTORE VERIFYONLY`. |
| `03_Codigo_Web_y_Servicios/` | `LavaFacil.Web.zip` — SPA + API REST (minimal API, .NET). `LavaFacil.GraphQL.zip` — API GraphQL del Proyecto 2. |
| `04_Reportes/` | `LavaFacil.pbix` (4 páginas, 17 visuales), los 4 SP de reportes (`01_Crear_O_Actualizar_Reportes.sql`), los 3 SP analíticos del análisis de crecimiento (`02_Reportes_Avanzados.sql`), los 3 SP de estacionalidad y proyección (`03_Reportes_Estacionalidad.sql`), consultas M, tema, guía de demostración y evidencia de resultados. |
| `05_Carga_Masiva/` | Carga masiva realista (`10_CargaMasiva_DatosReales.sql` + `Cargar_DatosReales.cmd`) y su reversa (`11_Reversa_CargaMasiva.sql` + `Revertir_DatosReales.cmd`); además `bcp` + formato + CSV de las 11 tablas. Ver `README.md`. |

Documentos sueltos: `GUION_DEMOSTRACION.md` (recorrido manual y guion de la
presentación) y `HISTORIAS_DE_USUARIO_Y_PRUEBAS.md` (historias, fases y registro
de pruebas).

## 1. Restaurar la base desde el script (recomendado)

1. Abrir SQL Server Management Studio.
2. **Consulta → Modo SQLCMD** (obligatorio, el script usa `:ON ERROR EXIT`).
3. Abrir `01_Script_Base_Datos/LavaFacil_Final.sql`.
4. Ejecutar sobre una instancia donde la base `LavaFacil` **no exista o esté vacía**.
   El script crea la base, las tablas, los datos y toda la programación.

> Las cuentas del script usan la clave de demostración `LavaFacil2026!`.
> Cámbiala desde la aplicación (Perfil → Cambiar clave) después de entrar.
> Los hashes reales de la base no se publican en el repositorio.

## 2. Restaurar desde el backup

```sql
RESTORE DATABASE [LavaFacil]
FROM DISK = N'<ruta>\02_Backup\LavaFacil.bak'
WITH REPLACE, RECOVERY;
```

Requiere SQL Server 2022 (o superior). El backup se generó en el equipo `MADRENZO`.

## 3. Aplicar solo los reportes sobre una base ya existente

`04_Reportes/01_Crear_O_Actualizar_Reportes.sql` crea o actualiza los 4
procedimientos de reporte (`CREATE OR ALTER`, no borra datos):

- `SP_Reporte_VentasPorServicio`
- `SP_Reporte_TopClientes`
- `SP_Reporte_RendimientoPedidos`
- `SP_Reporte_InventarioStock`

`04_Reportes/02_Reportes_Avanzados.sql` agrega los 3 procedimientos del
**análisis de crecimiento** (también `CREATE OR ALTER`, solo lectura):

- `SP_Reporte_CrecimientoMensual` — ventas mes a mes con `LAG()` y acumulado.
- `SP_Reporte_ParticipacionServicios` — `RANK()` y % acumulado (Pareto).
- `SP_Reporte_ReincidenciaClientes` — segmentación de clientes por frecuencia.

`04_Reportes/03_Reportes_Estacionalidad.sql` agrega los 3 procedimientos de
**estacionalidad y proyección** (también `CREATE OR ALTER`, solo lectura):

- `SP_Reporte_EstacionalidadMensual` — calendario con CTE recursiva, promedio móvil de 3 meses, `LAG(…, 12)` interanual y `PERCENT_RANK()`.
- `SP_Reporte_ProyeccionTendencia` — regresión lineal por mínimos cuadrados en SQL con R² y meses proyectados.
- `SP_Reporte_DistribucionSemanaHorario` — matriz día × franja horaria (pivote condicional, `DENSE_RANK()`, `NTILE(4)`).

## 4. Carga masiva para la demostración (opcional)

Para mostrar los reportes con volumen real se puede agregar la carga masiva
(suma 2.500 clientes, 10.000 pedidos y sus pagos/recolecciones; no borra nada):

```cmd
cd "05_Carga_Masiva"
Cargar_DatosReales.cmd
```

Se revierte con `Revertir_DatosReales.cmd`. Detalles en `05_Carga_Masiva/README.md`.

## 5. Ejecutar el sitio web

```bash
dotnet run --project LavaFacil.Web
```

En la primera ejecución la aplicación pide la conexión a SQL Server
(servidor, base, usuario y contraseña). No se guarda nada en el código.

## 6. Abrir los reportes

Abrir `04_Reportes/LavaFacil.pbix` con Power BI Desktop. Los parámetros
`pServidor`, `pBaseDatos`, `pFechaInicio`, `pFechaFin`, `pTopN` y `pUmbral`
están documentados en `04_Reportes/Guia_demostracion_LavaFacil.txt`.

> **Antes de presentar**, seguir `04_Reportes/ACTUALIZAR_CONEXION_POWERBI.txt`:
> el modelo guardado aún apunta al servidor de la laptop y hay que cambiarlo a
> `madrenzo.tail8f3798.ts.net,1433`.

Dentro del sitio, en `/#reportes` (requiere iniciar sesión como empleado o
administrador) están los 4 reportes de Power BI más dos botones analíticos:
**Análisis de Crecimiento** (crecimiento mensual, participación por servicio y
reincidencia) y **Estacionalidad y proyección** (meses pico con promedio móvil,
proyección del próximo trimestre por regresión lineal y distribución
día × franja horaria).
Cada vista muestra gráfico SVG, tabla y botón **Descargar CSV** con el rango de
fechas aplicado.

## Verificación rápida

| Comprobación | Resultado esperado |
|---|---|
| Restaurar el script en una base vacía | 14 tablas, 110 procedimientos, 38 índices |
| `EXEC dbo.SP_Reporte_RendimientoPedidos '2026-11-25','2026-11-25'` | 4 pedidos, ₡14.000 |
| Abrir el `.pbix` | 4 páginas: Ventas, Clientes, Pedidos, Inventario |
| Iniciar sesión con la clave demo | `LavaFacil2026!` |
