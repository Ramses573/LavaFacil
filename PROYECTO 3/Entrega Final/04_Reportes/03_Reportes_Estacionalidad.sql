-- ============================================================================
-- LavaFacil - Proyecto 3
-- Reportes analíticos de "Estacionalidad y proyección" (Reporte 6).
-- Se suman a los Reportes 1-4 (08_Reportes_Proyecto3.sql) y 5A-5C
-- (12_Reportes_Avanzados.sql). Técnicas nuevas: CTE recursiva como calendario,
-- marcos de ventana (ROWS BETWEEN), PERCENT_RANK, LAG(12) interanual,
-- regresión lineal por mínimos cuadrados en SQL puro y agregación condicional
-- (pivote CASE) con NTILE.
-- Ejecutar sobre LavaFacil después de 12_Reportes_Avanzados.sql.
-- ============================================================================
SET NOCOUNT ON;
GO

-- ============================================================================
-- REPORTE 6A: Estacionalidad mensual (promedio móvil, percentil e interanual)
-- Pregunta: ¿qué meses son pico de trabajo y este mes es mejor que el mismo
-- mes del año pasado?
-- Técnica: calendario continuo con CTE recursiva (para que no falten meses),
-- AVG() OVER con marco de 3 filas (promedio móvil), LAG(Ingresos, 12) para el
-- mismo mes del año anterior y PERCENT_RANK() + CASE para clasificar la
-- intensidad del mes dentro del rango.
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.SP_Reporte_EstacionalidadMensual
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @FechaInicio = CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaInicio, '2025-01-01')));
    SET @FechaFin    = DATEADD(DAY, 1, CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaFin, GETDATE()))));

    ;WITH Limites AS (
        SELECT
            -- Primer mes con pedidos dentro del rango (o el inicio del rango).
            ISNULL((SELECT DATEFROMPARTS(YEAR(MIN(p.FechaPedido)), MONTH(MIN(p.FechaPedido)), 1)
                    FROM dbo.Pedidos p
                    WHERE p.FechaPedido >= @FechaInicio AND p.FechaPedido < @FechaFin),
                   DATEFROMPARTS(YEAR(@FechaInicio), MONTH(@FechaInicio), 1)) AS MesInicio,
            DATEFROMPARTS(YEAR(DATEADD(DAY, -1, @FechaFin)), MONTH(DATEADD(DAY, -1, @FechaFin)), 1) AS MesFin
    ), Calendario AS (
        -- CTE recursiva: genera un mes por fila, sin huecos, para que las
        -- ventanas (promedio móvil, LAG 12) tengan una base continua.
        SELECT l.MesInicio AS Mes, l.MesFin
        FROM Limites l
        UNION ALL
        SELECT DATEADD(MONTH, 1, c.Mes), c.MesFin
        FROM Calendario c
        WHERE c.Mes < c.MesFin
    ), Mensual AS (
        SELECT
            c.Mes,
            COUNT(p.IdPedido)       AS Pedidos,
            SUM(ISNULL(p.Total, 0)) AS Ingresos
        FROM Calendario c
        LEFT JOIN dbo.Pedidos p
            ON p.FechaPedido >= c.Mes
           AND p.FechaPedido <  DATEADD(MONTH, 1, c.Mes)
        GROUP BY c.Mes
    ), ConVentanas AS (
        SELECT
            Mes, Pedidos, Ingresos,
            AVG(CAST(Ingresos AS DECIMAL(18,4))) OVER (ORDER BY Mes ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS PromedioMovil3,
            LAG(Ingresos, 12) OVER (ORDER BY Mes) AS IngresosAnioAnterior,
            PERCENT_RANK() OVER (ORDER BY Ingresos) AS Percentil
        FROM Mensual
    )
    SELECT
        Mes,
        CONCAT(RIGHT('0' + CAST(MONTH(Mes) AS VARCHAR(2)), 2), '/', YEAR(Mes)) AS Periodo,
        Pedidos,
        Ingresos,
        CAST(PromedioMovil3 AS DECIMAL(10,2)) AS PromedioMovil3Meses,
        IngresosAnioAnterior,
        CAST(CASE
                 WHEN IngresosAnioAnterior IS NULL OR IngresosAnioAnterior = 0 THEN NULL
                 ELSE (Ingresos - IngresosAnioAnterior) * 100.0 / IngresosAnioAnterior
             END AS DECIMAL(10,2)) AS VariacionInteranualPorcentual,
        CAST(Percentil * 100 AS DECIMAL(6,2)) AS Percentil,
        CASE
            WHEN Pedidos = 0 THEN 'SIN ACTIVIDAD'
            WHEN Percentil >= 0.75 THEN 'PICO'
            WHEN Percentil >= 0.50 THEN 'ALTO'
            WHEN Percentil >= 0.25 THEN 'MEDIO'
            ELSE 'BAJO'
        END AS Intensidad
    FROM ConVentanas
    ORDER BY Mes
    OPTION (MAXRECURSION 120);
END;
GO

-- ============================================================================
-- REPORTE 6B: Proyección de ingresos por tendencia (regresión lineal)
-- Pregunta: si el ritmo de los últimos meses se mantiene, ¿cuánto deberíamos
-- facturar el próximo trimestre?
-- Técnica: mínimos cuadrados en SQL puro sobre la serie mensual
-- (pendiente = (n·Sxy − Sx·Sy) / (n·Sxx − Sx²)) usando SUM() OVER () para los
-- sumatorios, R² como bondad de ajuste, y UNION ALL para anexar los meses
-- proyectados a los reales con el mismo contrato de columnas.
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.SP_Reporte_ProyeccionTendencia
    @MesesProyeccion INT = 3,
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @MesesProyeccion = CASE
        WHEN @MesesProyeccion IS NULL OR @MesesProyeccion < 1 THEN 3
        WHEN @MesesProyeccion > 12 THEN 12
        ELSE @MesesProyeccion END;

    SET @FechaInicio = CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaInicio, '2025-01-01')));
    SET @FechaFin    = DATEADD(DAY, 1, CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaFin, GETDATE()))));

    ;WITH Mensual AS (
        SELECT
            DATEFROMPARTS(YEAR(p.FechaPedido), MONTH(p.FechaPedido), 1) AS Mes,
            SUM(p.Total) AS Ingresos
        FROM dbo.Pedidos p
        WHERE p.FechaPedido >= @FechaInicio
          AND p.FechaPedido <  @FechaFin
        GROUP BY DATEFROMPARTS(YEAR(p.FechaPedido), MONTH(p.FechaPedido), 1)
    ), Indexada AS (
        SELECT
            Mes, Ingresos,
            CAST(DATEDIFF(MONTH, (SELECT MIN(Mes) FROM Mensual), Mes) AS FLOAT) AS X
        FROM Mensual
    ), Constantes AS (
        SELECT
            Mes, Ingresos, X,
            COUNT(*)        OVER () AS N,
            SUM(X)          OVER () AS Sx,
            SUM(Ingresos)   OVER () AS Sy,
            SUM(X * X)      OVER () AS Sxx,
            SUM(X * CAST(Ingresos AS FLOAT)) OVER () AS Sxy,
            AVG(CAST(Ingresos AS FLOAT)) OVER () AS Ybar
        FROM Indexada
    ), Regresion AS (
        SELECT
            Mes, Ingresos, X, N, Sx, Sy, Sxx, Sxy, Ybar,
            CASE WHEN (N * Sxx - Sx * Sx) = 0 THEN 0
                 ELSE (N * Sxy - Sx * Sy) / NULLIF(N * Sxx - Sx * Sx, 0) END AS Pendiente,
            (Sy - (CASE WHEN (N * Sxx - Sx * Sx) = 0 THEN 0
                        ELSE (N * Sxy - Sx * Sy) / NULLIF(N * Sxx - Sx * Sx, 0) END) * Sx) / NULLIF(N, 0) AS Intercepto
        FROM Constantes
    ), Ajuste AS (
        SELECT
            Mes, Ingresos, X, Pendiente, Intercepto,
            Intercepto + Pendiente * X AS Ajuste,
            POWER(CAST(Ingresos AS FLOAT) - Ybar, 2) AS SSTermino,
            POWER(CAST(Ingresos AS FLOAT) - (Intercepto + Pendiente * X), 2) AS SSErmino,
            MIN(Mes) OVER () AS PrimerMes,
            MAX(Mes) OVER () AS UltimoMes
        FROM Regresion
    ), Estadisticas AS (
        SELECT
            Mes, Ingresos, X, Pendiente, Intercepto, Ajuste,
            SUM(SSTermino) OVER () AS SSTotal,
            SUM(SSErmino)  OVER () AS SSResidual,
            PrimerMes, UltimoMes
        FROM Ajuste
    ), Proyectados AS (
        -- Genera los meses siguientes con la recta ajustada (piso en 0).
        SELECT TOP (@MesesProyeccion)
            DATEADD(MONTH, rn, e.UltimoMes) AS Mes,
            DATEDIFF(MONTH, e.PrimerMes, DATEADD(MONTH, rn, e.UltimoMes)) AS X,
            e.Pendiente, e.Intercepto, e.SSTotal, e.SSResidual
        FROM (SELECT TOP 12 ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn FROM sys.all_columns) AS g
        CROSS APPLY (SELECT TOP 1 Pendiente, Intercepto, SSTotal, SSResidual, PrimerMes, UltimoMes
                     FROM Estadisticas ORDER BY Mes) AS e
        WHERE e.UltimoMes IS NOT NULL
        ORDER BY rn
    )
    SELECT
        Mes,
        CONCAT(RIGHT('0' + CAST(MONTH(Mes) AS VARCHAR(2)), 2), '/', YEAR(Mes)) AS Periodo,
        'REAL' AS Tipo,
        CAST(Ingresos AS DECIMAL(10,2)) AS Ingresos,
        CAST(Ajuste AS DECIMAL(10,2)) AS IngresosAjustados,
        CAST(Pendiente AS DECIMAL(12,2)) AS PendienteMensual,
        CAST(Intercepto AS DECIMAL(12,2)) AS Intercepto,
        CAST(CASE WHEN SSTotal = 0 THEN NULL
                  ELSE 1 - SSResidual / NULLIF(SSTotal, 0) END AS DECIMAL(6,4)) AS Rcuadrado
    FROM Estadisticas
    UNION ALL
    SELECT
        Mes,
        CONCAT(RIGHT('0' + CAST(MONTH(Mes) AS VARCHAR(2)), 2), '/', YEAR(Mes)) AS Periodo,
        'PROYECTADO' AS Tipo,
        NULL AS Ingresos,
        CAST(IIF(Intercepto + Pendiente * X < 0, 0, Intercepto + Pendiente * X) AS DECIMAL(10,2)) AS IngresosAjustados,
        CAST(Pendiente AS DECIMAL(12,2)) AS PendienteMensual,
        CAST(Intercepto AS DECIMAL(12,2)) AS Intercepto,
        CAST(CASE WHEN SSTotal = 0 THEN NULL
                  ELSE 1 - SSResidual / NULLIF(SSTotal, 0) END AS DECIMAL(6,4)) AS Rcuadrado
    FROM Proyectados
    ORDER BY Mes;
