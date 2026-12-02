let
    Validar = if pFechaInicio > pFechaFin or pTopN < 1 or pTopN <> Number.RoundDown(pTopN) or pUmbral < 0 or pUmbral <> Number.RoundDown(pUmbral) then error "Revise fechas, Top N y umbral: valores enteros válidos." else true,
    Fuente = if Validar then Sql.Database(pServidor, pBaseDatos) else error "Parámetros inválidos",
    Datos = Value.NativeQuery(Fuente, "EXEC dbo.SP_Reporte_TopClientes @TopN=@pTop, @FechaInicio=@pInicio, @FechaFin=@pFin", [pInicio = DateTime.From(pFechaInicio), pFin = DateTime.From(Date.AddDays(pFechaFin, 1)) - #duration(0,0,0,0.003), pTop = Int64.From(pTopN)]),
    Resultado = Table.SelectColumns(Datos, {"IdCliente", "NombreCompleto", "TotalPedidosRealizados", "MontoTotalGastado", "FechaUltimoPedido"})
in
    Resultado