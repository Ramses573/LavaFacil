USE [LavaFacil];
GO

-- Avatar personalizado: imagen opcional (data URL) ademas del avatar simbolico.
IF COL_LENGTH('dbo.PerfilesApp','AvatarImagen') IS NULL
    ALTER TABLE dbo.PerfilesApp ADD AvatarImagen NVARCHAR(MAX) NULL;
GO

CREATE OR ALTER PROCEDURE dbo.app_Preferencias @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    SELECT COALESCE(p.Avatar,'Iniciales') AS Avatar,COALESCE(p.Tema,'Oceano') AS Tema,
        COALESCE(p.Biografia,N'') AS Biografia,c.Direccion,p.AvatarImagen
    FROM dbo.Usuarios u LEFT JOIN dbo.PerfilesApp p ON p.IdUsuario=u.IdUsuario
    LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente WHERE u.IdUsuario=@IdUsuario;
END;
GO

CREATE OR ALTER PROCEDURE dbo.app_GuardarPreferencias
    @IdUsuario INT,@Avatar VARCHAR(20),@Tema VARCHAR(20),@Biografia NVARCHAR(200),
    @Direccion VARCHAR(250)='',@AvatarImagen NVARCHAR(MAX)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    IF @Avatar NOT IN ('Iniciales','Burbuja','Gota','Camisa','Flor') OR @Tema NOT IN ('Oceano','Bosque','Violeta')
        THROW 50101,'Selecciona un avatar y tema validos.',1;
    IF @AvatarImagen IS NOT NULL AND LEN(@AvatarImagen)>0
       AND (LEN(@AvatarImagen)>700000 OR @AvatarImagen NOT LIKE 'data:image/%')
        THROW 50101,'La imagen del avatar no es valida o supera el tamano permitido.',1;
    BEGIN TRANSACTION;
    IF EXISTS(SELECT 1 FROM dbo.PerfilesApp WITH(UPDLOCK,HOLDLOCK) WHERE IdUsuario=@IdUsuario)
        UPDATE dbo.PerfilesApp SET Avatar=@Avatar,Tema=@Tema,Biografia=@Biografia,
            AvatarImagen=NULLIF(@AvatarImagen,'') WHERE IdUsuario=@IdUsuario;
    ELSE INSERT dbo.PerfilesApp(IdUsuario,Avatar,Tema,Biografia,AvatarImagen)
        VALUES(@IdUsuario,@Avatar,@Tema,@Biografia,NULLIF(@AvatarImagen,''));
    UPDATE c SET Direccion=@Direccion FROM dbo.Clientes c JOIN dbo.Usuarios u ON u.IdCliente=c.IdCliente WHERE u.IdUsuario=@IdUsuario;
    COMMIT;
    EXEC dbo.app_Preferencias @IdUsuario;
END;
GO
