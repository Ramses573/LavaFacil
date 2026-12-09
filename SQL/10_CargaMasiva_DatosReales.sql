/* =========================================================
   LavaFacil - Carga masiva de datos realistas (demostracion)
   ---------------------------------------------------------
   Agrega datos coherentes y realistas (nombres, cedulas,
   telefonos, correos, direcciones y montos de Costa Rica)
   sin tocar los datos oficiales ya existentes.

   - 2.500 clientes nuevos
   - 10.000 pedidos con 1 a 4 lineas de detalle
   - pagos y recolecciones acordes a cada pedido
   - 18 insumos de inventario y 6 promociones

   Es reejecutable una sola vez: si ya existe una carga,
   aborta y pide ejecutar 11_Reversa_CargaMasiva.sql.
   Los rangos de ID quedan en una propiedad extendida de la
   base (no crea tablas nuevas) para poder revertir.

   Uso:  sqlcmd -S <servidor> -E -C -I -d LavaFacil -i 10_CargaMasiva_DatosReales.sql
   ========================================================= */
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF EXISTS (SELECT 1 FROM sys.extended_properties
           WHERE class = 0 AND name = N'CargaMasivaManifiesto')
BEGIN
    THROW 51001, 'Ya existe una carga masiva. Ejecuta 11_Reversa_CargaMasiva.sql antes de volver a cargar.', 1;
END;

DECLARE @Hoy datetime2(0) = '2026-11-30T20:00:00';
DECLARE @cmin int, @cmax int, @pmin int, @pmax int, @dmin int, @dmax int;
DECLARE @gmin int, @gmax int, @rmin int, @rmax int, @imin int, @imax int, @tmin int, @tmax int;
DECLARE @cmaxPrev int = ISNULL((SELECT MAX(IdCliente) FROM dbo.Clientes), 0);
DECLARE @pmaxPrev int = ISNULL((SELECT MAX(IdPedido) FROM dbo.Pedidos), 0);
DECLARE @dmaxPrev int = ISNULL((SELECT MAX(IdDetalle) FROM dbo.DetallePedido), 0);
DECLARE @gmaxPrev int = ISNULL((SELECT MAX(IdPago) FROM dbo.Pagos), 0);
DECLARE @rmaxPrev int = ISNULL((SELECT MAX(IdRecoleccion) FROM dbo.Recolecciones), 0);
DECLARE @imaxPrev int = ISNULL((SELECT MAX(IdInventario) FROM dbo.Inventario), 0);
DECLARE @tmaxPrev int = ISNULL((SELECT MAX(IdPromocion) FROM dbo.Promociones), 0);

