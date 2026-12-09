using System.Globalization;
using System.Text.Json.Serialization;

/// <summary>
/// Contratos tipados de los reportes del Proyecto 3.
/// Los nombres de propiedad conservan el nombre de columna que devuelve el SP
/// (JsonPropertyName) para no romper el contrato que consume la interfaz.
/// </summary>
public sealed record ReportResult<T>(
    IReadOnlyList<T> Rows,
    string Server,
    string DatabaseName,
    DateTimeOffset CheckedAt);

public sealed record VentasPorServicio(
    [property: JsonPropertyName("IdServicio")] int IdServicio,
    [property: JsonPropertyName("Servicio")] string? Servicio,
    [property: JsonPropertyName("Categoria")] string? Categoria,
    [property: JsonPropertyName("PrecioUnitario")] decimal PrecioUnitario,
    [property: JsonPropertyName("TotalCantidadVendida")] decimal TotalCantidadVendida,
    [property: JsonPropertyName("IngresoTotalGenerado")] decimal IngresoTotalGenerado,
    [property: JsonPropertyName("TotalPedidosDistintos")] int TotalPedidosDistintos)
{
    public static VentasPorServicio From(IReadOnlyDictionary<string, object?> fila) => new(
        Val.Int(fila, "IdServicio"),
        Val.Str(fila, "Servicio"),
        Val.Str(fila, "Categoria"),
        Val.Dec(fila, "PrecioUnitario"),
        Val.Dec(fila, "TotalCantidadVendida"),
        Val.Dec(fila, "IngresoTotalGenerado"),
        Val.Int(fila, "TotalPedidosDistintos"));
}

public sealed record TopCliente(
    [property: JsonPropertyName("IdCliente")] int IdCliente,
    [property: JsonPropertyName("Cedula")] string? Cedula,
    [property: JsonPropertyName("NombreCompleto")] string? NombreCompleto,
    [property: JsonPropertyName("Telefono")] string? Telefono,
    [property: JsonPropertyName("Email")] string? Email,
    [property: JsonPropertyName("Activo")] bool Activo,
    [property: JsonPropertyName("TotalPedidosRealizados")] int TotalPedidosRealizados,
    [property: JsonPropertyName("MontoTotalGastado")] decimal MontoTotalGastado,
    [property: JsonPropertyName("FechaUltimoPedido")] DateTime? FechaUltimoPedido)
{
    public static TopCliente From(IReadOnlyDictionary<string, object?> fila) => new(
        Val.Int(fila, "IdCliente"),
        Val.Str(fila, "Cedula"),
        Val.Str(fila, "NombreCompleto"),
        Val.Str(fila, "Telefono"),
        Val.Str(fila, "Email"),
        Val.Bool(fila, "Activo"),
        Val.Int(fila, "TotalPedidosRealizados"),
        Val.Dec(fila, "MontoTotalGastado"),
        Val.Date(fila, "FechaUltimoPedido"));
}

public sealed record RendimientoPedido(
    [property: JsonPropertyName("Estado")] string? Estado,
    [property: JsonPropertyName("CantidadPedidos")] int CantidadPedidos,
    [property: JsonPropertyName("ValorTotalPedidos")] decimal ValorTotalPedidos,
    [property: JsonPropertyName("PromedioValorPedido")] decimal PromedioValorPedido,
    [property: JsonPropertyName("PrimerPedidoEnRango")] DateTime? PrimerPedidoEnRango,
    [property: JsonPropertyName("UltimoPedidoEnRango")] DateTime? UltimoPedidoEnRango)
{
    public static RendimientoPedido From(IReadOnlyDictionary<string, object?> fila) => new(
        Val.Str(fila, "Estado"),
        Val.Int(fila, "CantidadPedidos"),
        Val.Dec(fila, "ValorTotalPedidos"),
        Val.Dec(fila, "PromedioValorPedido"),
        Val.Date(fila, "PrimerPedidoEnRango"),
        Val.Date(fila, "UltimoPedidoEnRango"));
}

public sealed record InventarioStock(
    [property: JsonPropertyName("IdInventario")] int IdInventario,
    [property: JsonPropertyName("Insumo")] string? Insumo,
    [property: JsonPropertyName("StockActual")] decimal StockActual,
    [property: JsonPropertyName("UnidadMedida")] string? UnidadMedida,
    [property: JsonPropertyName("StockMinimo")] decimal StockMinimo,
    [property: JsonPropertyName("FechaActualizacion")] DateTime? FechaActualizacion,
    [property: JsonPropertyName("EstadoStock")] string? EstadoStock)
{
    public static InventarioStock From(IReadOnlyDictionary<string, object?> fila) => new(
        Val.Int(fila, "IdInventario"),
        Val.Str(fila, "Insumo"),
        Val.Dec(fila, "StockActual"),
        Val.Str(fila, "UnidadMedida"),
        Val.Dec(fila, "StockMinimo"),
        Val.Date(fila, "FechaActualizacion"),
        Val.Str(fila, "EstadoStock"));
}

