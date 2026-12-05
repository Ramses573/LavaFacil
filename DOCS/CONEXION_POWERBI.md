# Conexión Power BI / Excel a Reportes LavaFacil (Proyecto 3)

> Guía rápida para que tu compañera conecte los 4 SPs de reportes a **Power BI Desktop** o **Excel (Power Query)** usando **ODBC nativo a SQL Server**.  
> No usa la API web (evita cookies, CORS, auth web).

---

## 1. Requisitos previos

| Qué | Valor |
|---|---|
| **Servidor** | `madrenzo.tail8f3798.ts.net,1433` (Tailscale) o `192.168.0.11,1433` (misma red local) |
| **Base de datos** | `LavaFacil` |
| **Autenticación** | **SQL Server** — usuario `ramses_proyecto` (la contraseña se pide al conectar; no va en el repo) |
| **Driver ODBC** | *ODBC Driver 17/18 for SQL Server* (ya viene con Windows 10/11 y Office). |

> La base vive en el equipo **MADRENZO** (desktop). El puerto 1433 ya está abierto
> para Tailscale (regla *LavaFacil SQL Server (Tailscale)*) y el motor escucha en
> `0.0.0.0:1433`. Si la demo se hace sin Tailscale, usar la IP de la red local.

---

## 2. Power BI Desktop — Pasos

1. **Obtener datos** → **SQL Server** →  
   - Servidor: `madrenzo.tail8f3798.ts.net,1433`  
   - Base de datos: `LavaFacil`  
   - Modo: **Import** (recomendado) o **DirectQuery**.  
   - Autenticación: **Base de datos** → usuario `ramses_proyecto` + su contraseña.

2. En el navegador, **no elijas tablas**. Clic en **Transformar datos** (abre Power Query).

3. En **Editor de Power Query** → **Nueva consulta** → **En blanco** → **Editor avanzado**.  
   Pega una de las consultas de abajo (una por reporte) y dale a **Listo**.

4. Para cada reporte, **crea parámetros** (pestaña *Inicio* → *Administrar parámetros* → *Nuevo parámetro*):
   - `pFechaInicio` → Tipo *Date* → Valor por defecto: `2025-01-01`
   - `pFechaFin` → Tipo *Date* → Valor por defecto: `DateTime.Date(DateTime.LocalNow())`
   - `pTopN` → Tipo *Número entero* → Valor por defecto: `10`
   - `pUmbral` → Tipo *Número entero* → Valor por defecto: `10`

5. En la consulta, reemplaza los valores fijos por los parámetros (ver ejemplos abajo).

6. **Cerrar y aplicar** → ya tienes 4 tablas de reporte con slicers funcionales.

---

## 3. Consultas M (Power Query) — Copia y pega

### 3.1 Ventas por Servicio
```powerquery
let
    Fuente = Sql.Database("madrenzo.tail8f3798.ts.net,1433", "LavaFacil"),
    Ventas = Value.NativeQuery(
        Fuente,
        "EXEC dbo.SP_Reporte_VentasPorServicio @FechaInicio = @pInicio, @FechaFin = @pFin",
        [pInicio = pFechaInicio, pFin = pFechaFin]
    )
in
    Ventas
```

### 3.2 Top Clientes
```powerquery
let
    Fuente = Sql.Database("madrenzo.tail8f3798.ts.net,1433", "LavaFacil"),
    TopClientes = Value.NativeQuery(
        Fuente,
        "EXEC dbo.SP_Reporte_TopClientes @TopN = @pTop, @FechaInicio = @pInicio, @FechaFin = @pFin",
        [pTop = pTopN, pInicio = pFechaInicio, pFin = pFechaFin]
    )
in
    TopClientes
```

### 3.3 Rendimiento de Pedidos
```powerquery
let
    Fuente = Sql.Database("madrenzo.tail8f3798.ts.net,1433", "LavaFacil"),
    Rendimiento = Value.NativeQuery(
        Fuente,
        "EXEC dbo.SP_Reporte_RendimientoPedidos @FechaInicio = @pInicio, @FechaFin = @pFin",
        [pInicio = pFechaInicio, pFin = pFechaFin]
    )
in
    Rendimiento
```

### 3.4 Inventario / Stock
```powerquery
let
    Fuente = Sql.Database("madrenzo.tail8f3798.ts.net,1433", "LavaFacil"),
    Inventario = Value.NativeQuery(
        Fuente,
        "EXEC dbo.SP_Reporte_InventarioStock @UmbralAlerta = @pUmbral",
        [pUmbral = pUmbral]
    )
in
    Inventario
```

---

## 4. Excel (Power Query) — Mismo procedimiento

1. **Datos** → **Obtener datos** → **Desde base de datos** → **Desde SQL Server**.  
   Mismo servidor / BD / autenticación SQL (`ramses_proyecto`).

