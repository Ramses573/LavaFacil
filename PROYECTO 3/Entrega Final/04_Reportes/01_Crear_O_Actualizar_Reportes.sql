-- ============================================================================
-- LavaFacil - Proyecto 3: Reportes para Toma de Decisiones del Dueño
-- Crea o ACTUALIZA los 4 procedimientos almacenados de reportes.
-- Es idempotente: se puede ejecutar sobre una base vacia o sobre la base que
-- ya tiene los SP creados (CREATE OR ALTER reemplaza el cuerpo existente).
-- Requiere SQL Server 2016 SP1 o superior (o Azure SQL).
-- ============================================================================

USE [LavaFacil]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================================
-- REPORTE 1: Ventas e Ingresos por Tipo de Servicio
-- Objetivo: Evaluar qué servicios generan más ingresos y volumen de pedidos.
-- Columnas reales: Servicios(NombreServicio, TipoCobro, PrecioBase)
-- Importante: las sumas del detalle solo cuentan pedidos dentro del rango de
-- fechas. El LEFT JOIN conserva los servicios sin ventas (con 0), pero los
-- detalles de pedidos fuera del rango no deben sumar.
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.SP_Reporte_VentasPorServicio
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- @FechaFin es inclusiva por día: se normaliza a un límite exclusivo del día siguiente.
    SET @FechaInicio = CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaInicio, '2025-01-01')));
    SET @FechaFin    = DATEADD(DAY, 1, CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaFin, GETDATE()))));

    SELECT 
        s.IdServicio,
        s.NombreServicio AS Servicio,
        s.TipoCobro AS Categoria,
        s.PrecioBase AS PrecioUnitario,
        ISNULL(SUM(CASE WHEN p.IdPedido IS NOT NULL THEN dp.Cantidad ELSE 0 END), 0) AS TotalCantidadVendida,
        ISNULL(SUM(CASE WHEN p.IdPedido IS NOT NULL THEN dp.Subtotal ELSE 0 END), 0) AS IngresoTotalGenerado,
        COUNT(DISTINCT p.IdPedido) AS TotalPedidosDistintos
    FROM dbo.Servicios s
    LEFT JOIN dbo.DetallePedido dp ON s.IdServicio = dp.IdServicio
    LEFT JOIN dbo.Pedidos p ON dp.IdPedido = p.IdPedido 
        AND p.FechaPedido >= @FechaInicio AND p.FechaPedido < @FechaFin
    GROUP BY 
        s.IdServicio, 
        s.NombreServicio, 
        s.TipoCobro, 
        s.PrecioBase
    ORDER BY 
        IngresoTotalGenerado DESC, TotalCantidadVendida DESC;
END
GO

-- ============================================================================
-- REPORTE 2: Clientes Frecuentes y Top Compradores (Fidelización)
-- Objetivo: Identificar a los mejores clientes para campañas de lealtad.
-- Columnas reales: Clientes(Nombre, Apellidos, Cedula, Telefono, Email, Activo)
--                 Pedidos(IdCliente, FechaPedido, Total)
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.SP_Reporte_TopClientes
    @TopN INT = 10,
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @TopN = ISNULL(@TopN, 10);
    -- @FechaFin es inclusiva por día: se normaliza a un límite exclusivo del día siguiente.
    SET @FechaInicio = CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaInicio, '2025-01-01')));
    SET @FechaFin    = DATEADD(DAY, 1, CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaFin, GETDATE()))));

    SELECT TOP (@TopN)
        c.IdCliente,
        c.Cedula,
        CONCAT(c.Nombre, ' ', c.Apellidos) AS NombreCompleto,
        c.Telefono,
        c.Email,
        c.Activo,
        COUNT(p.IdPedido) AS TotalPedidosRealizados,
        ISNULL(SUM(p.Total), 0.00) AS MontoTotalGastado,
        MAX(p.FechaPedido) AS FechaUltimoPedido
    FROM dbo.Clientes c
    INNER JOIN dbo.Pedidos p ON c.IdCliente = p.IdCliente
    WHERE p.FechaPedido >= @FechaInicio AND p.FechaPedido < @FechaFin
    GROUP BY 
        c.IdCliente, 
        c.Cedula, 
        c.Nombre, 
        c.Apellidos, 
        c.Telefono, 
        c.Email, 
        c.Activo
    ORDER BY 
        MontoTotalGastado DESC, TotalPedidosRealizados DESC;
