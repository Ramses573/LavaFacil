-- ============================================================================
-- LavaFacil - Proyecto 3
-- Reportes analíticos del "Análisis de crecimiento".
-- Estos tres SP se suman a los cuatro de 08_Reportes_Proyecto3.sql y usan
-- funciones analíticas (LAG, RANK, SUM() OVER) para responder preguntas de
-- negocio que un SELECT * no contesta: ¿crecemos mes a mes?, ¿qué servicio
-- sostiene el ingreso?, ¿cuántos clientes vuelven?
-- Ejecutar sobre LavaFacil después de 08_Reportes_Proyecto3.sql.
-- ============================================================================
SET NOCOUNT ON;
GO

-- ============================================================================
-- REPORTE 5A: Crecimiento mes a mes (tendencia y variación porcentual)
-- Pregunta: ¿estamos vendiendo más que el mes anterior, y a qué ritmo?
-- Técnica: CTE + LAG() para el mes previo + SUM() OVER para el acumulado.
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.SP_Reporte_CrecimientoMensual
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @FechaInicio = CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaInicio, '2025-01-01')));
    SET @FechaFin    = DATEADD(DAY, 1, CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaFin, GETDATE()))));

    ;WITH Base AS (
        SELECT
            DATEFROMPARTS(YEAR(p.FechaPedido), MONTH(p.FechaPedido), 1) AS Mes,
            COUNT(*)                    AS Pedidos,
            SUM(p.Total)                AS Ingresos,
            COUNT(DISTINCT p.IdCliente) AS Clientes
        FROM dbo.Pedidos p
        WHERE p.FechaPedido >= @FechaInicio
          AND p.FechaPedido <  @FechaFin
        GROUP BY DATEFROMPARTS(YEAR(p.FechaPedido), MONTH(p.FechaPedido), 1)
    ), ConAnterior AS (
        SELECT
            Mes, Pedidos, Ingresos, Clientes,
            LAG(Ingresos) OVER (ORDER BY Mes)  AS IngresosMesAnterior,
            Ingresos / NULLIF(Pedidos, 0)      AS TicketPromedio
        FROM Base
    )
    SELECT
        Mes,
        CONCAT(RIGHT('0' + CAST(MONTH(Mes) AS VARCHAR(2)), 2), '/', YEAR(Mes)) AS Periodo,
        Pedidos,
        Clientes,
        Ingresos,
        CAST(TicketPromedio AS DECIMAL(10,2)) AS TicketPromedio,
        IngresosMesAnterior,
        CAST(CASE
                 WHEN IngresosMesAnterior IS NULL THEN NULL
                 ELSE (Ingresos - IngresosMesAnterior) * 100.0 / NULLIF(IngresosMesAnterior, 0)
             END AS DECIMAL(10,2)) AS VariacionPorcentual,
        SUM(Ingresos) OVER (ORDER BY Mes ROWS UNBOUNDED PRECEDING) AS IngresoAcumulado
    FROM ConAnterior
    ORDER BY Mes;
END;
GO

-- ============================================================================
-- REPORTE 5B: Participación y Pareto por servicio
-- Pregunta: ¿qué servicio sostiene el negocio y cuánto pesa cada uno?
-- Técnica: RANK() para el puesto + suma ventana para el % y el acumulado
-- (el acumulado permite ver si 2 o 3 servicios explican ~80% del ingreso).
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.SP_Reporte_ParticipacionServicios
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @FechaInicio = CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaInicio, '2025-01-01')));
    SET @FechaFin    = DATEADD(DAY, 1, CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaFin, GETDATE()))));

    ;WITH Base AS (
        SELECT
            s.IdServicio,
            s.NombreServicio              AS Servicio,
            SUM(dp.Cantidad)              AS CantidadVendida,
            SUM(dp.Subtotal)              AS Ingreso,
            COUNT(DISTINCT p.IdPedido)    AS Pedidos
        FROM dbo.Servicios s
        INNER JOIN dbo.DetallePedido dp ON dp.IdServicio = s.IdServicio
        INNER JOIN dbo.Pedidos p        ON p.IdPedido = dp.IdPedido
            AND p.FechaPedido >= @FechaInicio
            AND p.FechaPedido <  @FechaFin
        GROUP BY s.IdServicio, s.NombreServicio
    )
    SELECT
        IdServicio,
        Servicio,
        CantidadVendida,
        Ingreso,
        Pedidos,
        RANK() OVER (ORDER BY Ingreso DESC) AS Posicion,
        CAST(Ingreso * 100.0 / NULLIF(SUM(Ingreso) OVER (), 0) AS DECIMAL(6,2)) AS ParticipacionPorcentual,
        CAST(SUM(Ingreso) OVER (ORDER BY Ingreso DESC ROWS UNBOUNDED PRECEDING) * 100.0
             / NULLIF(SUM(Ingreso) OVER (), 0) AS DECIMAL(6,2)) AS ParticipacionAcumulada
    FROM Base
    ORDER BY Posicion;