2. En el navegador → **Transformar datos** → **Editor avanzado** → pega cada consulta M de arriba.

3. **Parámetros** → *Consulta* → *Parámetros* → *Administrar parámetros* → crea los 4 (`pFechaInicio`, `pFechaFin`, `pTopN`, `pUmbral`).

4. Cada consulta queda como una **hoja/tabla** distinta. Insertas **Tablas dinámicas / Gráficos** y usas los parámetros como **segmentadores (slicers)**.

---

## 5. Mapeo visual sugerido (para la profe)

| Reporte | Tipo de gráfico recomendado | Campos clave | Slicers / Filtros |
|---|---|---|---|
| **Ventas por Servicio** | **Barras apiladas** o **Columnas agrupadas** | Eje X: `Servicio` / `Categoria` · Valores: `IngresoTotalGenerado`, `TotalCantidadVendida` | `Desde`, `Hasta` (fechas) |
| **Top Clientes** | **Barras horizontales** (Top N) | Eje Y: `NombreCompleto` · Valores: `MontoTotalGastado` · Tooltip: `TotalPedidosRealizados`, `FechaUltimoPedido` | `Desde`, `Hasta`, `Top N` |
| **Rendimiento Pedidos** | **Donut / Pie** (por estado) + **Línea** (tendencia mensual) | Categoría: `Estado` · Valores: `CantidadPedidos`, `ValorTotalPedidos` | `Desde`, `Hasta` |
| **Inventario / Stock** | **Tabla con formato condicional** + **Barras** (stock vs mínimo) | `Insumo`, `StockActual`, `StockMinimo`, `EstadoStock` | `Umbral` (número) |

> Power BI: usa **Formato condicional** en `EstadoStock` → rojo si contiene "ALERTA", verde si "ÓPTIMO".

---

## 6. Solución de problemas frecuentes

| Problema | Solución |
|---|---|
| *"No se puede conectar al servidor"* | Verifica que **SQL Server Browser** esté corriendo (`services.msc`) y que el firewall permita puerto 1433 / UDP 1434. |
| *"Login failed for user..."* | Tu usuario de Windows debe ser *db_owner* o tener *EXECUTE* en los 4 SPs. Ejecuta en SSMS: `GRANT EXECUTE ON dbo.SP_Reporte_VentasPorServicio TO [TU_DOMINIO\tu_usuario];` (repite para los 4). |
| *Parámetros no aparecen como slicers* | En Power BI: clic derecho en el parámetro → **Convertir en segmento de datos**. |
| *Valores nulos en fechas* | Los SPs ya tienen default (`2025-01-01` / `GETDATE()`), pero en Power BI asegúrate de que los parámetros sean tipo **Date**, no DateTime. |

---

## 7. Entregables del Proyecto 3 (checklist)

- [x] Script BD completo (`PROYECTO 3/Entrega Final/01_Script_Base_Datos/LavaFacil_Final.sql`; los incrementales `SQL/08_Reportes_Proyecto3.sql` y `SQL/09_Indices_Proyecto3.sql` ya están incluidos en ese script)
- [x] **Backup `.bak`** (`PROYECTO 3/Entrega Final/02_Backup/LavaFacil.bak`, verificado con `RESTORE VERIFYONLY`)
- [x] **Código web + API** (`PROYECTO 3/Entrega Final/03_Codigo_Web_y_Servicios/*.zip`)
- [x] **4 reportes gráficos en Power BI**: `PROYECTO 3/Entrega Final/04_Reportes/LavaFacil.pbix`
      (páginas Ventas, Clientes, Pedidos e Inventario; gráficos de barras, dona, KPI y segmentadores)
- [x] **Mismos 4 reportes en la web** en `/#reportes`: gráfico SVG, tabla y **Descargar CSV** por reporte
- [ ] Presentación semana 14 (demo web + APIs + reportes)

---

## 8. Referencia rápida de SPs

```sql
-- 1. Ventas por Servicio
EXEC dbo.SP_Reporte_VentasPorServicio 
    @FechaInicio = '2026-01-01', 
    @FechaFin = '2026-12-31';

-- 2. Top N Clientes
EXEC dbo.SP_Reporte_TopClientes 
    @TopN = 10, 
    @FechaInicio = '2026-01-01', 
    @FechaFin = '2026-12-31';

-- 3. Rendimiento Pedidos
EXEC dbo.SP_Reporte_RendimientoPedidos 
    @FechaInicio = '2026-01-01', 
    @FechaFin = '2026-12-31';

-- 4. Inventario
EXEC dbo.SP_Reporte_InventarioStock 
    @UmbralAlerta = 10;
```

---

**¿Dudas?** Abre un issue en el repo o avísame por WhatsApp.  
¡Éxitos con la presentación!