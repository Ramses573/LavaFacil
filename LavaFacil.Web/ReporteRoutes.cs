using System.Data;
using Microsoft.Data.SqlClient;

/// <summary>
/// Rutas de reportes del Proyecto 3: 4 SPs con parámetros de filtrado.
/// Solo personal (Empleado/Administrador) por política de autorización: un cliente
/// recibe 403. Los SPs se dejan sin parámetro de usuario para que Power BI pueda
/// ejecutarlos con una cuenta de solo lectura. Cada SP se proyecta a un contrato
/// tipado (ver ReporteDtos.cs) en lugar de devolver filas sin tipo.
/// </summary>
static class ReporteRoutes
{
    static SqlParameter Int(string name, int? value) => new(name, SqlDbType.Int) { Value = (object?)value ?? DBNull.Value };
    static SqlParameter Date(string name, DateOnly? value) => new(name, SqlDbType.Date) { Value = value is null ? DBNull.Value : value.Value.ToDateTime(TimeOnly.MinValue) };

    static async Task<IResult> Ejecutar<T>(
        Database db,
        string procedimiento,
        SqlParameter[] parametros,
        Func<IReadOnlyDictionary<string, object?>, T> convertir)
    {
        var data = await db.Call(procedimiento, parametros);
        return Results.Json(new ReportResult<T>(
            data.Rows.Select(convertir).ToArray(),
            data.Server,
            data.DatabaseName,
            data.CheckedAt));
    }

    public static void Map(RouteGroupBuilder api)
    {
        // ---------- REPORTE 1: Ventas e Ingresos por Tipo de Servicio ----------
        api.MapGet("/reportes/ventas", async (HttpContext ctx, Database db, DateOnly? desde, DateOnly? hasta) =>
            await Ejecutar(db, "SP_Reporte_VentasPorServicio", new[] {
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }, VentasPorServicio.From)).RequireAuthorization(p => p.RequireRole("Administrador", "Empleado"));

        // ---------- REPORTE 2: Top Clientes (Fidelización) ----------
        api.MapGet("/reportes/top-clientes", async (HttpContext ctx, Database db, int? top, DateOnly? desde, DateOnly? hasta) =>
            await Ejecutar(db, "SP_Reporte_TopClientes", new[] {
                Int("TopN", top ?? 10),
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }, TopCliente.From)).RequireAuthorization(p => p.RequireRole("Administrador", "Empleado"));

        // ---------- REPORTE 3: Rendimiento de Pedidos por Estado ----------
        api.MapGet("/reportes/rendimiento-pedidos", async (HttpContext ctx, Database db, DateOnly? desde, DateOnly? hasta) =>
            await Ejecutar(db, "SP_Reporte_RendimientoPedidos", new[] {
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }, RendimientoPedido.From)).RequireAuthorization(p => p.RequireRole("Administrador", "Empleado"));

        // ---------- REPORTE 4: Control de Inventario y Stock ----------
        api.MapGet("/reportes/inventario", async (HttpContext ctx, Database db, int? umbral) =>
            await Ejecutar(db, "SP_Reporte_InventarioStock", new[] {
                Int("UmbralAlerta", umbral ?? 10)
            }, InventarioStock.From)).RequireAuthorization(p => p.RequireRole("Administrador", "Empleado"));

        // ---------- REPORTE 5: Análisis de crecimiento ----------
        // 5A: tendencia mensual con LAG() y acumulado.
        api.MapGet("/reportes/crecimiento-mensual", async (HttpContext ctx, Database db, DateOnly? desde, DateOnly? hasta) =>
            await Ejecutar(db, "SP_Reporte_CrecimientoMensual", new[] {
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }, CrecimientoMensual.From)).RequireAuthorization(p => p.RequireRole("Administrador", "Empleado"));

        // 5B: participación por servicio con RANK() y acumulado (Pareto).
        api.MapGet("/reportes/participacion-servicios", async (HttpContext ctx, Database db, DateOnly? desde, DateOnly? hasta) =>
            await Ejecutar(db, "SP_Reporte_ParticipacionServicios", new[] {
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }, ParticipacionServicio.From)).RequireAuthorization(p => p.RequireRole("Administrador", "Empleado"));

        // 5C: reincidencia por segmento de cliente.
        api.MapGet("/reportes/reincidencia-clientes", async (HttpContext ctx, Database db, DateOnly? desde, DateOnly? hasta) =>
            await Ejecutar(db, "SP_Reporte_ReincidenciaClientes", new[] {
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }, ReincidenciaCliente.From)).RequireAuthorization(p => p.RequireRole("Administrador", "Empleado"));

        // ---------- REPORTE 6: Estacionalidad y proyección ----------
        // 6A: meses continuos con promedio móvil, percentil e interanual.
        api.MapGet("/reportes/estacionalidad", async (HttpContext ctx, Database db, DateOnly? desde, DateOnly? hasta) =>
            await Ejecutar(db, "SP_Reporte_EstacionalidadMensual", new[] {
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }, EstacionalidadMes.From)).RequireAuthorization(p => p.RequireRole("Administrador", "Empleado"));

        // 6B: proyección por regresión lineal (mínimos cuadrados en SQL) + meses futuros.
        api.MapGet("/reportes/proyeccion", async (HttpContext ctx, Database db, int? meses, DateOnly? desde, DateOnly? hasta) =>
            await Ejecutar(db, "SP_Reporte_ProyeccionTendencia", new[] {
                Int("MesesProyeccion", meses is null ? null : Math.Clamp(meses.Value, 1, 12)),
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }, ProyeccionTendencia.From)).RequireAuthorization(p => p.RequireRole("Administrador", "Empleado"));

        // 6C: matriz día × franja horaria (pivote condicional + NTILE).
        api.MapGet("/reportes/distribucion-semanal", async (HttpContext ctx, Database db, DateOnly? desde, DateOnly? hasta) =>
            await Ejecutar(db, "SP_Reporte_DistribucionSemanaHorario", new[] {
                Date("FechaInicio", desde),
                Date("FechaFin", hasta)
            }, DistribucionSemana.From)).RequireAuthorization(p => p.RequireRole("Administrador", "Empleado"));
    }
}