END;
GO

-- ============================================================================
-- REPORTE 6C: Distribución semanal por franja horaria (pivote condicional)
-- Pregunta: ¿qué días y franjas concentran el trabajo, para organizar
-- recolecciones y personal?
-- Técnica: agregación condicional (SUM(CASE ...)) para pivotear franjas
-- horarias a columnas sin PIVOT dinámico, normalización del día de la semana
-- con @@DATEFIRST, DENSE_RANK por volumen y NTILE(4) para clasificar la carga.
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.SP_Reporte_DistribucionSemanaHorario
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @FechaInicio = CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaInicio, '2025-01-01')));
    SET @FechaFin    = DATEADD(DAY, 1, CONVERT(DATETIME, CONVERT(DATE, ISNULL(@FechaFin, GETDATE()))));

    ;WITH Base AS (
        SELECT
            -- 0 = lunes ... 6 = domingo, sin depender del idioma ni DATEFIRST.
            (DATEPART(WEEKDAY, p.FechaPedido) + @@DATEFIRST - 2) % 7 AS DiaIdx,
            DATEPART(HOUR, p.FechaPedido) AS Hora,
            p.IdPedido,
            p.Total
        FROM dbo.Pedidos p
        WHERE p.FechaPedido >= @FechaInicio
          AND p.FechaPedido <  @FechaFin
    ), PorDia AS (
        SELECT
            DiaIdx,
            CASE DiaIdx WHEN 0 THEN 'Lunes' WHEN 1 THEN 'Martes' WHEN 2 THEN 'Miércoles'
                        WHEN 3 THEN 'Jueves' WHEN 4 THEN 'Viernes' WHEN 5 THEN 'Sábado'
                        ELSE 'Domingo' END AS DiaSemana,
            COUNT(IdPedido) AS Pedidos,
            SUM(CASE WHEN Hora >= 0  AND Hora < 6  THEN 1 ELSE 0 END) AS Madrugada,
            SUM(CASE WHEN Hora >= 6  AND Hora < 12 THEN 1 ELSE 0 END) AS Manana,
            SUM(CASE WHEN Hora >= 12 AND Hora < 18 THEN 1 ELSE 0 END) AS Tarde,
            SUM(CASE WHEN Hora >= 18                THEN 1 ELSE 0 END) AS Noche,
            SUM(Total) AS Ingresos
        FROM Base
        GROUP BY DiaIdx
    )
    SELECT
        DiaSemana,
        Pedidos,
        Madrugada,
        Manana,
        Tarde,
        Noche,
        Ingresos,
        CAST(Ingresos / NULLIF(Pedidos, 0) AS DECIMAL(10,2)) AS TicketPromedio,
        DENSE_RANK() OVER (ORDER BY Pedidos DESC) AS PuestoVolumen,
        NTILE(4) OVER (ORDER BY Pedidos DESC) AS Cuartil,
        CASE NTILE(4) OVER (ORDER BY Pedidos DESC)
            WHEN 1 THEN 'CARGA ALTA'
            WHEN 2 THEN 'CARGA MEDIA-ALTA'
            WHEN 3 THEN 'CARGA MEDIA-BAJA'
            ELSE 'CARGA BAJA'
        END AS Clasificacion
    FROM PorDia
    ORDER BY DiaIdx;
END;
GO

PRINT 'Reporte 6 (6A estacionalidad, 6B proyección, 6C distribución semanal) creado correctamente en la base [LavaFacil].';
GO

-- ============================================================================
-- EJEMPLOS DE PRUEBA (para demostrar en SSMS ante la profesora)
-- ============================================================================
/*
EXEC dbo.SP_Reporte_EstacionalidadMensual @FechaInicio='2025-01-01', @FechaFin='2026-12-31';
EXEC dbo.SP_Reporte_ProyeccionTendencia   @MesesProyeccion=3;
EXEC dbo.SP_Reporte_DistribucionSemanaHorario @FechaInicio='2026-01-01', @FechaFin='2026-12-31';
*/
