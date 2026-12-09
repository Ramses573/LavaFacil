/* =========================================================
   LavaFacil - Reversa de la carga masiva de demostracion
   ---------------------------------------------------------
   Borra exactamente las filas insertadas por
   10_CargaMasiva_DatosReales.sql, usando los rangos de ID
   guardados en la propiedad extendida CargaMasivaManifiesto.

   No toca los datos oficiales ni los creados desde la web.

   Uso:  sqlcmd -S <servidor> -E -C -I -d LavaFacil -i 11_Reversa_CargaMasiva.sql
   ========================================================= */
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @json nvarchar(4000);

SELECT @json = CAST(value AS nvarchar(4000))
FROM sys.extended_properties
WHERE class = 0 AND name = N'CargaMasivaManifiesto';

IF @json IS NULL
    THROW 51101, 'No hay una carga masiva registrada en esta base.', 1;

DECLARE @cmin int, @cmax int, @pmin int, @pmax int, @dmin int, @dmax int;
DECLARE @gmin int, @gmax int, @rmin int, @rmax int, @imin int, @imax int, @tmin int, @tmax int;

SELECT @cmin = MAX(CASE WHEN j.[key] = 0 THEN CAST(j.[value] AS int) END),
       @cmax = MAX(CASE WHEN j.[key] = 1 THEN CAST(j.[value] AS int) END)
FROM OPENJSON(@json, '$.clientes') j;
SELECT @pmin = MAX(CASE WHEN j.[key] = 0 THEN CAST(j.[value] AS int) END),
       @pmax = MAX(CASE WHEN j.[key] = 1 THEN CAST(j.[value] AS int) END)
FROM OPENJSON(@json, '$.pedidos') j;
SELECT @dmin = MAX(CASE WHEN j.[key] = 0 THEN CAST(j.[value] AS int) END),
       @dmax = MAX(CASE WHEN j.[key] = 1 THEN CAST(j.[value] AS int) END)
FROM OPENJSON(@json, '$.detalle') j;
SELECT @gmin = MAX(CASE WHEN j.[key] = 0 THEN CAST(j.[value] AS int) END),
       @gmax = MAX(CASE WHEN j.[key] = 1 THEN CAST(j.[value] AS int) END)
FROM OPENJSON(@json, '$.pagos') j;
SELECT @rmin = MAX(CASE WHEN j.[key] = 0 THEN CAST(j.[value] AS int) END),
       @rmax = MAX(CASE WHEN j.[key] = 1 THEN CAST(j.[value] AS int) END)
FROM OPENJSON(@json, '$.recolecciones') j;
SELECT @imin = MAX(CASE WHEN j.[key] = 0 THEN CAST(j.[value] AS int) END),
       @imax = MAX(CASE WHEN j.[key] = 1 THEN CAST(j.[value] AS int) END)
FROM OPENJSON(@json, '$.inventario') j;
SELECT @tmin = MAX(CASE WHEN j.[key] = 0 THEN CAST(j.[value] AS int) END),
       @tmax = MAX(CASE WHEN j.[key] = 1 THEN CAST(j.[value] AS int) END)
FROM OPENJSON(@json, '$.promociones') j;

BEGIN TRAN;
BEGIN TRY
    IF @gmin <= @gmax DELETE FROM dbo.Pagos        WHERE IdPago        BETWEEN @gmin AND @gmax;
    IF @rmin <= @rmax DELETE FROM dbo.Recolecciones WHERE IdRecoleccion BETWEEN @rmin AND @rmax;
    IF @dmin <= @dmax DELETE FROM dbo.DetallePedido WHERE IdDetalle     BETWEEN @dmin AND @dmax;
    IF @pmin <= @pmax DELETE FROM dbo.Pedidos       WHERE IdPedido      BETWEEN @pmin AND @pmax;
    IF @cmin <= @cmax DELETE FROM dbo.Clientes      WHERE IdCliente     BETWEEN @cmin AND @cmax;
    IF @imin <= @imax DELETE FROM dbo.Inventario    WHERE IdInventario  BETWEEN @imin AND @imax;
    IF @tmin <= @tmax DELETE FROM dbo.Promociones   WHERE IdPromocion   BETWEEN @tmin AND @tmax;
    IF @pmin <= @pmax BEGIN
        DELETE FROM dbo.DetallePedido WHERE IdPedido BETWEEN @pmin AND @pmax;
    END

    EXEC sys.sp_dropextendedproperty @name = N'CargaMasivaManifiesto';

    COMMIT TRAN;
    PRINT 'Carga masiva revertida.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    THROW;
END CATCH;