// ---------- Reportes avanzados: Análisis de crecimiento ----------

public sealed record CrecimientoMensual(
    [property: JsonPropertyName("Mes")] DateTime? Mes,
    [property: JsonPropertyName("Periodo")] string? Periodo,
    [property: JsonPropertyName("Pedidos")] int Pedidos,
    [property: JsonPropertyName("Clientes")] int Clientes,
    [property: JsonPropertyName("Ingresos")] decimal Ingresos,
    [property: JsonPropertyName("TicketPromedio")] decimal TicketPromedio,
    [property: JsonPropertyName("IngresosMesAnterior")] decimal? IngresosMesAnterior,
    [property: JsonPropertyName("VariacionPorcentual")] decimal? VariacionPorcentual,
    [property: JsonPropertyName("IngresoAcumulado")] decimal IngresoAcumulado)
{
    public static CrecimientoMensual From(IReadOnlyDictionary<string, object?> fila) => new(
        Val.Date(fila, "Mes"),
        Val.Str(fila, "Periodo"),
        Val.Int(fila, "Pedidos"),
        Val.Int(fila, "Clientes"),
        Val.Dec(fila, "Ingresos"),
        Val.Dec(fila, "TicketPromedio"),
        Val.DecN(fila, "IngresosMesAnterior"),
        Val.DecN(fila, "VariacionPorcentual"),
        Val.Dec(fila, "IngresoAcumulado"));
}

public sealed record ParticipacionServicio(
    [property: JsonPropertyName("IdServicio")] int IdServicio,
    [property: JsonPropertyName("Servicio")] string? Servicio,
    [property: JsonPropertyName("CantidadVendida")] decimal CantidadVendida,
    [property: JsonPropertyName("Ingreso")] decimal Ingreso,
    [property: JsonPropertyName("Pedidos")] int Pedidos,
    [property: JsonPropertyName("Posicion")] int Posicion,
    [property: JsonPropertyName("ParticipacionPorcentual")] decimal ParticipacionPorcentual,
    [property: JsonPropertyName("ParticipacionAcumulada")] decimal ParticipacionAcumulada)
{
    public static ParticipacionServicio From(IReadOnlyDictionary<string, object?> fila) => new(
        Val.Int(fila, "IdServicio"),
        Val.Str(fila, "Servicio"),
        Val.Dec(fila, "CantidadVendida"),
        Val.Dec(fila, "Ingreso"),
        Val.Int(fila, "Pedidos"),
        Val.Int(fila, "Posicion"),
        Val.Dec(fila, "ParticipacionPorcentual"),
        Val.Dec(fila, "ParticipacionAcumulada"));
}

public sealed record ReincidenciaCliente(
    [property: JsonPropertyName("Segmento")] string? Segmento,
    [property: JsonPropertyName("Clientes")] int Clientes,
    [property: JsonPropertyName("PorcentajeClientes")] decimal PorcentajeClientes,
    [property: JsonPropertyName("Pedidos")] int Pedidos,
    [property: JsonPropertyName("GastoTotal")] decimal GastoTotal,
    [property: JsonPropertyName("TicketPromedio")] decimal TicketPromedio,
    [property: JsonPropertyName("GastoPromedioPorCliente")] decimal GastoPromedioPorCliente,
    [property: JsonPropertyName("DiasPromedioEntrePedidos")] decimal DiasPromedioEntrePedidos)
{
    public static ReincidenciaCliente From(IReadOnlyDictionary<string, object?> fila) => new(
        Val.Str(fila, "Segmento"),
        Val.Int(fila, "Clientes"),
        Val.Dec(fila, "PorcentajeClientes"),
        Val.Int(fila, "Pedidos"),
        Val.Dec(fila, "GastoTotal"),
        Val.Dec(fila, "TicketPromedio"),
        Val.Dec(fila, "GastoPromedioPorCliente"),
        Val.Dec(fila, "DiasPromedioEntrePedidos"));
}

// ---------- Reporte 6: Estacionalidad y proyección ----------

public sealed record EstacionalidadMes(
    [property: JsonPropertyName("Mes")] DateTime? Mes,
    [property: JsonPropertyName("Periodo")] string? Periodo,
    [property: JsonPropertyName("Pedidos")] int Pedidos,
    [property: JsonPropertyName("Ingresos")] decimal Ingresos,
    [property: JsonPropertyName("PromedioMovil3Meses")] decimal PromedioMovil3Meses,
    [property: JsonPropertyName("IngresosAnioAnterior")] decimal? IngresosAnioAnterior,
    [property: JsonPropertyName("VariacionInteranualPorcentual")] decimal? VariacionInteranualPorcentual,
    [property: JsonPropertyName("Percentil")] decimal Percentil,
    [property: JsonPropertyName("Intensidad")] string? Intensidad)
{
    public static EstacionalidadMes From(IReadOnlyDictionary<string, object?> fila) => new(
        Val.Date(fila, "Mes"),
        Val.Str(fila, "Periodo"),
        Val.Int(fila, "Pedidos"),
        Val.Dec(fila, "Ingresos"),
        Val.Dec(fila, "PromedioMovil3Meses"),
        Val.DecN(fila, "IngresosAnioAnterior"),
        Val.DecN(fila, "VariacionInteranualPorcentual"),
        Val.Dec(fila, "Percentil"),
        Val.Str(fila, "Intensidad"));
}