END
GO

-- ============================================================================
-- REPORTE 3: Rendimiento de Pedidos y Estados (Operativo)
-- Objetivo: Medir volumen de pedidos por estado, métodos de pago y tiempos.
-- Columnas reales: Pedidos(Estado, FechaPedido, Total)
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.SP_Reporte_RendimientoPedidos
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- @FechaFin es inclusiva por día: se normaliza a un límite exclusivo del día siguiente.
    SET @FechaInicio = CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaInicio, '2025-01-01')));
    SET @FechaFin    = DATEADD(DAY, 1, CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaFin, GETDATE()))));

    SELECT 
        p.Estado,
        COUNT(p.IdPedido) AS CantidadPedidos,
        ISNULL(SUM(p.Total), 0.00) AS ValorTotalPedidos,
        ISNULL(AVG(p.Total), 0.00) AS PromedioValorPedido,
        MIN(p.FechaPedido) AS PrimerPedidoEnRango,
        MAX(p.FechaPedido) AS UltimoPedidoEnRango
    FROM dbo.Pedidos p
    WHERE p.FechaPedido >= @FechaInicio AND p.FechaPedido < @FechaFin
    GROUP BY p.Estado
    ORDER BY CantidadPedidos DESC;
END
GO

-- ============================================================================
-- REPORTE 4: Control de Inventario y Stock de Insumos
-- Objetivo: Monitorear suministros disponibles y detectar alertas de stock bajo.
-- Columnas reales: Inventario(NombreProducto, Cantidad, UnidadMedida, FechaActualizacion, CantidadMinima)
-- NOTA: No hay CostoUnitario en la tabla actual; se omite valor total de inventario.
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.SP_Reporte_InventarioStock
    @UmbralAlerta INT = 10
AS
BEGIN
    SET NOCOUNT ON;

    -- El umbral es un margen porcentual sobre el minimo de cada insumo.
    SET @UmbralAlerta = ISNULL(@UmbralAlerta, 10);
    IF @UmbralAlerta < 0 SET @UmbralAlerta = 0;

    SELECT 
        i.IdInventario,
        i.NombreProducto AS Insumo,
        i.Cantidad AS StockActual,
        i.UnidadMedida,
        i.CantidadMinima AS StockMinimo,
        i.FechaActualizacion,
        CASE 
            WHEN i.CantidadMinima > 0 AND i.Cantidad <= i.CantidadMinima * (1 + @UmbralAlerta / 100.0)
                THEN 'ALERTA: STOCK BAJO'
            WHEN i.CantidadMinima = 0 AND i.Cantidad <= 0
                THEN 'ALERTA: STOCK BAJO'
            ELSE CHAR(211) + 'PTIMO'
        END AS EstadoStock
    FROM dbo.Inventario i
    ORDER BY i.Cantidad ASC;
END
GO

-- ============================================================================
-- VERIFICACION FINAL
-- Si algo fallo arriba, SSMS sigue ejecutando por defecto: este bloque comprueba
-- que los 4 procedimientos existan y aborta con error si falta alguno.
-- ============================================================================
IF (
    SELECT COUNT(*) 
    FROM sys.procedures 
    WHERE schema_id = SCHEMA_ID('dbo') 
      AND name IN ('SP_Reporte_VentasPorServicio', 'SP_Reporte_TopClientes',
                   'SP_Reporte_RendimientoPedidos', 'SP_Reporte_InventarioStock')
) = 4
    PRINT 'Los 4 procedimientos de reportes quedaron creados/actualizados correctamente.';
ELSE
    THROW 50010, 'Faltan procedimientos de reportes: revise los errores anteriores.', 1;
GO

-- ============================================================================
-- EJEMPLOS DE PRUEBA (Para demostrar en SSMS ante la profesora)
-- ============================================================================
/*
-- 1. Ventas por Servicio (histórico completo)
EXEC dbo.SP_Reporte_VentasPorServicio;

-- 2. Top 5 Clientes que más han gastado
EXEC dbo.SP_Reporte_TopClientes @TopN = 5;

-- 3. Rendimiento de Pedidos por Estado
EXEC dbo.SP_Reporte_RendimientoPedidos;

-- 4. Control de Inventario (alerta si stock <= 15)
EXEC dbo.SP_Reporte_InventarioStock @UmbralAlerta = 15;
*/
