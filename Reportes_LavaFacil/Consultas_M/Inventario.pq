let
    Validar = if pFechaInicio > pFechaFin or pTopN < 1 or pTopN <> Number.RoundDown(pTopN) or pUmbral < 0 or pUmbral <> Number.RoundDown(pUmbral) then error "Revise fechas, Top N y umbral: valores enteros válidos." else true,
    Fuente = if Validar then Sql.Database(pServidor, pBaseDatos) else error "Parámetros inválidos",
    Datos = Value.NativeQuery(Fuente, "EXEC dbo.SP_Reporte_InventarioStock @UmbralAlerta=@pUmbral", [pUmbral = Int64.From(pUmbral)]),
    Resultado = Table.SelectColumns(Datos, {"IdInventario", "Insumo", "StockActual", "UnidadMedida", "StockMinimo", "FechaActualizacion", "EstadoStock"})
in
    Resultado