BEGIN TRAN;
BEGIN TRY

    ---------------------------------------------------------
    -- 0. Tablas de trabajo
    ---------------------------------------------------------
    IF OBJECT_ID('tempdb..#Numeros')        IS NOT NULL DROP TABLE #Numeros;
    IF OBJECT_ID('tempdb..#Nombres')        IS NOT NULL DROP TABLE #Nombres;
    IF OBJECT_ID('tempdb..#Apellidos')      IS NOT NULL DROP TABLE #Apellidos;
    IF OBJECT_ID('tempdb..#Lugares')        IS NOT NULL DROP TABLE #Lugares;
    IF OBJECT_ID('tempdb..#Referencias')    IS NOT NULL DROP TABLE #Referencias;
    IF OBJECT_ID('tempdb..#Notas')          IS NOT NULL DROP TABLE #Notas;
    IF OBJECT_ID('tempdb..#Servicios')      IS NOT NULL DROP TABLE #Servicios;
    IF OBJECT_ID('tempdb..#ClientesNuevos') IS NOT NULL DROP TABLE #ClientesNuevos;
    IF OBJECT_ID('tempdb..#Pedidos')        IS NOT NULL DROP TABLE #Pedidos;
    IF OBJECT_ID('tempdb..#PedidosCreados') IS NOT NULL DROP TABLE #PedidosCreados;
    IF OBJECT_ID('tempdb..#Lineas')         IS NOT NULL DROP TABLE #Lineas;

    CREATE TABLE #Nombres (Id int IDENTITY(1,1) PRIMARY KEY, Nombre varchar(50) NOT NULL);
    INSERT INTO #Nombres (Nombre) VALUES
        (N'María'),(N'José'),(N'Ana'),(N'Carlos'),(N'Laura'),(N'Luis'),(N'Andrea'),(N'Daniel'),
        (N'Sofía'),(N'Jorge'),(N'Gabriela'),(N'Andrés'),(N'Valeria'),(N'Diego'),(N'Camila'),(N'Pablo'),
        (N'Daniela'),(N'Miguel'),(N'Fernanda'),(N'Alejandro'),(N'Paula'),(N'Eduardo'),(N'Mónica'),(N'Óscar'),
        (N'Natalia'),(N'Ricardo'),(N'Priscila'),(N'Esteban'),(N'Silvia'),(N'Mauricio'),(N'Verónica'),(N'Héctor'),
        (N'Tatiana'),(N'Gerardo'),(N'Marcela'),(N'Iván'),(N'Karla'),(N'Rodrigo'),(N'Carolina'),(N'Fabricio'),
        (N'Ximena'),(N'Rebeca'),(N'Alonso'),(N'Patricia'),(N'Sebastián'),(N'Lorena'),(N'Emilio'),(N'Rocío');

    CREATE TABLE #Apellidos (Id int IDENTITY(1,1) PRIMARY KEY, Apellido varchar(100) NOT NULL);
    INSERT INTO #Apellidos (Apellido) VALUES
        (N'Jiménez'),(N'Rodríguez'),(N'Mora'),(N'Vargas'),(N'Solano'),(N'Alfaro'),(N'Castro'),(N'Rojas'),
        (N'Chaves'),(N'Hernández'),(N'Ramírez'),(N'Quesada'),(N'Araya'),(N'Brenes'),(N'Sánchez'),(N'Vega'),
        (N'Murillo'),(N'Salazar'),(N'Porras'),(N'Madrigal'),(N'Ureña'),(N'Cordero'),(N'Zamora'),(N'Badilla'),
        (N'Fallas'),(N'Arce'),(N'Campos'),(N'Montero'),(N'Granados'),(N'Esquivel'),(N'Segura'),(N'Calvo'),
        (N'Villalobos'),(N'Zúñiga'),(N'Barrantes'),(N'Núñez'),(N'Obando'),(N'Aguirre'),(N'Monge'),(N'Quirós');

    CREATE TABLE #Lugares (Id int IDENTITY(1,1) PRIMARY KEY, Lugar varchar(120) NOT NULL);
    INSERT INTO #Lugares (Lugar) VALUES
        (N'Turrialba centro, Turrialba, Cartago'),
        (N'Santa Cruz, Turrialba, Cartago'),
        (N'La Suiza, Turrialba, Cartago'),
        (N'Santa Teresita, Turrialba, Cartago'),
        (N'Pavones, Turrialba, Cartago'),
        (N'Tuis, Turrialba, Cartago'),
        (N'Tayutic, Turrialba, Cartago'),
        (N'Tres Equis, Turrialba, Cartago'),
        (N'La Isabel, Turrialba, Cartago'),
        (N'Juan Viñas, Jiménez, Cartago'),
        (N'Aquiares, Turrialba, Cartago'),
        (N'Atirro, Turrialba, Cartago'),
        (N'Cartago centro, Cartago, Cartago'),
        (N'Paraíso centro, Paraíso, Cartago'),
        (N'El Guarco, Tejar, Cartago'),
        (N'Oreamuno, San Rafael, Cartago'),
        (N'Moravia centro, Moravia, San José'),
        (N'Tibás, San Juan, San José'),
        (N'Alajuela centro, Alajuela, Alajuela'),
        (N'Heredia centro, Heredia, Heredia');

    CREATE TABLE #Referencias (Id int IDENTITY(1,1) PRIMARY KEY, Referencia varchar(90) NOT NULL);
    INSERT INTO #Referencias (Referencia) VALUES
        (N'150 m norte de la escuela'),
        (N'frente al supermercado'),
        (N'100 m este del Ebáis'),
        (N'costado oeste del parque'),
        (N'50 m sur de la iglesia'),
        (N'de la plaza 200 m al este'),
        (N'contiguo al salón comunal'),
        (N'300 m noreste de la pulpería'),
        (N'200 m oeste del colegio'),
        (N'detrás del cementerio'),
        (N'75 m sur de la cancha de fútbol'),
        (N'calle principal, casa esquinera');

    CREATE TABLE #Notas (Id int IDENTITY(1,1) PRIMARY KEY, Nota varchar(300) NOT NULL);
    INSERT INTO #Notas (Nota) VALUES
        (N'Separar ropa blanca de color.'),
        (N'Entregar después de las 3 p. m.'),
        (N'Ropa delicada, lavar en frío.'),
        (N'El cliente pasa a retirar.'),
        (N'Incluye dos juegos de sábanas.'),
        (N'Empacar por separado.'),
        (N'Avisar al llegar por WhatsApp.'),
        (N'Sin suavizante en las prendas deportivas.'),
        (N'Mancillas y cuellos con tratamiento especial.'),
        (N'Casa con portón negro, timbre a la derecha.'),
        (N'Dejar con la señora de la casa.'),
        (N'Cobrar contra entrega.');

    CREATE TABLE #Servicios (Ord int PRIMARY KEY, IdServicio int NOT NULL, TipoCobro varchar(20) NOT NULL,
                              PrecioBase decimal(10,2) NOT NULL, CantidadIncluida decimal(10,2) NOT NULL,
                              PrecioAdicional decimal(10,2) NULL);
    INSERT INTO #Servicios (Ord, IdServicio, TipoCobro, PrecioBase, CantidadIncluida, PrecioAdicional)
    SELECT ROW_NUMBER() OVER (ORDER BY IdServicio), IdServicio, TipoCobro, PrecioBase, CantidadIncluida, PrecioAdicional
    FROM dbo.Servicios
    WHERE Activo = 1;
    DECLARE @NumServicios int = (SELECT COUNT(*) FROM #Servicios);

    ---------------------------------------------------------
    -- 1. Numeros y semillas pseudoaleatorias por fila
    ---------------------------------------------------------
    ;WITH n AS (SELECT 1 AS i UNION ALL SELECT i + 1 FROM n WHERE i < 10000)
    SELECT i, ABS(CHECKSUM(NEWID())) AS Seed INTO #Numeros FROM n OPTION (MAXRECURSION 0);

    ---------------------------------------------------------
    -- 2. Clientes (2.500)
    ---------------------------------------------------------
    INSERT INTO dbo.Clientes (Cedula, Nombre, Apellidos, Telefono, Email, Direccion, FechaRegistro, Activo)
    SELECT
        LEFT(Cedula9, 1) + '-' + SUBSTRING(Cedula9, 2, 4) + '-' + SUBSTRING(Cedula9, 6, 4),
        NombreBase,
        Apellidos,
        STUFF('8' + RIGHT('0000000' + CAST(2000000 + i * 37 AS varchar(7)), 7), 5, 0, '-'),
        LOWER(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(NombreBase, ' ', ''), N'á', 'a'), N'é', 'e'), N'í', 'i'), N'ó', 'o'), N'ú', 'u'), N'ñ', 'n'))
            + '.' + LOWER(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Apellido1, ' ', ''), N'á', 'a'), N'é', 'e'), N'í', 'i'), N'ó', 'o'), N'ú', 'u'), N'ñ', 'n'))
            + CAST(i AS varchar(5))
            + CASE i % 6 WHEN 0 THEN '@gmail.com' WHEN 1 THEN '@outlook.com' WHEN 2 THEN '@hotmail.com'
                          WHEN 3 THEN '@icloud.com' WHEN 4 THEN '@yahoo.com' ELSE '@gmail.com' END,
        (SELECT Referencia FROM #Referencias WHERE Id = (Seed % 12) + 1) + ', '
            + (SELECT Lugar FROM #Lugares WHERE Id = ((Seed / 11) % 20) + 1),
        DATEADD(day, -(Seed % 900), @Hoy),
        CASE WHEN Seed % 100 < 95 THEN 1 ELSE 0 END
    FROM (
        SELECT
            i,
            Seed,
            NombreBase,
            Apellidos,
            Apellido1,
            RIGHT('000000000' + CAST(100000000 + (ABS(CHECKSUM(i * 7919)) % 900000000) AS varchar(9)), 9) AS Cedula9
        FROM (
            SELECT
                x.i,
                x.Seed,
                (SELECT Nombre FROM #Nombres WHERE Id = (x.Seed % 48) + 1) AS NombreBase,
                (SELECT Apellido FROM #Apellidos WHERE Id = ((x.Seed / 7) % 40) + 1)
                    + ' ' + (SELECT Apellido FROM #Apellidos WHERE Id = ((x.Seed / 13) % 40) + 1) AS Apellidos,
                (SELECT Apellido FROM #Apellidos WHERE Id = ((x.Seed / 7) % 40) + 1) AS Apellido1
            FROM #Numeros x
            WHERE x.i <= 2500
        ) a
    ) b
    ORDER BY i;

    SELECT @cmin = MIN(IdCliente), @cmax = MAX(IdCliente) FROM dbo.Clientes
    WHERE IdCliente > @cmaxPrev;
    IF ((SELECT COUNT(*) FROM dbo.Clientes WHERE IdCliente > @cmaxPrev) <> 2500)
        THROW 51002, 'La carga de clientes no inserto exactamente 2500 filas.', 1;

    SELECT IdCliente, ROW_NUMBER() OVER (ORDER BY IdCliente) AS N
    INTO #ClientesNuevos
    FROM dbo.Clientes WHERE IdCliente > @cmaxPrev;

    ---------------------------------------------------------
    -- 3. Pedidos (10.000)
    ---------------------------------------------------------
    SELECT
        n.i,
        n.Seed,
        cn.IdCliente                        AS IdCliente,
        FechaPedido,
        DATEADD(day, 1 + (n.Seed % 4), FechaPedido) AS FechaEntrega,
        CASE
            WHEN DATEDIFF(day, FechaPedido, @Hoy) >= 15 THEN
                CASE WHEN n.Seed % 100 < 90 THEN 'Entregado' WHEN n.Seed % 100 < 96 THEN 'Cancelado'
                     WHEN n.Seed % 100 < 98 THEN 'Listo' ELSE 'En proceso' END
            WHEN DATEDIFF(day, FechaPedido, @Hoy) BETWEEN 5 AND 14 THEN
                CASE WHEN n.Seed % 100 < 65 THEN 'Entregado' WHEN n.Seed % 100 < 80 THEN 'Listo'
                     WHEN n.Seed % 100 < 92 THEN 'En proceso' WHEN n.Seed % 100 < 97 THEN 'Cancelado' ELSE 'Recibido' END
            WHEN DATEDIFF(day, FechaPedido, @Hoy) BETWEEN 1 AND 4 THEN
                CASE WHEN n.Seed % 100 < 30 THEN 'Recibido' WHEN n.Seed % 100 < 60 THEN 'En proceso'
                     WHEN n.Seed % 100 < 80 THEN 'Listo' WHEN n.Seed % 100 < 95 THEN 'Entregado' ELSE 'Cancelado' END
            ELSE
                CASE WHEN n.Seed % 100 < 30 THEN 'Pendiente' WHEN n.Seed % 100 < 70 THEN 'Recibido'
                     WHEN n.Seed % 100 < 90 THEN 'En proceso' ELSE 'Listo' END
        END AS Estado,
        (SELECT Nota FROM #Notas WHERE Id = ((n.Seed / 19) % 12) + 1) AS Observaciones
    INTO #Pedidos
    FROM #Numeros n
    INNER JOIN #ClientesNuevos cn ON cn.N = (n.Seed % 2500) + 1
    CROSS APPLY (
        SELECT DATEADD(minute, n.Seed % 60,
                 DATEADD(hour, 8 + (n.Seed % 11),
                   DATEADD(day,
                     -(n.Seed % 334),
                     CAST(CAST(@Hoy AS date) AS datetime2(0))))) AS FechaPedido
    ) f
    WHERE n.i <= 10000;

    INSERT INTO dbo.Pedidos (IdCliente, FechaPedido, FechaEntregaEstimada, Estado, Total, Observaciones)
    SELECT IdCliente, FechaPedido, FechaEntrega, Estado, 0, Observaciones
    FROM #Pedidos ORDER BY i;

    SELECT @pmin = MIN(IdPedido), @pmax = MAX(IdPedido) FROM dbo.Pedidos WHERE IdPedido > @pmaxPrev;
    IF ((SELECT COUNT(*) FROM dbo.Pedidos WHERE IdPedido > @pmaxPrev) <> 10000)
        THROW 51003, 'La carga de pedidos no inserto exactamente 10000 filas.', 1;

    SELECT IdPedido, ROW_NUMBER() OVER (ORDER BY IdPedido) AS N
    INTO #PedidosCreados
    FROM dbo.Pedidos
    WHERE IdPedido BETWEEN @pmin AND @pmax;

    ---------------------------------------------------------
    -- 4. Detalle de pedido (1 a 4 lineas por pedido)
    ---------------------------------------------------------
    ;WITH lineas AS (
        SELECT 1 AS L UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    )
    SELECT
        pc.IdPedido,
        L,
        p.Seed,
        s.IdServicio,
        s.TipoCobro,
        s.PrecioBase,
        s.CantidadIncluida,
        ISNULL(s.PrecioAdicional, 0) AS PrecioAdicional,
        CASE s.TipoCobro
            WHEN 'Kilogramo' THEN CAST(2 + ((p.Seed / L) % 8) AS decimal(10,2))
            WHEN 'Uniforme'  THEN CAST(1 + ((p.Seed / L) % 6) AS decimal(10,2))
            ELSE                  CAST(1 + ((p.Seed / L) % 4) AS decimal(10,2))
        END AS Cantidad
    INTO #Lineas
    FROM #PedidosCreados pc
    INNER JOIN #Pedidos p ON p.i = pc.N
    INNER JOIN lineas l ON l.L <= 1 + (p.Seed % 4)
    INNER JOIN #Servicios s ON s.Ord = ((p.Seed / 7) + (l.L - 1)) % @NumServicios + 1;

    INSERT INTO dbo.DetallePedido (IdPedido, IdServicio, Cantidad, PrecioBase, MontoAdicional, Subtotal)
    SELECT
        IdPedido,
        IdServicio,
        Cantidad,
        PrecioBase,
        CASE WHEN Cantidad > CantidadIncluida THEN PrecioAdicional * (Cantidad - CantidadIncluida) ELSE 0 END,
        PrecioBase * Cantidad
            + CASE WHEN Cantidad > CantidadIncluida THEN PrecioAdicional * (Cantidad - CantidadIncluida) ELSE 0 END
    FROM #Lineas;

    SELECT @dmin = MIN(IdDetalle), @dmax = MAX(IdDetalle) FROM dbo.DetallePedido WHERE IdDetalle > @dmaxPrev;

    ---------------------------------------------------------
    -- 5. Pagos (abonos y pagos completos, nunca sobre el total)
    ---------------------------------------------------------
    INSERT INTO dbo.Pagos (IdPedido, FechaPago, Monto, MetodoPago, EstadoPago, Referencia)
    SELECT
        pc.IdPedido,
        CASE WHEN FechaPago > @Hoy THEN @Hoy ELSE FechaPago END,
        Monto,
        CASE p.Seed % 2 WHEN 0 THEN 'SINPE Movil' ELSE 'Efectivo' END,
        EstadoPago,
        CASE p.Seed % 2 WHEN 0 THEN 'SINPE-' + RIGHT('00000000' + CAST(10000000 + p.Seed % 89999999 AS varchar(8)), 8) ELSE NULL END
    FROM #PedidosCreados pc
    INNER JOIN #Pedidos p ON p.i = pc.N
    INNER JOIN dbo.Pedidos dp ON dp.IdPedido = pc.IdPedido
    CROSS APPLY (
        SELECT
            CASE WHEN p.Seed % 100 < 55 THEN CAST(dp.Total AS decimal(10,2))
                 WHEN p.Seed % 100 < 70 THEN CAST(ROUND(dp.Total * 0.5, 0) AS decimal(10,2))
                 WHEN p.Seed % 100 < 80 THEN CAST(dp.Total AS decimal(10,2))
                 ELSE CAST(ROUND(dp.Total * 0.3, 0) AS decimal(10,2)) END AS Monto,
            CASE WHEN p.Seed % 100 < 70 THEN 'Pagado'
                 WHEN p.Seed % 100 < 80 THEN 'Pendiente'
                 ELSE 'Pagado' END AS EstadoPago,
            DATEADD(hour, 8 + (p.Seed % 10), DATEADD(day, p.Seed % 3, p.FechaPedido)) AS FechaPago
    ) calc
    WHERE dp.Estado <> 'Cancelado'
      AND dp.Total > 0
      AND p.Seed % 100 < 85
      AND Monto > 0;

    INSERT INTO dbo.Pagos (IdPedido, FechaPago, Monto, MetodoPago, EstadoPago, Referencia)
    SELECT
        pc.IdPedido, @Hoy, CAST(ROUND(dp.Total * 0.7, 0) AS decimal(10,2)), 'Efectivo', 'Pendiente', NULL
    FROM #PedidosCreados pc
    INNER JOIN #Pedidos p ON p.i = pc.N
    INNER JOIN dbo.Pedidos dp ON dp.IdPedido = pc.IdPedido
    WHERE dp.Estado <> 'Cancelado'
      AND dp.Total > 0
      AND p.Seed % 100 >= 80 AND p.Seed % 100 < 85;

    SELECT @gmin = MIN(IdPago), @gmax = MAX(IdPago) FROM dbo.Pagos WHERE IdPago > @gmaxPrev;
    IF @gmax IS NULL BEGIN SET @gmin = 0; SET @gmax = -1; END

    ---------------------------------------------------------
    -- 6. Recolecciones (40% de los pedidos)
    ---------------------------------------------------------
    INSERT INTO dbo.Recolecciones (IdPedido, Direccion, FechaProgramada, Estado, Observaciones)
    SELECT
        pc.IdPedido,
        c.Direccion,
        FechaProgramada,
        CASE
            WHEN dp.Estado = 'Cancelado' THEN 'Cancelada'
            WHEN FechaProgramada < DATEADD(day, -1, @Hoy) THEN
                CASE WHEN (p.Seed / 97) % 100 < 88 THEN 'Recolectada' ELSE 'Cancelada' END
            ELSE 'Programada'
        END,
        CASE WHEN p.Seed % 100 < 30 THEN (SELECT Nota FROM #Notas WHERE Id = ((p.Seed / 23) % 12) + 1) ELSE NULL END
    FROM #PedidosCreados pc
    INNER JOIN #Pedidos p ON p.i = pc.N
    INNER JOIN dbo.Pedidos dp ON dp.IdPedido = pc.IdPedido
    INNER JOIN dbo.Clientes c ON c.IdCliente = dp.IdCliente
    CROSS APPLY (
        SELECT DATEADD(minute, p.Seed % 60,
                 DATEADD(hour, 8 + (p.Seed % 8),
                   DATEADD(day, 1 + (p.Seed % 3), dp.FechaPedido))) AS FechaProgramada
    ) f
    WHERE p.Seed % 100 < 40;

    SELECT @rmin = MIN(IdRecoleccion), @rmax = MAX(IdRecoleccion) FROM dbo.Recolecciones WHERE IdRecoleccion > @rmaxPrev;
    IF @rmax IS NULL BEGIN SET @rmin = 0; SET @rmax = -1; END

    ---------------------------------------------------------
    -- 7. Inventario (18 insumos) y promociones (6)
    ---------------------------------------------------------
    CREATE TABLE #Inventario (Nombre varchar(100), Descripcion varchar(250), Cantidad decimal(10,2),
                              Unidad varchar(20), Minima decimal(10,2));
    INSERT INTO #Inventario VALUES
        (N'Detergente líquido', N'Detergente biodegradable concentrado', 85.00, 'Litro', 30.00),
        (N'Suavizante de telas', N'Suavizante aroma floral', 62.50, 'Litro', 25.00),
        (N'Blanqueador con oxígeno', N'Blanqueador sin cloro para ropa blanca', 18.00, 'Kilogramo', 20.00),
        (N'Jabón en polvo', N'Jabón multiuso para carga pesada', 120.00, 'Kilogramo', 40.00),
        (N'Bolsas plásticas grandes', N'Bolsa transparente 60x80 cm', 900.00, 'Unidad', 300.00),
        (N'Ganchos para ropa', N'Gancho plástico reforzado', 1500.00, 'Unidad', 500.00),
        (N'Perchas plásticas', N'Percha para camisa y pantalón', 700.00, 'Unidad', 250.00),
        (N'Fundas para traje', N'Funda protectora para traje', 150.00, 'Unidad', 60.00),
        (N'Aromatizante para ropa', N'Aroma lavanda para acabado', 25.00, 'Litro', 10.00),
        (N'Quitamanchas enzimático', N'Tratamiento localizado de manchas', 12.00, 'Litro', 15.00),
        (N'Cepillo para manchas', N'Cepillo de cerdas suaves', 40.00, 'Unidad', 15.00),
        (N'Guantes de nitrilo', N'Guantes desechables talla M', 800.00, 'Unidad', 200.00),
        (N'Etiquetas adhesivas', N'Etiqueta para identificar prendas', 2000.00, 'Unidad', 500.00),
        (N'Papel térmico para recibos', N'Rollo 80 mm para impresora', 30.00, 'Unidad', 10.00),
        (N'Cinta adhesiva', N'Cinta transparente de embalaje', 45.00, 'Unidad', 15.00),
        (N'Canasto para ropa', N'Canasto plástico 40 litros', 60.00, 'Unidad', 20.00),
        (N'Malla para ropa delicada', N'Bolsa de malla para lavado', 120.00, 'Unidad', 40.00),
        (N'Desinfectante', N'Desinfectante multiuso para área de lavado', 35.00, 'Litro', 20.00);

    INSERT INTO dbo.Inventario (NombreProducto, Descripcion, Cantidad, UnidadMedida, CantidadMinima, FechaActualizacion, Activo)
    SELECT i.Nombre, i.Descripcion, i.Cantidad, i.Unidad, i.Minima, @Hoy, 1
    FROM #Inventario i
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Inventario x WHERE x.NombreProducto = i.Nombre);

    SELECT @imin = MIN(IdInventario), @imax = MAX(IdInventario) FROM dbo.Inventario WHERE IdInventario > @imaxPrev;
    IF @imax IS NULL BEGIN SET @imin = 0; SET @imax = -1; END

    INSERT INTO dbo.Promociones (IdServicio, NombrePromocion, Descripcion, PorcentajeDescuento, FechaInicio, FechaFin, Activa)
    SELECT v.IdServicio, v.Nombre, v.Descripcion, v.Pct, v.Inicio, v.Fin,
           CASE WHEN v.Fin < CAST(GETDATE() AS date) THEN CAST(0 AS bit) ELSE v.Activa END
    FROM (VALUES
        (CAST(7 AS int),   N'Cortinas 15%',                N'15% en lavado de cortinas por kilogramo',         CAST(15.00 AS decimal(5,2)), CAST('2026-01-15' AS date), CAST('2026-12-31' AS date), CAST(1 AS bit)),
        (CAST(2002 AS int),N'Edredones 20%',               N'20% en lavado de edredones en temporada lluviosa',CAST(20.00 AS decimal(5,2)), CAST('2026-05-01' AS date), CAST('2026-11-30' AS date), CAST(1 AS bit)),
        (CAST(2003 AS int),N'Uniformes escolares 10%',     N'10% en uniformes durante febrero y marzo',        CAST(10.00 AS decimal(5,2)), CAST('2026-02-01' AS date), CAST('2026-03-31' AS date), CAST(0 AS bit)),
        (CAST(NULL AS int),N'Cliente nuevo 10%',           N'10% en el primer pedido del cliente',             CAST(10.00 AS decimal(5,2)), CAST('2026-01-01' AS date), CAST('2026-12-31' AS date), CAST(1 AS bit)),
        (CAST(4 AS int),   N'Martes de lavado 12%',        N'12% en lavado, secado y doblado los martes',      CAST(12.00 AS decimal(5,2)), CAST('2026-03-01' AS date), CAST('2026-12-31' AS date), CAST(1 AS bit)),
        (CAST(NULL AS int),N'Recoleccion gratis',          N'Recoleccion sin costo en Turrialba centro',       CAST(5.00 AS decimal(5,2)),  CAST('2026-06-01' AS date), CAST('2026-12-31' AS date), CAST(1 AS bit))
    ) v (IdServicio, Nombre, Descripcion, Pct, Inicio, Fin, Activa)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Promociones p WHERE p.NombrePromocion = v.Nombre);

    -- Ninguna promocion vencida debe quedar marcada como activa.
    UPDATE dbo.Promociones SET Activa = 0 WHERE Activa = 1 AND FechaFin < CAST(GETDATE() AS date);

    SELECT @tmin = MIN(IdPromocion), @tmax = MAX(IdPromocion) FROM dbo.Promociones WHERE IdPromocion > @tmaxPrev;
    IF @tmax IS NULL BEGIN SET @tmin = 0; SET @tmax = -1; END

    ---------------------------------------------------------
    -- 8. Manifiesto para poder revertir (sin crear tablas)
    ---------------------------------------------------------
    DECLARE @json nvarchar(4000) = CONCAT(N'{"fecha":"', CONVERT(nvarchar(30), SYSUTCDATETIME(), 126),
        N'","clientes":[', @cmin, N',', @cmax,
        N'],"pedidos":[', @pmin, N',', @pmax,
        N'],"detalle":[', @dmin, N',', @dmax,
        N'],"pagos":[', @gmin, N',', @gmax,
        N'],"recolecciones":[', @rmin, N',', @rmax,
        N'],"inventario":[', @imin, N',', @imax,
        N'],"promociones":[', @tmin, N',', @tmax, N']}');

    EXEC sys.sp_addextendedproperty @name = N'CargaMasivaManifiesto', @value = @json;

    COMMIT TRAN;
    PRINT 'Carga masiva completada.';
    PRINT @json;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    THROW;
END CATCH;