END;
GO

-- ============================================================================
-- REPORTE 5C: Reincidencia y valor de vida del cliente
-- Pregunta: ¿cuántos clientes vuelven y cuánto vale cada tipo de cliente?
-- Técnica: segmentación con CASE + promedios con NULLIF para no dividir
-- entre cero + ventana SUM(COUNT(*)) OVER () para el % de cartera.
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.SP_Reporte_ReincidenciaClientes
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @FechaInicio = CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaInicio, '2025-01-01')));
    SET @FechaFin    = DATEADD(DAY, 1, CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaFin, GETDATE()))));

    ;WITH PorCliente AS (
        SELECT
            p.IdCliente,
            COUNT(*)          AS Pedidos,
            SUM(p.Total)      AS Gasto,
            MIN(p.FechaPedido) AS Primero,
            MAX(p.FechaPedido) AS Ultimo
        FROM dbo.Pedidos p
        WHERE p.FechaPedido >= @FechaInicio
          AND p.FechaPedido <  @FechaFin
        GROUP BY p.IdCliente
    ), Marcado AS (
        SELECT
            Pedidos,
            Gasto,
            DATEDIFF(DAY, Primero, Ultimo) AS DiasCobertura,
            CASE
                WHEN Pedidos = 1 THEN 'Una sola compra'
                WHEN Pedidos <= 3 THEN 'Ocasional'
                WHEN Pedidos <= 8 THEN 'Recurrente'
                ELSE 'VIP'
            END AS Segmento
        FROM PorCliente
    )
    SELECT
        Segmento,
        COUNT(*) AS Clientes,
        CAST(COUNT(*) * 100.0 / NULLIF(SUM(COUNT(*)) OVER (), 0) AS DECIMAL(6,2)) AS PorcentajeClientes,
        SUM(Pedidos) AS Pedidos,
        SUM(Gasto) AS GastoTotal,
        CAST(SUM(Gasto) / NULLIF(SUM(Pedidos), 0) AS DECIMAL(10,2)) AS TicketPromedio,
        CAST(SUM(Gasto) / NULLIF(COUNT(*), 0) AS DECIMAL(10,2)) AS GastoPromedioPorCliente,
        CAST(SUM(DiasCobertura) / NULLIF(SUM(Pedidos - CASE WHEN Pedidos > 1 THEN 1 ELSE 0 END), 0) AS DECIMAL(10,2)) AS DiasPromedioEntrePedidos
    FROM Marcado
    GROUP BY Segmento
    ORDER BY Clientes DESC;
END;
GO

PRINT 'Reportes avanzados (5A, 5B, 5C) creados correctamente en la base [LavaFacil].';
GO

-- ============================================================================
-- EJEMPLOS DE PRUEBA (para demostrar en SSMS ante la profesora)
-- ============================================================================
/*
EXEC dbo.SP_Reporte_CrecimientoMensual  @FechaInicio='2026-01-01', @FechaFin='2026-12-31';
EXEC dbo.SP_Reporte_ParticipacionServicios @FechaInicio='2026-01-01', @FechaFin='2026-12-31';
EXEC dbo.SP_Reporte_ReincidenciaClientes   @FechaInicio='2026-01-01', @FechaFin='2026-12-31';
*/