public sealed record ProyeccionTendencia(
    [property: JsonPropertyName("Mes")] DateTime? Mes,
    [property: JsonPropertyName("Periodo")] string? Periodo,
    [property: JsonPropertyName("Tipo")] string? Tipo,
    [property: JsonPropertyName("Ingresos")] decimal? Ingresos,
    [property: JsonPropertyName("IngresosAjustados")] decimal IngresosAjustados,
    [property: JsonPropertyName("PendienteMensual")] decimal PendienteMensual,
    [property: JsonPropertyName("Intercepto")] decimal Intercepto,
    [property: JsonPropertyName("Rcuadrado")] decimal? Rcuadrado)
{
    public static ProyeccionTendencia From(IReadOnlyDictionary<string, object?> fila) => new(
        Val.Date(fila, "Mes"),
        Val.Str(fila, "Periodo"),
        Val.Str(fila, "Tipo"),
        Val.DecN(fila, "Ingresos"),
        Val.Dec(fila, "IngresosAjustados"),
        Val.Dec(fila, "PendienteMensual"),
        Val.Dec(fila, "Intercepto"),
        Val.DecN(fila, "Rcuadrado"));
}

public sealed record DistribucionSemana(
    [property: JsonPropertyName("DiaSemana")] string? DiaSemana,
    [property: JsonPropertyName("Pedidos")] int Pedidos,
    [property: JsonPropertyName("Madrugada")] int Madrugada,
    [property: JsonPropertyName("Manana")] int Manana,
    [property: JsonPropertyName("Tarde")] int Tarde,
    [property: JsonPropertyName("Noche")] int Noche,
    [property: JsonPropertyName("Ingresos")] decimal Ingresos,
    [property: JsonPropertyName("TicketPromedio")] decimal TicketPromedio,
    [property: JsonPropertyName("PuestoVolumen")] int PuestoVolumen,
    [property: JsonPropertyName("Cuartil")] int Cuartil,
    [property: JsonPropertyName("Clasificacion")] string? Clasificacion)
{
    public static DistribucionSemana From(IReadOnlyDictionary<string, object?> fila) => new(
        Val.Str(fila, "DiaSemana"),
        Val.Int(fila, "Pedidos"),
        Val.Int(fila, "Madrugada"),
        Val.Int(fila, "Manana"),
        Val.Int(fila, "Tarde"),
        Val.Int(fila, "Noche"),
        Val.Dec(fila, "Ingresos"),
        Val.Dec(fila, "TicketPromedio"),
        Val.Int(fila, "PuestoVolumen"),
        Val.Int(fila, "Cuartil"),
        Val.Str(fila, "Clasificacion"));
}

/// <summary>Conversión tolerante de los valores que devuelve <c>Database.Call</c>.</summary>
static class Val
{
    static bool Vacio(object? v) => v is null or DBNull;

    public static int Int(IReadOnlyDictionary<string, object?> fila, string columna) =>
        fila.TryGetValue(columna, out var v) && !Vacio(v) ? Convert.ToInt32(v, CultureInfo.InvariantCulture) : 0;

    public static decimal Dec(IReadOnlyDictionary<string, object?> fila, string columna) =>
        fila.TryGetValue(columna, out var v) && !Vacio(v) ? Convert.ToDecimal(v, CultureInfo.InvariantCulture) : 0m;

    public static decimal? DecN(IReadOnlyDictionary<string, object?> fila, string columna) =>
        fila.TryGetValue(columna, out var v) && !Vacio(v) ? Convert.ToDecimal(v, CultureInfo.InvariantCulture) : null;

    public static bool Bool(IReadOnlyDictionary<string, object?> fila, string columna) =>
        fila.TryGetValue(columna, out var v) && !Vacio(v) && Convert.ToBoolean(v, CultureInfo.InvariantCulture);

    public static string? Str(IReadOnlyDictionary<string, object?> fila, string columna) =>
        fila.TryGetValue(columna, out var v) && !Vacio(v) ? Convert.ToString(v, CultureInfo.InvariantCulture) : null;

    public static DateTime? Date(IReadOnlyDictionary<string, object?> fila, string columna) =>
        fila.TryGetValue(columna, out var v) && !Vacio(v) ? Convert.ToDateTime(v, CultureInfo.InvariantCulture) : null;
}
