let
    Validar = if pFechaInicio > pFechaFin or pTopN < 1 or pTopN <> Number.RoundDown(pTopN) or pUmbral < 0 or pUmbral <> Number.RoundDown(pUmbral) then error "Revise fechas, Top N y umbral: valores enteros válidos." else true,
    Fuente = if Validar then Sql.Database(pServidor, pBaseDatos) else error "Parámetros inválidos",
    Datos = Value.NativeQuery(Fuente, "EXEC dbo.SP_Reporte_VentasPorServicio @FechaInicio=@pInicio, @FechaFin=@pFin", [pInicio = DateTime.From(pFechaInicio), pFin = DateTime.From(Date.AddDays(pFechaFin, 1)) - #duration(0,0,0,0.003)]),
    Resultado = Table.SelectColumns(Datos, {"IdServicio", "Servicio", "Categoria", "PrecioUnitario", "TotalCantidadVendida", "IngresoTotalGenerado", "TotalPedidosDistintos"})
in
    Resultado