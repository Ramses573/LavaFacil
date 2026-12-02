let
    Validar = if pUmbral < 0 or pUmbral <> Number.RoundDown(pUmbral) then error "Revise el umbral: debe ser un entero mayor o igual a 0." else true,
    Fuente = if Validar then Sql.Database(pServidor, pBaseDatos) else error "Parámetros inválidos",
    Datos = Value.NativeQuery(Fuente, "EXEC dbo.SP_Reporte_InventarioStock @UmbralAlerta=@pUmbral", [pUmbral = Int64.From(pUmbral)]),
    Resultado = Table.SelectColumns(Datos, {"IdInventario", "Insumo", "StockActual", "UnidadMedida", "StockMinimo", "FechaActualizacion", "EstadoStock"})
in
    Resultado