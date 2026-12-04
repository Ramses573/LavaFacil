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

/// <summary>Conversión tolerante de los valores que devuelve <c>Database.Call</c>.</summary>
static class Val
{
    static bool Vacio(object? v) => v is null or DBNull;

    public static int Int(IReadOnlyDictionary<string, object?> fila, string columna) =>
        fila.TryGetValue(columna, out var v) && !Vacio(v) ? Convert.ToInt32(v, CultureInfo.InvariantCulture) : 0;

    public static decimal Dec(IReadOnlyDictionary<string, object?> fila, string columna) =>
        fila.TryGetValue(columna, out var v) && !Vacio(v) ? Convert.ToDecimal(v, CultureInfo.InvariantCulture) : 0m;

    public static bool Bool(IReadOnlyDictionary<string, object?> fila, string columna) =>
        fila.TryGetValue(columna, out var v) && !Vacio(v) && Convert.ToBoolean(v, CultureInfo.InvariantCulture);

    public static string? Str(IReadOnlyDictionary<string, object?> fila, string columna) =>
        fila.TryGetValue(columna, out var v) && !Vacio(v) ? Convert.ToString(v, CultureInfo.InvariantCulture) : null;

    public static DateTime? Date(IReadOnlyDictionary<string, object?> fila, string columna) =>
        fila.TryGetValue(columna, out var v) && !Vacio(v) ? Convert.ToDateTime(v, CultureInfo.InvariantCulture) : null;
}
