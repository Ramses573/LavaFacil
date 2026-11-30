using System.Data;
using System.Globalization;
using Microsoft.Data.SqlClient;

/// <summary>
/// Rutas de reportes del Proyecto 3: 4 SPs con parámetros de filtrado.
/// Acceso autenticado (requiere login).
/// </summary>
static class ReporteRoutes
{
    static SqlParameter Int(string name, int? value) => new(name, SqlDbType.Int) { Value = (object?)value ?? DBNull.Value };
    static SqlParameter Date(string name, DateOnly? value) => new(name, SqlDbType.Date) { Value = value is null ? DBNull.Value : value.Value.ToDateTime(TimeOnly.MinValue) };

    public static void Map(RouteGroupBuilder api)
    {
        // ---------- REPORTE 1: Ventas e Ingresos por Tipo de Servicio ----------
        api.MapGet("/reportes/ventas", async (HttpContext ctx, Database db, DateOnly? desde, DateOnly? hasta) =>
            await db.Call("SP_Reporte_VentasPorServicio", new[] {
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }));

        // ---------- REPORTE 2: Top Clientes (Fidelización) ----------
        api.MapGet("/reportes/top-clientes", async (HttpContext ctx, Database db, int? top, DateOnly? desde, DateOnly? hasta) =>
            await db.Call("SP_Reporte_TopClientes", new[] {
                Int("TopN", top ?? 10),
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }));

        // ---------- REPORTE 3: Rendimiento de Pedidos por Estado ----------
        api.MapGet("/reportes/rendimiento-pedidos", async (HttpContext ctx, Database db, DateOnly? desde, DateOnly? hasta) =>
            await db.Call("SP_Reporte_RendimientoPedidos", new[] {
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }));

        // ---------- REPORTE 4: Control de Inventario y Stock ----------
        api.MapGet("/reportes/inventario", async (HttpContext ctx, Database db, int? umbral) =>
            await db.Call("SP_Reporte_InventarioStock", new[] {
                Int("UmbralAlerta", umbral ?? 10)
            }));
    }
}