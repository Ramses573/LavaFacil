-- ============================================================================
--  LavaFacil - Script completo: estructura + datos + programacion
--  Generado desde la base [LavaFacil] en [127.0.0.1,1433] el 2026-12-04 16:40.
--  Contenido: 14 tablas, 0 vistas, 0 funciones,
--             110 procedimientos almacenados y triggers.
--
--  USO
--    1. Abrir SSMS y activar Consulta > Modo SQLCMD.
--    2. Ejecutar sobre una instancia donde la base [LavaFacil] NO exista o este vacia.
--    3. El script crea la base si falta y se detiene si ya contiene tablas.
--
--  CUENTAS
--    Los hashes PBKDF2 originales NO se incluyen (el repositorio es publico).
--    Todas las cuentas exportadas usan la clave de demostracion: LavaFacil2026!
--    Cambiala desde el aplicativo (Perfil > Cambiar clave) tras la primera entrada.
-- ============================================================================
:ON ERROR EXIT
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
USE [master]
GO
IF DB_ID(N'LavaFacil') IS NULL EXEC(N'CREATE DATABASE [LavaFacil]');
GO
USE [LavaFacil]
GO
IF EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped = 0)
    THROW 50000, 'La base [LavaFacil] ya contiene tablas. Ejecute este script sobre una base vacia.', 1;
GO
SET NOCOUNT ON;
GO

-- ##########################################################################
-- 1. TABLAS
-- ##########################################################################

-- ---- dbo.Clientes ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[Clientes](
	[IdCliente] [int] IDENTITY(1,1) NOT NULL,
	[Cedula] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Nombre] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Apellidos] [varchar](100) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Telefono] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Email] [varchar](150) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Direccion] [varchar](250) COLLATE Modern_Spanish_CI_AS NULL,
	[FechaRegistro] [datetime] NOT NULL,
	[Activo] [bit] NOT NULL,
 CONSTRAINT [PK_Clientes] PRIMARY KEY CLUSTERED 
(
	[IdCliente] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Clientes_Cedula] UNIQUE NONCLUSTERED 
(
	[Cedula] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Clientes_Email] UNIQUE NONCLUSTERED 
(
	[Email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
ALTER TABLE [dbo].[Clientes] ADD  CONSTRAINT [DF_Clientes_FechaRegistro]  DEFAULT (getdate()) FOR [FechaRegistro]
ALTER TABLE [dbo].[Clientes] ADD  CONSTRAINT [DF_Clientes_Activo]  DEFAULT ((1)) FOR [Activo]
GO

-- ---- dbo.CorreoEnvios ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[CorreoEnvios](
	[IdEnvio] [bigint] IDENTITY(1,1) NOT NULL,
	[Tipo] [varchar](30) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[ClaveUnica] [varchar](180) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[IdPedido] [int] NULL,
	[IdPago] [int] NULL,
	[Destino] [varchar](150) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Asunto] [varchar](200) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[DatosJson] [nvarchar](max) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Estado] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Intentos] [int] NOT NULL,
	[ProximoIntento] [datetime2](0) NOT NULL,
	[ProcesandoHasta] [datetime2](0) NULL,
	[CreadoEn] [datetime2](0) NOT NULL,
	[EnviadoEn] [datetime2](0) NULL,
	[UltimoError] [varchar](1000) COLLATE Modern_Spanish_CI_AS NULL,
	[TokenLease] [uniqueidentifier] NULL,
 CONSTRAINT [PK_CorreoEnvios] PRIMARY KEY CLUSTERED 
(
	[IdEnvio] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UX_CorreoEnvios_ClaveUnica] UNIQUE NONCLUSTERED 
(
	[ClaveUnica] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

SET ANSI_PADDING OFF
CREATE NONCLUSTERED INDEX [IX_CorreoEnvios_IdPago] ON [dbo].[CorreoEnvios]
(
	[IdPago] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_CorreoEnvios_IdPedido] ON [dbo].[CorreoEnvios]
(
	[IdPedido] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_CorreoEnvios_Lease] ON [dbo].[CorreoEnvios]
(
	[ProcesandoHasta] ASC
)
INCLUDE([Estado],[ProximoIntento]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
SET ANSI_PADDING ON

CREATE NONCLUSTERED INDEX [IX_CorreoEnvios_Pendientes] ON [dbo].[CorreoEnvios]
(
	[Estado] ASC,
	[ProximoIntento] ASC
)
INCLUDE([ProcesandoHasta],[Intentos]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
ALTER TABLE [dbo].[CorreoEnvios] ADD  CONSTRAINT [DF_CorreoEnvios_Estado]  DEFAULT ('Pendiente') FOR [Estado]
ALTER TABLE [dbo].[CorreoEnvios] ADD  CONSTRAINT [DF_CorreoEnvios_Intentos]  DEFAULT ((0)) FOR [Intentos]
ALTER TABLE [dbo].[CorreoEnvios] ADD  CONSTRAINT [DF_CorreoEnvios_ProximoIntento]  DEFAULT (sysutcdatetime()) FOR [ProximoIntento]
ALTER TABLE [dbo].[CorreoEnvios] ADD  CONSTRAINT [DF_CorreoEnvios_CreadoEn]  DEFAULT (sysutcdatetime()) FOR [CreadoEn]
ALTER TABLE [dbo].[CorreoEnvios]  WITH CHECK ADD  CONSTRAINT [CK_CorreoEnvios_Estado] CHECK  (([Estado]='Error' OR [Estado]='Enviado' OR [Estado]='Procesando' OR [Estado]='Pendiente'))
ALTER TABLE [dbo].[CorreoEnvios] CHECK CONSTRAINT [CK_CorreoEnvios_Estado]
GO

-- ---- dbo.DetallePedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DetallePedido](
	[IdDetalle] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[IdServicio] [int] NOT NULL,
	[Cantidad] [decimal](10, 2) NOT NULL,
	[PrecioBase] [decimal](10, 2) NOT NULL,
	[MontoAdicional] [decimal](10, 2) NOT NULL,
	[Subtotal] [decimal](10, 2) NOT NULL,
 CONSTRAINT [PK_DetallePedido] PRIMARY KEY CLUSTERED 
(
	[IdDetalle] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE NONCLUSTERED INDEX [IX_DetallePedido_IdPedido] ON [dbo].[DetallePedido]
(
	[IdPedido] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_DetallePedido_IdServicio] ON [dbo].[DetallePedido]
(
	[IdServicio] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
ALTER TABLE [dbo].[DetallePedido] ADD  CONSTRAINT [DF_DetallePedido_MontoAdicional]  DEFAULT ((0)) FOR [MontoAdicional]
ALTER TABLE [dbo].[DetallePedido]  WITH CHECK ADD  CONSTRAINT [CK_DetallePedido_Cantidad] CHECK  (([Cantidad]>(0)))
ALTER TABLE [dbo].[DetallePedido] CHECK CONSTRAINT [CK_DetallePedido_Cantidad]
ALTER TABLE [dbo].[DetallePedido]  WITH CHECK ADD  CONSTRAINT [CK_DetallePedido_MontoAdicional] CHECK  (([MontoAdicional]>=(0)))
ALTER TABLE [dbo].[DetallePedido] CHECK CONSTRAINT [CK_DetallePedido_MontoAdicional]
ALTER TABLE [dbo].[DetallePedido]  WITH CHECK ADD  CONSTRAINT [CK_DetallePedido_PrecioBase] CHECK  (([PrecioBase]>=(0)))
ALTER TABLE [dbo].[DetallePedido] CHECK CONSTRAINT [CK_DetallePedido_PrecioBase]
ALTER TABLE [dbo].[DetallePedido]  WITH CHECK ADD  CONSTRAINT [CK_DetallePedido_Subtotal] CHECK  (([Subtotal]>=(0)))
ALTER TABLE [dbo].[DetallePedido] CHECK CONSTRAINT [CK_DetallePedido_Subtotal]
GO

-- ---- dbo.Empleados ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[Empleados](
	[IdEmpleado] [int] IDENTITY(1,1) NOT NULL,
	[Cedula] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Nombre] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Apellidos] [varchar](100) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Telefono] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Email] [varchar](150) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Cargo] [varchar](30) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[FechaIngreso] [date] NOT NULL,
	[Activo] [bit] NOT NULL,
 CONSTRAINT [PK_Empleados] PRIMARY KEY CLUSTERED 
(
	[IdEmpleado] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Empleados_Cedula] UNIQUE NONCLUSTERED 
(
	[Cedula] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Empleados_Email] UNIQUE NONCLUSTERED 
(
	[Email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
ALTER TABLE [dbo].[Empleados] ADD  CONSTRAINT [DF_Empleados_Activo]  DEFAULT ((1)) FOR [Activo]
ALTER TABLE [dbo].[Empleados]  WITH CHECK ADD  CONSTRAINT [CK_Empleados_Cargo] CHECK  (([Cargo]='Administrador' OR [Cargo]='Empleado'))
ALTER TABLE [dbo].[Empleados] CHECK CONSTRAINT [CK_Empleados_Cargo]
GO

-- ---- dbo.Empresa ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[Empresa](
	[IdEmpresa] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [varchar](150) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Eslogan] [varchar](200) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Descripcion] [nvarchar](1000) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Telefono] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Email] [varchar](150) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Direccion] [varchar](250) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Horario] [varchar](200) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Facebook] [varchar](200) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Instagram] [varchar](200) COLLATE Modern_Spanish_CI_AS NOT NULL,
 CONSTRAINT [PK_Empresa] PRIMARY KEY CLUSTERED 
(
	[IdEmpresa] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
ALTER TABLE [dbo].[Empresa] ADD  CONSTRAINT [DF_Empresa_Eslogan]  DEFAULT ('') FOR [Eslogan]
ALTER TABLE [dbo].[Empresa] ADD  CONSTRAINT [DF_Empresa_Descripcion]  DEFAULT ('') FOR [Descripcion]
ALTER TABLE [dbo].[Empresa] ADD  CONSTRAINT [DF_Empresa_Telefono]  DEFAULT ('') FOR [Telefono]
ALTER TABLE [dbo].[Empresa] ADD  CONSTRAINT [DF_Empresa_Email]  DEFAULT ('') FOR [Email]
ALTER TABLE [dbo].[Empresa] ADD  CONSTRAINT [DF_Empresa_Direccion]  DEFAULT ('') FOR [Direccion]
ALTER TABLE [dbo].[Empresa] ADD  CONSTRAINT [DF_Empresa_Horario]  DEFAULT ('') FOR [Horario]
ALTER TABLE [dbo].[Empresa] ADD  CONSTRAINT [DF_Empresa_Facebook]  DEFAULT ('') FOR [Facebook]
ALTER TABLE [dbo].[Empresa] ADD  CONSTRAINT [DF_Empresa_Instagram]  DEFAULT ('') FOR [Instagram]
GO

-- ---- dbo.Inventario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[Inventario](
	[IdInventario] [int] IDENTITY(1,1) NOT NULL,
	[NombreProducto] [varchar](100) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Descripcion] [varchar](250) COLLATE Modern_Spanish_CI_AS NULL,
	[Cantidad] [decimal](10, 2) NOT NULL,
	[UnidadMedida] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[CantidadMinima] [decimal](10, 2) NOT NULL,
	[FechaActualizacion] [datetime] NOT NULL,
	[Activo] [bit] NOT NULL,
 CONSTRAINT [PK_Inventario] PRIMARY KEY CLUSTERED 
(
	[IdInventario] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Inventario_Producto] UNIQUE NONCLUSTERED 
(
	[NombreProducto] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
ALTER TABLE [dbo].[Inventario] ADD  CONSTRAINT [DF_Inventario_Fecha]  DEFAULT (getdate()) FOR [FechaActualizacion]
ALTER TABLE [dbo].[Inventario] ADD  CONSTRAINT [DF_Inventario_Activo]  DEFAULT ((1)) FOR [Activo]
ALTER TABLE [dbo].[Inventario]  WITH CHECK ADD  CONSTRAINT [CK_Inventario_Cantidad] CHECK  (([Cantidad]>=(0)))
ALTER TABLE [dbo].[Inventario] CHECK CONSTRAINT [CK_Inventario_Cantidad]
ALTER TABLE [dbo].[Inventario]  WITH CHECK ADD  CONSTRAINT [CK_Inventario_CantidadMinima] CHECK  (([CantidadMinima]>=(0)))
ALTER TABLE [dbo].[Inventario] CHECK CONSTRAINT [CK_Inventario_CantidadMinima]
ALTER TABLE [dbo].[Inventario]  WITH CHECK ADD  CONSTRAINT [CK_Inventario_Unidad] CHECK  (([UnidadMedida]='Unidad' OR [UnidadMedida]='Gramo' OR [UnidadMedida]='Kilogramo' OR [UnidadMedida]='Mililitro' OR [UnidadMedida]='Litro'))
ALTER TABLE [dbo].[Inventario] CHECK CONSTRAINT [CK_Inventario_Unidad]
GO

-- ---- dbo.Pagos ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[Pagos](
	[IdPago] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[FechaPago] [datetime] NOT NULL,
	[Monto] [decimal](10, 2) NOT NULL,
	[MetodoPago] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[EstadoPago] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Referencia] [varchar](100) COLLATE Modern_Spanish_CI_AS NULL,
 CONSTRAINT [PK_Pagos] PRIMARY KEY CLUSTERED 
(
	[IdPago] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
CREATE NONCLUSTERED INDEX [IX_Pagos_IdPedido] ON [dbo].[Pagos]
(
	[IdPedido] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
ALTER TABLE [dbo].[Pagos] ADD  CONSTRAINT [DF_Pagos_FechaPago]  DEFAULT (getdate()) FOR [FechaPago]
ALTER TABLE [dbo].[Pagos] ADD  CONSTRAINT [DF_Pagos_Estado]  DEFAULT ('Pendiente') FOR [EstadoPago]
ALTER TABLE [dbo].[Pagos]  WITH CHECK ADD  CONSTRAINT [CK_Pagos_Estado] CHECK  (([EstadoPago]='Anulado' OR [EstadoPago]='Pagado' OR [EstadoPago]='Pendiente'))
ALTER TABLE [dbo].[Pagos] CHECK CONSTRAINT [CK_Pagos_Estado]
ALTER TABLE [dbo].[Pagos]  WITH CHECK ADD  CONSTRAINT [CK_Pagos_Metodo] CHECK  (([MetodoPago]='SINPE Movil' OR [MetodoPago]='Efectivo'))
ALTER TABLE [dbo].[Pagos] CHECK CONSTRAINT [CK_Pagos_Metodo]
ALTER TABLE [dbo].[Pagos]  WITH CHECK ADD  CONSTRAINT [CK_Pagos_Monto] CHECK  (([Monto]>(0)))
ALTER TABLE [dbo].[Pagos] CHECK CONSTRAINT [CK_Pagos_Monto]
GO

-- ---- dbo.Pedidos ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[Pedidos](
	[IdPedido] [int] IDENTITY(1,1) NOT NULL,
	[IdCliente] [int] NOT NULL,
	[FechaPedido] [datetime] NOT NULL,
	[FechaEntregaEstimada] [datetime] NULL,
	[Estado] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Total] [decimal](10, 2) NOT NULL,
	[Observaciones] [varchar](300) COLLATE Modern_Spanish_CI_AS NULL,
 CONSTRAINT [PK_Pedidos] PRIMARY KEY CLUSTERED 
(
	[IdPedido] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
SET ANSI_PADDING ON

CREATE NONCLUSTERED INDEX [IX_Pedidos_Estado] ON [dbo].[Pedidos]
(
	[Estado] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_Pedidos_FechaPedido] ON [dbo].[Pedidos]
(
	[FechaPedido] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_Pedidos_IdCliente_FechaPedido] ON [dbo].[Pedidos]
(
	[IdCliente] ASC,
	[FechaPedido] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
ALTER TABLE [dbo].[Pedidos] ADD  CONSTRAINT [DF_Pedidos_FechaPedido]  DEFAULT (getdate()) FOR [FechaPedido]
ALTER TABLE [dbo].[Pedidos] ADD  CONSTRAINT [DF_Pedidos_Estado]  DEFAULT ('Pendiente') FOR [Estado]
ALTER TABLE [dbo].[Pedidos] ADD  CONSTRAINT [DF_Pedidos_Total]  DEFAULT ((0)) FOR [Total]
ALTER TABLE [dbo].[Pedidos]  WITH CHECK ADD  CONSTRAINT [CK_Pedidos_Estado] CHECK  (([Estado]='Cancelado' OR [Estado]='Entregado' OR [Estado]='Listo' OR [Estado]='En proceso' OR [Estado]='Recibido' OR [Estado]='Pendiente'))
ALTER TABLE [dbo].[Pedidos] CHECK CONSTRAINT [CK_Pedidos_Estado]
ALTER TABLE [dbo].[Pedidos]  WITH CHECK ADD  CONSTRAINT [CK_Pedidos_Total] CHECK  (([Total]>=(0)))
ALTER TABLE [dbo].[Pedidos] CHECK CONSTRAINT [CK_Pedidos_Total]
GO

-- ---- dbo.PerfilesApp ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[PerfilesApp](
	[IdUsuario] [int] NOT NULL,
	[Avatar] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Tema] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Biografia] [nvarchar](200) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[AvatarImagen] [nvarchar](max) COLLATE Modern_Spanish_CI_AS NULL,
PRIMARY KEY CLUSTERED 
(
	[IdUsuario] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
ALTER TABLE [dbo].[PerfilesApp] ADD  DEFAULT ('Iniciales') FOR [Avatar]
ALTER TABLE [dbo].[PerfilesApp] ADD  DEFAULT ('Oceano') FOR [Tema]
ALTER TABLE [dbo].[PerfilesApp] ADD  DEFAULT (N'') FOR [Biografia]
GO

-- ---- dbo.Promociones ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[Promociones](
	[IdPromocion] [int] IDENTITY(1,1) NOT NULL,
	[IdServicio] [int] NULL,
	[NombrePromocion] [varchar](100) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Descripcion] [varchar](250) COLLATE Modern_Spanish_CI_AS NULL,
	[PorcentajeDescuento] [decimal](5, 2) NOT NULL,
	[FechaInicio] [date] NOT NULL,
	[FechaFin] [date] NOT NULL,
	[Activa] [bit] NOT NULL,
 CONSTRAINT [PK_Promociones] PRIMARY KEY CLUSTERED 
(
	[IdPromocion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
CREATE NONCLUSTERED INDEX [IX_Promociones_IdServicio] ON [dbo].[Promociones]
(
	[IdServicio] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
ALTER TABLE [dbo].[Promociones] ADD  CONSTRAINT [DF_Promociones_Activa]  DEFAULT ((1)) FOR [Activa]
ALTER TABLE [dbo].[Promociones]  WITH CHECK ADD  CONSTRAINT [CK_Promociones_Descuento] CHECK  (([PorcentajeDescuento]>(0) AND [PorcentajeDescuento]<=(100)))
ALTER TABLE [dbo].[Promociones] CHECK CONSTRAINT [CK_Promociones_Descuento]
ALTER TABLE [dbo].[Promociones]  WITH CHECK ADD  CONSTRAINT [CK_Promociones_Fechas] CHECK  (([FechaFin]>=[FechaInicio]))
ALTER TABLE [dbo].[Promociones] CHECK CONSTRAINT [CK_Promociones_Fechas]
GO

-- ---- dbo.Recolecciones ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[Recolecciones](
	[IdRecoleccion] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[Direccion] [varchar](250) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[FechaProgramada] [datetime] NOT NULL,
	[Estado] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Observaciones] [varchar](300) COLLATE Modern_Spanish_CI_AS NULL,
 CONSTRAINT [PK_Recolecciones] PRIMARY KEY CLUSTERED 
(
	[IdRecoleccion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
CREATE NONCLUSTERED INDEX [IX_Recolecciones_IdPedido] ON [dbo].[Recolecciones]
(
	[IdPedido] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
ALTER TABLE [dbo].[Recolecciones] ADD  CONSTRAINT [DF_Recolecciones_Estado]  DEFAULT ('Pendiente') FOR [Estado]
ALTER TABLE [dbo].[Recolecciones]  WITH CHECK ADD  CONSTRAINT [CK_Recolecciones_Estado] CHECK  (([Estado]='Cancelada' OR [Estado]='Recolectada' OR [Estado]='Programada' OR [Estado]='Pendiente'))
ALTER TABLE [dbo].[Recolecciones] CHECK CONSTRAINT [CK_Recolecciones_Estado]
GO

-- ---- dbo.Servicios ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[Servicios](
	[IdServicio] [int] IDENTITY(1,1) NOT NULL,
	[NombreServicio] [varchar](100) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Descripcion] [varchar](250) COLLATE Modern_Spanish_CI_AS NULL,
	[TipoCobro] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[PrecioBase] [decimal](10, 2) NOT NULL,
	[CantidadIncluida] [decimal](10, 2) NOT NULL,
	[PrecioAdicional] [decimal](10, 2) NULL,
	[Activo] [bit] NOT NULL,
 CONSTRAINT [PK_Servicios] PRIMARY KEY CLUSTERED 
(
	[IdServicio] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Servicios_Nombre] UNIQUE NONCLUSTERED 
(
	[NombreServicio] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
ALTER TABLE [dbo].[Servicios] ADD  CONSTRAINT [DF_Servicios_Activo]  DEFAULT ((1)) FOR [Activo]
ALTER TABLE [dbo].[Servicios]  WITH CHECK ADD  CONSTRAINT [CK_Servicios_CantidadIncluida] CHECK  (([CantidadIncluida]>(0)))
ALTER TABLE [dbo].[Servicios] CHECK CONSTRAINT [CK_Servicios_CantidadIncluida]
ALTER TABLE [dbo].[Servicios]  WITH CHECK ADD  CONSTRAINT [CK_Servicios_PrecioAdicional] CHECK  (([PrecioAdicional] IS NULL OR [PrecioAdicional]>=(0)))
ALTER TABLE [dbo].[Servicios] CHECK CONSTRAINT [CK_Servicios_PrecioAdicional]
ALTER TABLE [dbo].[Servicios]  WITH CHECK ADD  CONSTRAINT [CK_Servicios_PrecioBase] CHECK  (([PrecioBase]>=(0)))
ALTER TABLE [dbo].[Servicios] CHECK CONSTRAINT [CK_Servicios_PrecioBase]
ALTER TABLE [dbo].[Servicios]  WITH CHECK ADD  CONSTRAINT [CK_Servicios_TipoCobro] CHECK  (([TipoCobro]='Unidad' OR [TipoCobro]='Uniforme' OR [TipoCobro]='Kilogramo'))
ALTER TABLE [dbo].[Servicios] CHECK CONSTRAINT [CK_Servicios_TipoCobro]
GO

-- ---- dbo.TokensCorreo ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[TokensCorreo](
	[IdToken] [int] IDENTITY(1,1) NOT NULL,
	[IdUsuario] [int] NOT NULL,
	[Proposito] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[CodigoHash] [varbinary](32) NOT NULL,
	[EmailDestino] [varchar](150) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[CreadoEn] [datetime2](0) NOT NULL,
	[ExpiraEn] [datetime2](0) NOT NULL,
	[Intentos] [tinyint] NOT NULL,
	[UsadoEn] [datetime2](0) NULL,
 CONSTRAINT [PK_TokensCorreo] PRIMARY KEY CLUSTERED 
(
	[IdToken] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
CREATE NONCLUSTERED INDEX [IX_TokensCorreo_Limpieza] ON [dbo].[TokensCorreo]
(
	[ExpiraEn] ASC
)
INCLUDE([UsadoEn]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
SET ANSI_PADDING ON

CREATE UNIQUE NONCLUSTERED INDEX [UX_TokensCorreo_Activo] ON [dbo].[TokensCorreo]
(
	[IdUsuario] ASC,
	[Proposito] ASC
)
WHERE ([UsadoEn] IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
ALTER TABLE [dbo].[TokensCorreo] ADD  CONSTRAINT [DF_TokensCorreo_CreadoEn]  DEFAULT (sysutcdatetime()) FOR [CreadoEn]
ALTER TABLE [dbo].[TokensCorreo] ADD  CONSTRAINT [DF_TokensCorreo_Intentos]  DEFAULT ((0)) FOR [Intentos]
ALTER TABLE [dbo].[TokensCorreo]  WITH CHECK ADD  CONSTRAINT [CK_TokensCorreo_Intentos] CHECK  (([Intentos]>=(0) AND [Intentos]<=(10)))
ALTER TABLE [dbo].[TokensCorreo] CHECK CONSTRAINT [CK_TokensCorreo_Intentos]
ALTER TABLE [dbo].[TokensCorreo]  WITH CHECK ADD  CONSTRAINT [CK_TokensCorreo_Proposito] CHECK  (([Proposito]='Recuperacion' OR [Proposito]='Verificacion'))
ALTER TABLE [dbo].[TokensCorreo] CHECK CONSTRAINT [CK_TokensCorreo_Proposito]
GO

-- ---- dbo.Usuarios ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [dbo].[Usuarios](
	[IdUsuario] [int] IDENTITY(1,1) NOT NULL,
	[NombreUsuario] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Clave] [varchar](255) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[TipoUsuario] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[IdCliente] [int] NULL,
	[IdEmpleado] [int] NULL,
	[Activo] [bit] NOT NULL,
	[FechaCreacion] [datetime] NOT NULL,
	[ClaveHash] [varchar](255) COLLATE Modern_Spanish_CI_AS NULL,
	[EmailVerificado] [varchar](150) COLLATE Modern_Spanish_CI_AS NULL,
	[EmailVerificadoEn] [datetime2](0) NULL,
	[ClaveVersion] [int] NOT NULL,
	[ActivacionPendiente] [bit] NOT NULL,
 CONSTRAINT [PK_Usuarios] PRIMARY KEY CLUSTERED 
(
	[IdUsuario] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Usuarios_NombreUsuario] UNIQUE NONCLUSTERED 
(
	[NombreUsuario] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

SET ANSI_PADDING OFF
CREATE NONCLUSTERED INDEX [IX_Usuarios_IdCliente] ON [dbo].[Usuarios]
(
	[IdCliente] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_Usuarios_IdEmpleado] ON [dbo].[Usuarios]
(
	[IdEmpleado] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
ALTER TABLE [dbo].[Usuarios] ADD  CONSTRAINT [DF_Usuarios_Activo]  DEFAULT ((1)) FOR [Activo]
ALTER TABLE [dbo].[Usuarios] ADD  CONSTRAINT [DF_Usuarios_FechaCreacion]  DEFAULT (getdate()) FOR [FechaCreacion]
ALTER TABLE [dbo].[Usuarios] ADD  CONSTRAINT [DF_Usuarios_ClaveVersion]  DEFAULT ((0)) FOR [ClaveVersion]
ALTER TABLE [dbo].[Usuarios] ADD  CONSTRAINT [DF_Usuarios_ActivacionPendiente]  DEFAULT ((0)) FOR [ActivacionPendiente]
ALTER TABLE [dbo].[Usuarios]  WITH CHECK ADD  CONSTRAINT [CK_Usuarios_Referencia] CHECK  (([TipoUsuario]='Cliente' AND [IdCliente] IS NOT NULL AND [IdEmpleado] IS NULL OR ([TipoUsuario]='Administrador' OR [TipoUsuario]='Empleado') AND [IdEmpleado] IS NOT NULL AND [IdCliente] IS NULL))
ALTER TABLE [dbo].[Usuarios] CHECK CONSTRAINT [CK_Usuarios_Referencia]
ALTER TABLE [dbo].[Usuarios]  WITH CHECK ADD  CONSTRAINT [CK_Usuarios_TipoUsuario] CHECK  (([TipoUsuario]='Administrador' OR [TipoUsuario]='Empleado' OR [TipoUsuario]='Cliente'))
ALTER TABLE [dbo].[Usuarios] CHECK CONSTRAINT [CK_Usuarios_TipoUsuario]
GO

-- ##########################################################################
-- 2. DATOS
-- ##########################################################################

-- ---- dbo.Clientes: 7 fila(s) ----
SET IDENTITY_INSERT [dbo].[Clientes] ON 

INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (1007, N'DEMO-CLIENTE-1', N'Cliente Demo 1', N'Datos Ficticios', N'00000000', N'cliente.demo.1@example.test', N'Direccion ficticia del proyecto 1', CAST(N'2026-10-11T20:11:00.753' AS DateTime), 1)
INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (1008, N'DEMO-CLIENTE-2', N'Cliente Demo 2', N'Datos Ficticios', N'00000000', N'cliente.demo.2@example.test', N'Direccion ficticia del proyecto 2', CAST(N'2026-10-11T20:11:00.753' AS DateTime), 1)
INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (1009, N'DEMO-CLIENTE-3', N'Cliente Demo 3', N'Datos Ficticios', N'00000000', N'cliente.demo.3@example.test', N'Direccion ficticia del proyecto 3', CAST(N'2026-10-11T20:11:00.753' AS DateTime), 1)
INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (2001, N'DEMO-P2-C001', N'Ana', N'Vargas Mora', N'70000001', N'ana.p2@example.test', N'Turrialba centro', CAST(N'2026-10-24T08:00:00.000' AS DateTime), 1)
INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (2002, N'DEMO-P2-C002', N'Luis', N'Solano Rojas', N'70000002', N'luis.p2@example.test', N'La Suiza Turrialba', CAST(N'2026-10-24T08:05:00.000' AS DateTime), 1)
INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (2003, N'DEMO-P2-C003', N'María', N'Castro Díaz', N'70000003', N'maria.p2@example.test', N'Santa Cruz Turrialba', CAST(N'2026-10-24T08:10:00.000' AS DateTime), 1)
INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (3099, N'305430022', N'MOISES', N'AGUILAR', N'85992849', N'nuevoavatar2026@gmail.com', N'', CAST(N'2026-11-07T02:00:25.997' AS DateTime), 1)
SET IDENTITY_INSERT [dbo].[Clientes] OFF
GO

-- ---- dbo.CorreoEnvios: 5 fila(s) ----
SET IDENTITY_INSERT [dbo].[CorreoEnvios] ON 

INSERT [dbo].[CorreoEnvios] ([IdEnvio], [Tipo], [ClaveUnica], [IdPedido], [IdPago], [Destino], [Asunto], [DatosJson], [Estado], [Intentos], [ProximoIntento], [ProcesandoHasta], [CreadoEn], [EnviadoEn], [UltimoError], [TokenLease]) VALUES (27, N'PedidoCreado', N'pedido:50:confirmacion', 50, NULL, N'cliente.demo.3@example.test', N'Confirmaci?n de pedido #50', N'{"IdPedido":50,"Estado":"Pendiente","FechaPedido":"2026-11-07T18:49:17.227","Total":1500.00,"Observaciones":"","IdCliente":1009,"Nombre":"Cliente Demo 3","Apellidos":"Datos Ficticios","Email":"cliente.demo.3@example.test","Detalle":[{"IdDetalle":22,"IdServicio":4,"NombreServicio":"Lavado, secado y doblado","Cantidad":4.00,"PrecioBase":1500.00,"MontoAdicional":0.00,"Subtotal":1500.00}]}', N'Enviado', 0, CAST(N'2026-11-08T00:49:17.0000000' AS DateTime2), NULL, CAST(N'2026-11-08T00:49:17.0000000' AS DateTime2), CAST(N'2026-11-08T00:49:21.0000000' AS DateTime2), NULL, NULL)
INSERT [dbo].[CorreoEnvios] ([IdEnvio], [Tipo], [ClaveUnica], [IdPedido], [IdPago], [Destino], [Asunto], [DatosJson], [Estado], [Intentos], [ProximoIntento], [ProcesandoHasta], [CreadoEn], [EnviadoEn], [UltimoError], [TokenLease]) VALUES (28, N'PedidoEstado', N'pedido:50:estado:Pendiente:Cancelado', 50, NULL, N'cliente.demo.3@example.test', N'Estado del pedido #50: Cancelado', N'{"IdPedido":50,"EstadoAnterior":"Pendiente","EstadoNuevo":"Cancelado","Total":1500.00,"Nombre":"Cliente Demo 3","Apellidos":"Datos Ficticios","Email":"cliente.demo.3@example.test","Detalle":[{"NombreServicio":"Lavado, secado y doblado","Cantidad":4.00,"Subtotal":1500.00}]}', N'Enviado', 0, CAST(N'2026-11-08T00:51:56.0000000' AS DateTime2), NULL, CAST(N'2026-11-08T00:51:56.0000000' AS DateTime2), CAST(N'2026-11-08T00:52:00.0000000' AS DateTime2), NULL, NULL)
INSERT [dbo].[CorreoEnvios] ([IdEnvio], [Tipo], [ClaveUnica], [IdPedido], [IdPago], [Destino], [Asunto], [DatosJson], [Estado], [Intentos], [ProximoIntento], [ProcesandoHasta], [CreadoEn], [EnviadoEn], [UltimoError], [TokenLease]) VALUES (10035, N'PedidoCreado', N'pedido:1054:confirmacion', NULL, NULL, N'nuevoavatar2026@gmail.com', N'Confirmaci?n de pedido #1054', N'{"IdPedido":1054,"Estado":"Pendiente","FechaPedido":"2026-11-24T00:47:55.760","Total":7000.00,"Observaciones":"Borrar 004736","IdCliente":3099,"Nombre":"MOISES","Apellidos":"AGUILAR","Email":"nuevoavatar2026@gmail.com","Detalle":[{"IdDetalle":1026,"IdServicio":6,"NombreServicio":"Edredones demo 3","Cantidad":2.00,"PrecioBase":6000.00,"MontoAdicional":1000.00,"Subtotal":7000.00}]}', N'Enviado', 0, CAST(N'2026-11-24T06:47:56.0000000' AS DateTime2), NULL, CAST(N'2026-11-24T06:47:56.0000000' AS DateTime2), CAST(N'2026-11-24T06:48:06.0000000' AS DateTime2), NULL, NULL)
INSERT [dbo].[CorreoEnvios] ([IdEnvio], [Tipo], [ClaveUnica], [IdPedido], [IdPago], [Destino], [Asunto], [DatosJson], [Estado], [Intentos], [ProximoIntento], [ProcesandoHasta], [CreadoEn], [EnviadoEn], [UltimoError], [TokenLease]) VALUES (10036, N'PedidoCreado', N'pedido:1055:confirmacion', NULL, NULL, N'nuevoavatar2026@gmail.com', N'Confirmaci?n de pedido #1055', N'{"IdPedido":1055,"Estado":"Pendiente","FechaPedido":"2026-11-24T00:47:55.800","Total":7500.00,"Observaciones":"Linea 004736","IdCliente":3099,"Nombre":"MOISES","Apellidos":"AGUILAR","Email":"nuevoavatar2026@gmail.com","Detalle":[{"IdDetalle":1027,"IdServicio":6,"NombreServicio":"Edredones demo 3","Cantidad":1.00,"PrecioBase":6000.00,"MontoAdicional":0.00,"Subtotal":6000.00},{"IdDetalle":1028,"IdServicio":7,"NombreServicio":"Lavado de cortinas","Cantidad":2.00,"PrecioBase":1000.00,"MontoAdicional":500.00,"Subtotal":1500.00}]}', N'Enviado', 0, CAST(N'2026-11-24T06:47:56.0000000' AS DateTime2), NULL, CAST(N'2026-11-24T06:47:56.0000000' AS DateTime2), CAST(N'2026-11-24T06:48:08.0000000' AS DateTime2), NULL, NULL)
INSERT [dbo].[CorreoEnvios] ([IdEnvio], [Tipo], [ClaveUnica], [IdPedido], [IdPago], [Destino], [Asunto], [DatosJson], [Estado], [Intentos], [ProximoIntento], [ProcesandoHasta], [CreadoEn], [EnviadoEn], [UltimoError], [TokenLease]) VALUES (10037, N'PedidoCreado', N'pedido:1056:confirmacion', NULL, NULL, N'nuevoavatar2026+laf014331@gmail.com', N'Confirmaci?n de pedido #1056', N'{"IdPedido":1056,"Estado":"Pendiente","FechaPedido":"2026-11-24T01:43:31.973","Total":6000.00,"Observaciones":"guard ok 014331","IdCliente":4102,"Nombre":"Prueba","Apellidos":"Guard","Email":"nuevoavatar2026+laf014331@gmail.com","Detalle":[{"IdDetalle":1029,"IdServicio":6,"NombreServicio":"Edredones demo 3","Cantidad":1.00,"PrecioBase":6000.00,"MontoAdicional":0.00,"Subtotal":6000.00}]}', N'Enviado', 0, CAST(N'2026-11-24T07:43:32.0000000' AS DateTime2), NULL, CAST(N'2026-11-24T07:43:32.0000000' AS DateTime2), CAST(N'2026-11-24T07:43:42.0000000' AS DateTime2), NULL, NULL)
SET IDENTITY_INSERT [dbo].[CorreoEnvios] OFF
GO

-- ---- dbo.DetallePedido: 4 fila(s) ----
SET IDENTITY_INSERT [dbo].[DetallePedido] ON 

INSERT [dbo].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (22, 50, 4, CAST(4.00 AS Decimal(10, 2)), CAST(1500.00 AS Decimal(10, 2)), CAST(2250.00 AS Decimal(10, 2)), CAST(3750.00 AS Decimal(10, 2)))
INSERT [dbo].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2001, 2001, 2001, CAST(2.00 AS Decimal(10, 2)), CAST(1800.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(3600.00 AS Decimal(10, 2)))
INSERT [dbo].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2002, 2002, 2002, CAST(1.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)))
INSERT [dbo].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2003, 2003, 2003, CAST(2.00 AS Decimal(10, 2)), CAST(3000.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6000.00 AS Decimal(10, 2)))
SET IDENTITY_INSERT [dbo].[DetallePedido] OFF
GO

-- ---- dbo.Empleados: 4 fila(s) ----
SET IDENTITY_INSERT [dbo].[Empleados] ON 

INSERT [dbo].[Empleados] ([IdEmpleado], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Cargo], [FechaIngreso], [Activo]) VALUES (2001, N'DEMO-P2-E001', N'Carlos', N'Jiménez Soto', N'71000001', N'carlos.p2@example.test', N'Empleado', CAST(N'2026-10-24' AS Date), 1)
INSERT [dbo].[Empleados] ([IdEmpleado], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Cargo], [FechaIngreso], [Activo]) VALUES (2002, N'DEMO-P2-E002', N'Sofía', N'Mora López', N'71000002', N'sofia.p2@example.test', N'Empleado', CAST(N'2026-10-24' AS Date), 1)
INSERT [dbo].[Empleados] ([IdEmpleado], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Cargo], [FechaIngreso], [Activo]) VALUES (2003, N'DEMO-P2-E003', N'Daniel', N'Rojas Vega', N'71000003', N'daniel.p2@example.test', N'Administrador', CAST(N'2026-10-24' AS Date), 1)
INSERT [dbo].[Empleados] ([IdEmpleado], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Cargo], [FechaIngreso], [Activo]) VALUES (2046, N'305430021', N'Ramses', N'Monge', N'85992849', N'jm0760195@gmail.com', N'Administrador', CAST(N'2026-11-07' AS Date), 1)
SET IDENTITY_INSERT [dbo].[Empleados] OFF
GO

-- ---- dbo.Empresa: 1 fila(s) ----
SET IDENTITY_INSERT [dbo].[Empresa] ON 

INSERT [dbo].[Empresa] ([IdEmpresa], [Nombre], [Eslogan], [Descripcion], [Telefono], [Email], [Direccion], [Horario], [Facebook], [Instagram]) VALUES (1, N'LavaFácil', N'Tu ropa limpia, sin complicaciones', N'Lavandería en línea: solicita el servicio, consulta tus pedidos y recibe tu ropa lista en el local.', N'8888-8888', N'contacto@lavafacil.cr', N'San José, Costa Rica', N'Lunes a sábado, 7:00 a 18:00', N'', N'')
SET IDENTITY_INSERT [dbo].[Empresa] OFF
GO

-- ---- dbo.Inventario: 7 fila(s) ----
SET IDENTITY_INSERT [dbo].[Inventario] ON 

INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (1, N'Detergente demo', N'Datos ficticios del proyecto', CAST(10.00 AS Decimal(10, 2)), N'Litro', CAST(2.00 AS Decimal(10, 2)), CAST(N'2026-10-11T20:11:00.930' AS DateTime), 1)
INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (2, N'Suavizante demo', N'Datos ficticios del proyecto', CAST(10.00 AS Decimal(10, 2)), N'Litro', CAST(2.00 AS Decimal(10, 2)), CAST(N'2026-10-11T20:11:00.933' AS DateTime), 1)
INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (3, N'Bolsas demo 3', N'Datos ficticios del proyecto', CAST(10.00 AS Decimal(10, 2)), N'Unidad', CAST(2.00 AS Decimal(10, 2)), CAST(N'2026-10-11T20:11:00.933' AS DateTime), 1)
INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (2001, N'Detergente líquido', N'Detergente concentrado', CAST(25.00 AS Decimal(10, 2)), N'Litro', CAST(5.00 AS Decimal(10, 2)), CAST(N'2026-10-24T10:00:00.000' AS DateTime), 1)
INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (2002, N'Suavizante', N'Suavizante floral', CAST(18.00 AS Decimal(10, 2)), N'Litro', CAST(4.00 AS Decimal(10, 2)), CAST(N'2026-10-24T10:00:00.000' AS DateTime), 1)
INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (2003, N'Bolsas transparentes', N'Bolsas para entrega', CAST(150.00 AS Decimal(10, 2)), N'Unidad', CAST(30.00 AS Decimal(10, 2)), CAST(N'2026-10-24T10:00:00.000' AS DateTime), 1)
INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (3009, N'ProductoPrueba', N'Registro Prueba', CAST(50.00 AS Decimal(10, 2)), N'Unidad', CAST(5.00 AS Decimal(10, 2)), CAST(N'2026-11-25T11:26:33.640' AS DateTime), 1)
SET IDENTITY_INSERT [dbo].[Inventario] OFF
GO

-- ---- dbo.Pagos: 5 fila(s) ----
SET IDENTITY_INSERT [dbo].[Pagos] ON 

INSERT [dbo].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (2001, 2001, CAST(N'2026-10-24T09:05:00.000' AS DateTime), CAST(3600.00 AS Decimal(10, 2)), N'Efectivo', N'Pagado', N'P2-BCP-001')
INSERT [dbo].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (2002, 2002, CAST(N'2026-10-24T09:20:00.000' AS DateTime), CAST(6500.00 AS Decimal(10, 2)), N'SINPE Movil', N'Pagado', N'P2-BCP-002')
INSERT [dbo].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (2003, 2003, CAST(N'2026-10-24T09:35:00.000' AS DateTime), CAST(3000.00 AS Decimal(10, 2)), N'Efectivo', N'Pendiente', N'P2-BCP-003')
INSERT [dbo].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (2009, 2003, CAST(N'2026-11-25T11:08:38.723' AS DateTime), CAST(1500.00 AS Decimal(10, 2)), N'Efectivo', N'Pendiente', N'POSTMAN-PAGO-DEMO')
INSERT [dbo].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (2010, 2003, CAST(N'2026-11-25T11:19:54.313' AS DateTime), CAST(1500.00 AS Decimal(10, 2)), N'Efectivo', N'Pendiente', N'POSTMAN-PAGO-DEMO')
SET IDENTITY_INSERT [dbo].[Pagos] OFF
GO

-- ---- dbo.Pedidos: 8 fila(s) ----
SET IDENTITY_INSERT [dbo].[Pedidos] ON 

INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (50, 1009, CAST(N'2026-11-07T18:49:17.227' AS DateTime), NULL, N'Cancelado', CAST(3750.00 AS Decimal(10, 2)), N'')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2001, 2001, CAST(N'2026-10-24T09:00:00.000' AS DateTime), CAST(N'2026-10-26T15:00:00.000' AS DateTime), N'Pendiente', CAST(3600.00 AS Decimal(10, 2)), N'Carga BCP Proyecto 2')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2002, 2002, CAST(N'2026-10-24T09:15:00.000' AS DateTime), CAST(N'2026-10-27T16:00:00.000' AS DateTime), N'Recibido', CAST(6500.00 AS Decimal(10, 2)), N'Carga BCP Proyecto 2')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2003, 2003, CAST(N'2026-10-24T09:30:00.000' AS DateTime), CAST(N'2026-10-28T14:00:00.000' AS DateTime), N'En proceso', CAST(6000.00 AS Decimal(10, 2)), N'Carga BCP Proyecto 2')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2004, 2001, CAST(N'2026-11-25T07:48:43.563' AS DateTime), CAST(N'2026-12-01T15:00:00.000' AS DateTime), N'Recibido', CAST(3500.00 AS Decimal(10, 2)), N'Pedido temporal Postman')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2005, 2001, CAST(N'2026-11-25T07:49:17.550' AS DateTime), CAST(N'2026-12-01T15:00:00.000' AS DateTime), N'Recibido', CAST(3500.00 AS Decimal(10, 2)), N'Pedido temporal Postman')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2006, 2001, CAST(N'2026-11-25T07:49:38.930' AS DateTime), CAST(N'2026-12-01T15:00:00.000' AS DateTime), N'Recibido', CAST(3500.00 AS Decimal(10, 2)), N'Pedido temporal Postman')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2007, 2001, CAST(N'2026-11-25T07:50:01.793' AS DateTime), CAST(N'2026-12-01T15:00:00.000' AS DateTime), N'Recibido', CAST(3500.00 AS Decimal(10, 2)), N'Pedido temporal Postman')
SET IDENTITY_INSERT [dbo].[Pedidos] OFF
GO

-- ---- dbo.PerfilesApp: 1 fila(s) ----
INSERT [dbo].[PerfilesApp] ([IdUsuario], [Avatar], [Tema], [Biografia]) VALUES (1116, N'Gota', N'Bosque', N'')
GO

-- ---- dbo.Promociones: 5 fila(s) ----
SET IDENTITY_INSERT [dbo].[Promociones] ON 

INSERT [dbo].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (2, 5, N'Promocion demo 2', N'Datos ficticios del proyecto', CAST(10.00 AS Decimal(5, 2)), CAST(N'2026-10-11' AS Date), CAST(N'2026-10-31' AS Date), 1)
INSERT [dbo].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (3, 6, N'Promocion demo 3', N'Datos ficticios del proyecto', CAST(10.00 AS Decimal(5, 2)), CAST(N'2026-10-11' AS Date), CAST(N'2026-10-31' AS Date), 1)
INSERT [dbo].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (2001, 2001, N'Bienvenida', N'Descuento para primera compra', CAST(10.00 AS Decimal(5, 2)), CAST(N'2026-10-24' AS Date), CAST(N'2026-12-31' AS Date), 1)
INSERT [dbo].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (2002, 2002, N'Edredón de temporada', N'Promoción de temporada seca', CAST(15.00 AS Decimal(5, 2)), CAST(N'2026-11-01' AS Date), CAST(N'2027-01-31' AS Date), 1)
INSERT [dbo].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (2003, 2003, N'Equipos deportivos', N'Descuento para grupos deportivos', CAST(12.50 AS Decimal(5, 2)), CAST(N'2026-10-24' AS Date), CAST(N'2026-12-15' AS Date), 1)
SET IDENTITY_INSERT [dbo].[Promociones] OFF
GO

-- ---- dbo.Recolecciones: 7 fila(s) ----
SET IDENTITY_INSERT [dbo].[Recolecciones] ON 

INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2001, 2001, N'Turrialba centro', CAST(N'2026-10-24T11:00:00.000' AS DateTime), N'Programada', N'Dato de prueba Proyecto 2')
INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2002, 2002, N'La Suiza Turrialba', CAST(N'2026-10-24T11:30:00.000' AS DateTime), N'Recolectada', N'Dato de prueba Proyecto 2')
INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2003, 2003, N'Santa Cruz Turrialba', CAST(N'2026-10-24T12:00:00.000' AS DateTime), N'Cancelada', N'Dato de prueba Proyecto 2')
INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2004, 2001, N'Turrialba centro', CAST(N'2026-12-03T09:00:00.000' AS DateTime), N'Programada', N'POSTMAN-RECOLECCION-DEMO')
INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2005, 2001, N'Turrialba centro', CAST(N'2026-12-03T09:00:00.000' AS DateTime), N'Programada', N'POSTMAN-RECOLECCION-DEMO')
INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2006, 2001, N'Turrialba centro', CAST(N'2026-12-03T09:00:00.000' AS DateTime), N'Programada', N'POSTMAN-RECOLECCION-DEMO')
INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2007, 2001, N'Turrialba centro', CAST(N'2026-12-03T09:00:00.000' AS DateTime), N'Programada', N'POSTMAN-RECOLECCION-DEMO')
SET IDENTITY_INSERT [dbo].[Recolecciones] OFF
GO

-- ---- dbo.Servicios: 8 fila(s) ----
SET IDENTITY_INSERT [dbo].[Servicios] ON 

INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (4, N'Lavado, secado y doblado', N'Servicio de demostracion del proyecto', N'Unidad', CAST(1500.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(750.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (5, N'Uniformes deportivos', N'Servicio de demostracion del proyecto', N'Uniforme', CAST(2500.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(1250.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (6, N'Edredones demo 3', N'Servicio de demostracion del proyecto', N'Unidad', CAST(6000.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(1000.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (7, N'Lavado de cortinas', N'', N'Kilogramo', CAST(1000.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(500.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (2001, N'Lavado estándar', N'Lavado y secado de ropa diaria', N'Kilogramo', CAST(1800.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(900.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (2002, N'Lavado de edredón', N'Lavado especializado de edredones', N'Unidad', CAST(6500.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (2003, N'Lavado de uniformes', N'Tratamiento para uniformes deportivos', N'Uniforme', CAST(3000.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(500.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (2038, N'Servicio Postman Demo', N'Registro temporal', N'Unidad', CAST(3500.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), 1)
SET IDENTITY_INSERT [dbo].[Servicios] OFF
GO

-- ---- dbo.Usuarios: 7 fila(s) ----
--      Clave y ClaveHash se normalizan: clave de demostracion para todas las cuentas.
SET IDENTITY_INSERT [dbo].[Usuarios] ON 
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion], [ClaveHash], [EmailVerificado], [EmailVerificadoEn], [ClaveVersion], [ActivacionPendiente]) VALUES (1116, N'RENZO2024', N'REEMPLAZAR_CLAVE_6f89e4e410cd46638deebf4f158423dd', N'Administrador', NULL, 2046, 1, CAST(N'2026-11-07T01:36:19.623' AS DateTime), N'PBKDF2-SHA256$210000$BTJEQHxDKWAQ2eqn44FC2Q==$prQSmGNMgLJVSxwJOjJPdPhSYakvyVECRrIy2owKnDg=', N'jm0760195@gmail.com', CAST(N'2026-11-07T07:37:51.000' AS DateTime2), 1, 0)
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion], [ClaveHash], [EmailVerificado], [EmailVerificadoEn], [ClaveVersion], [ActivacionPendiente]) VALUES (1117, N'MOISO2002', N'REEMPLAZAR_CLAVE_5969d36da73c4c9d8219b705325c8195', N'Cliente', 3099, NULL, 0, CAST(N'2026-11-07T02:00:25.997' AS DateTime), N'PBKDF2-SHA256$210000$WYelqby3As7TCZVlYt6AHA==$9H7f796bDrqdYYiBHggT5rGXlN19f8GmaolWuCMg6As=', NULL, NULL, 1, 0)
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion], [ClaveHash], [EmailVerificado], [EmailVerificadoEn], [ClaveVersion], [ActivacionPendiente]) VALUES (2001, N'cliente_p2_01', N'REEMPLAZAR_CLAVE_68689204bf604a148860a3bcbe96a4d8', N'Cliente', 2001, NULL, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime), N'PBKDF2-SHA256$210000$KSt3vWBOkDs993eaVrPwng==$Bq9lbBTeoyCNtpnLisPMjCow4NyItaRDDHu1ycsv6CQ=', NULL, NULL, 1, 0)
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion], [ClaveHash], [EmailVerificado], [EmailVerificadoEn], [ClaveVersion], [ActivacionPendiente]) VALUES (2002, N'empleado_p2_01', N'REEMPLAZAR_CLAVE_86a9f1d5cfc24f749c1eb38ad4606ab3', N'Empleado', NULL, 2001, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime), N'PBKDF2-SHA256$210000$kGDW1N1Sxrw1uezffAIPlw==$S1GpzZh7Tk1bvKqd9S+OccXOGhL65CpfRhg2mg7N/TM=', NULL, NULL, 1, 0)
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion], [ClaveHash], [EmailVerificado], [EmailVerificadoEn], [ClaveVersion], [ActivacionPendiente]) VALUES (2003, N'admin_p2_01', N'REEMPLAZAR_CLAVE_ca3921564f8741dfa72c286a7d63e4e9', N'Administrador', NULL, 2003, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime), N'PBKDF2-SHA256$210000$1+R1g2aGWeG3oL/RdMnSAw==$InIkOaZK4nm9GXk1BRWeQ7SeP8iibQFvYUZqLWNFE0E=', NULL, NULL, 1, 0)
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion], [ClaveHash], [EmailVerificado], [EmailVerificadoEn], [ClaveVersion], [ActivacionPendiente]) VALUES (2121, N'ramses.aguilar', N'REEMPLAZAR_CLAVE_c1ad17f4ef9d4c8d8e6b457684c4b5ca', N'Administrador', NULL, 2046, 1, CAST(N'2026-11-25T00:54:44.787' AS DateTime), N'PBKDF2-SHA256$210000$jzELhI+KW2T35fihprpo2g==$uXgGwHYnL6avIFc8svqTzVx7tXM0gcAg6vDlUWhE5hs=', NULL, NULL, 1, 0)
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion], [ClaveHash], [EmailVerificado], [EmailVerificadoEn], [ClaveVersion], [ActivacionPendiente]) VALUES (2126, N'usuario_postman_demo', N'REEMPLAZAR_CLAVE_51aaf093848a49b49dd8f072df663bc4', N'Empleado', NULL, 2001, 1, CAST(N'2026-11-25T07:50:01.743' AS DateTime), N'PBKDF2-SHA256$210000$9J5c9JUqSQa8ZHcf2zI0IQ==$iVyoFWcCV6sWXroaI//TnZMHFXblPOz9eo1gWoEKpL8=', NULL, NULL, 1, 0)
SET IDENTITY_INSERT [dbo].[Usuarios] OFF
GO

-- ##########################################################################
-- 3. LLAVES FORANEAS
-- ##########################################################################
ALTER TABLE [dbo].[CorreoEnvios]  WITH CHECK ADD  CONSTRAINT [FK_CorreoEnvios_Pagos] FOREIGN KEY([IdPago])
REFERENCES [dbo].[Pagos] ([IdPago])
ALTER TABLE [dbo].[CorreoEnvios] CHECK CONSTRAINT [FK_CorreoEnvios_Pagos]
GO
ALTER TABLE [dbo].[CorreoEnvios]  WITH CHECK ADD  CONSTRAINT [FK_CorreoEnvios_Pedidos] FOREIGN KEY([IdPedido])
REFERENCES [dbo].[Pedidos] ([IdPedido])
ALTER TABLE [dbo].[CorreoEnvios] CHECK CONSTRAINT [FK_CorreoEnvios_Pedidos]
GO
ALTER TABLE [dbo].[DetallePedido]  WITH CHECK ADD  CONSTRAINT [FK_DetallePedido_Pedidos] FOREIGN KEY([IdPedido])
REFERENCES [dbo].[Pedidos] ([IdPedido])
ALTER TABLE [dbo].[DetallePedido] CHECK CONSTRAINT [FK_DetallePedido_Pedidos]
GO
ALTER TABLE [dbo].[DetallePedido]  WITH CHECK ADD  CONSTRAINT [FK_DetallePedido_Servicios] FOREIGN KEY([IdServicio])
REFERENCES [dbo].[Servicios] ([IdServicio])
ALTER TABLE [dbo].[DetallePedido] CHECK CONSTRAINT [FK_DetallePedido_Servicios]
GO
ALTER TABLE [dbo].[Pagos]  WITH CHECK ADD  CONSTRAINT [FK_Pagos_Pedidos] FOREIGN KEY([IdPedido])
REFERENCES [dbo].[Pedidos] ([IdPedido])
ALTER TABLE [dbo].[Pagos] CHECK CONSTRAINT [FK_Pagos_Pedidos]
GO
ALTER TABLE [dbo].[Pedidos]  WITH CHECK ADD  CONSTRAINT [FK_Pedidos_Clientes] FOREIGN KEY([IdCliente])
REFERENCES [dbo].[Clientes] ([IdCliente])
ALTER TABLE [dbo].[Pedidos] CHECK CONSTRAINT [FK_Pedidos_Clientes]
GO
ALTER TABLE [dbo].[PerfilesApp]  WITH CHECK ADD FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
GO
ALTER TABLE [dbo].[Promociones]  WITH CHECK ADD  CONSTRAINT [FK_Promociones_Servicios] FOREIGN KEY([IdServicio])
REFERENCES [dbo].[Servicios] ([IdServicio])
ALTER TABLE [dbo].[Promociones] CHECK CONSTRAINT [FK_Promociones_Servicios]
GO
ALTER TABLE [dbo].[Recolecciones]  WITH CHECK ADD  CONSTRAINT [FK_Recolecciones_Pedidos] FOREIGN KEY([IdPedido])
REFERENCES [dbo].[Pedidos] ([IdPedido])
ALTER TABLE [dbo].[Recolecciones] CHECK CONSTRAINT [FK_Recolecciones_Pedidos]
GO
ALTER TABLE [dbo].[TokensCorreo]  WITH CHECK ADD  CONSTRAINT [FK_TokensCorreo_Usuarios] FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
ALTER TABLE [dbo].[TokensCorreo] CHECK CONSTRAINT [FK_TokensCorreo_Usuarios]
GO
ALTER TABLE [dbo].[Usuarios]  WITH CHECK ADD  CONSTRAINT [FK_Usuarios_Clientes] FOREIGN KEY([IdCliente])
REFERENCES [dbo].[Clientes] ([IdCliente])
ALTER TABLE [dbo].[Usuarios] CHECK CONSTRAINT [FK_Usuarios_Clientes]
GO
ALTER TABLE [dbo].[Usuarios]  WITH CHECK ADD  CONSTRAINT [FK_Usuarios_Empleados] FOREIGN KEY([IdEmpleado])
REFERENCES [dbo].[Empleados] ([IdEmpleado])
ALTER TABLE [dbo].[Usuarios] CHECK CONSTRAINT [FK_Usuarios_Empleados]
GO

-- ##########################################################################
-- 6. PROCEDIMIENTOS ALMACENADOS
-- ##########################################################################

-- ---- dbo.ActualizarCliente ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ActualizarCliente]
    @IdCliente INT,
    @Cedula VARCHAR(20),
    @Nombre VARCHAR(50),
    @Apellidos VARCHAR(100),
    @Telefono VARCHAR(20),
    @Email VARCHAR(150),
    @Direccion VARCHAR(250)
AS
BEGIN

    UPDATE Clientes
    SET
        Cedula = @Cedula,
        Nombre = @Nombre,
        Apellidos = @Apellidos,
        Telefono = @Telefono,
        Email = @Email,
        Direccion = @Direccion
    WHERE IdCliente = @IdCliente;

END;

GO

-- ---- dbo.ActualizarDetallePedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ActualizarDetallePedido]
    @IdDetalle INT,
    @IdPedido INT,
    @IdServicio INT,
    @Cantidad DECIMAL(10,2),
    @PrecioBase DECIMAL(10,2),
    @MontoAdicional DECIMAL(10,2),
    @Subtotal DECIMAL(10,2)
AS
BEGIN

    UPDATE DetallePedido
    SET
        IdPedido = @IdPedido,
        IdServicio = @IdServicio,
        Cantidad = @Cantidad,
        PrecioBase = @PrecioBase,
        MontoAdicional = @MontoAdicional,
        Subtotal = @Subtotal
    WHERE IdDetalle = @IdDetalle;

END;

GO

-- ---- dbo.ActualizarEmpleado ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ActualizarEmpleado]
    @IdEmpleado INT,
    @Cedula VARCHAR(20),
    @Nombre VARCHAR(50),
    @Apellidos VARCHAR(100),
    @Telefono VARCHAR(20),
    @Email VARCHAR(150),
    @Cargo VARCHAR(30),
    @FechaIngreso DATE
AS
BEGIN

    UPDATE Empleados
    SET
        Cedula = @Cedula,
        Nombre = @Nombre,
        Apellidos = @Apellidos,
        Telefono = @Telefono,
        Email = @Email,
        Cargo = @Cargo,
        FechaIngreso = @FechaIngreso
    WHERE IdEmpleado = @IdEmpleado;

END;

GO

-- ---- dbo.ActualizarInventario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ActualizarInventario]
    @IdInventario INT,
    @NombreProducto VARCHAR(100),
    @Descripcion VARCHAR(250),
    @Cantidad DECIMAL(10,2),
    @UnidadMedida VARCHAR(20),
    @CantidadMinima DECIMAL(10,2)
AS
BEGIN

    UPDATE Inventario
    SET
        NombreProducto = @NombreProducto,
        Descripcion = @Descripcion,
        Cantidad = @Cantidad,
        UnidadMedida = @UnidadMedida,
        CantidadMinima = @CantidadMinima
    WHERE IdInventario = @IdInventario;

END;

GO

-- ---- dbo.ActualizarPago ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ActualizarPago]
    @IdPago INT,
    @IdPedido INT,
    @Monto DECIMAL(10,2),
    @MetodoPago VARCHAR(20),
    @EstadoPago VARCHAR(20),
    @Referencia VARCHAR(100)
AS
BEGIN

    UPDATE Pagos
    SET
        IdPedido = @IdPedido,
        Monto = @Monto,
        MetodoPago = @MetodoPago,
        EstadoPago = @EstadoPago,
        Referencia = @Referencia
    WHERE IdPago = @IdPago;

END;

GO

-- ---- dbo.ActualizarPedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ActualizarPedido]
    @IdPedido INT,
    @IdCliente INT,
    @FechaEntregaEstimada DATETIME,
    @Estado VARCHAR(20),
    @Total DECIMAL(10,2),
    @Observaciones VARCHAR(300)
AS
BEGIN

    UPDATE Pedidos
    SET
        IdCliente = @IdCliente,
        FechaEntregaEstimada = @FechaEntregaEstimada,
        Estado = @Estado,
        Total = @Total,
        Observaciones = @Observaciones
    WHERE IdPedido = @IdPedido;

END;

GO

-- ---- dbo.ActualizarPromocion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ActualizarPromocion]
    @IdPromocion INT,
    @IdServicio INT,
    @NombrePromocion VARCHAR(100),
    @Descripcion VARCHAR(250),
    @PorcentajeDescuento DECIMAL(5,2),
    @FechaInicio DATE,
    @FechaFin DATE
AS
BEGIN

    UPDATE Promociones
    SET
        IdServicio = @IdServicio,
        NombrePromocion = @NombrePromocion,
        Descripcion = @Descripcion,
        PorcentajeDescuento = @PorcentajeDescuento,
        FechaInicio = @FechaInicio,
        FechaFin = @FechaFin
    WHERE IdPromocion = @IdPromocion;

END;

GO

-- ---- dbo.ActualizarRecoleccion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ActualizarRecoleccion]
    @IdRecoleccion INT,
    @IdPedido INT,
    @Direccion VARCHAR(250),
    @FechaProgramada DATETIME,
    @Estado VARCHAR(20),
    @Observaciones VARCHAR(300)
AS
BEGIN

    UPDATE Recolecciones
    SET
        IdPedido = @IdPedido,
        Direccion = @Direccion,
        FechaProgramada = @FechaProgramada,
        Estado = @Estado,
        Observaciones = @Observaciones
    WHERE IdRecoleccion = @IdRecoleccion;

END;

GO

-- ---- dbo.ActualizarServicio ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ActualizarServicio]
	@IdServicio INT,
	@NombreServicio VARCHAR(100),
	@Descripcion VARCHAR(250),
    @TipoCobro VARCHAR(20),
    @PrecioBase DECIMAL(10,2),
    @CantidadIncluida DECIMAL(10,2),
    @PrecioAdicional DECIMAL(10,2)

AS
BEGIN
    UPDATE Servicios
    SET 
        NombreServicio = @NombreServicio,
        Descripcion = @Descripcion,
        TipoCobro = @TipoCobro,
        PrecioBase = @PrecioBase,
        CantidadIncluida = @CantidadIncluida,
        PrecioAdicional = @PrecioAdicional
    WHERE IdServicio = @IdServicio;
END;

GO

-- ---- dbo.ActualizarUsuario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ActualizarUsuario]
    @IdUsuario INT,
    @NombreUsuario VARCHAR(50),
    @Clave VARCHAR(255),
    @TipoUsuario VARCHAR(20),
    @IdCliente INT,
    @IdEmpleado INT
AS
BEGIN

    UPDATE Usuarios
    SET
        NombreUsuario = @NombreUsuario,
        Clave = @Clave,
        TipoUsuario = @TipoUsuario,
        IdCliente = @IdCliente,
        IdEmpleado = @IdEmpleado
    WHERE IdUsuario = @IdUsuario;

END;

GO

-- ---- dbo.app_ActualizarCliente ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_ActualizarCliente]
    @IdUsuario INT,@IdCliente INT,@Cedula VARCHAR(20),@Nombre VARCHAR(50),@Apellidos VARCHAR(100),
    @Telefono VARCHAR(20),@Email VARCHAR(150),@Direccion VARCHAR(250)=''
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF NULLIF(TRIM(@Cedula),'') IS NULL OR NULLIF(TRIM(@Nombre),'') IS NULL OR NULLIF(TRIM(@Apellidos),'') IS NULL
       OR NULLIF(TRIM(@Telefono),'') IS NULL OR NULLIF(TRIM(@Email),'') IS NULL
        THROW 50101,'Completa los datos obligatorios del cliente.',1;
    UPDATE dbo.Clientes SET Cedula=TRIM(@Cedula),Nombre=TRIM(@Nombre),Apellidos=TRIM(@Apellidos),
        Telefono=TRIM(@Telefono),Email=TRIM(@Email),Direccion=@Direccion
    WHERE IdCliente=@IdCliente;
    IF @@ROWCOUNT=0 THROW 50104,'El cliente no existe.',1;
    SELECT IdCliente,Cedula,Nombre,Apellidos,Telefono,Email,Direccion,FechaRegistro,Activo
    FROM dbo.Clientes WHERE IdCliente=@IdCliente;
END;

GO

-- ---- dbo.app_ActualizarPagoSeguro ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_ActualizarPagoSeguro] @IdUsuario INT,@IdPago INT,@IdPedido INT,@Monto DECIMAL(10,2),@MetodoPago VARCHAR(20),@EstadoPago VARCHAR(20),@Referencia VARCHAR(100)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON; EXEC dbo.app_ExigirAdministrador @IdUsuario;
 IF @EstadoPago NOT IN('Pendiente','Pagado','Anulado') OR @MetodoPago NOT IN('Efectivo','SINPE Movil') OR @Monto<=0 THROW 50101,'Los datos del pago no son v?lidos.',1;
 BEGIN TRY BEGIN TRANSACTION;
   DECLARE @Anterior VARCHAR(20),@PedidoExistente INT,@TotalPedido DECIMAL(10,2),@Email VARCHAR(150),@Json NVARCHAR(MAX);
   SELECT @Anterior=pg.EstadoPago,@PedidoExistente=pg.IdPedido,@TotalPedido=p.Total
   FROM dbo.Pagos pg WITH(UPDLOCK,HOLDLOCK) JOIN dbo.Pedidos p WITH(UPDLOCK,HOLDLOCK) ON p.IdPedido=pg.IdPedido
   WHERE pg.IdPago=@IdPago;
  IF @Anterior IS NULL THROW 50104,'El pago no existe.',1;
   IF @PedidoExistente<>@IdPedido THROW 50101,'El pago no pertenece al pedido indicado.',1;
   IF @Monto>@TotalPedido THROW 50101,'El monto del pago no puede superar el total del pedido.',1;
    IF NOT (
        (@Anterior='Pendiente' AND @EstadoPago IN('Pendiente','Pagado','Anulado'))
        OR (@Anterior='Pagado' AND @EstadoPago='Pagado')
        OR (@Anterior='Anulado' AND @EstadoPago='Anulado')
    ) THROW 50101,'La transición del estado del pago no es válida.',1;
   IF @Anterior='Anulado' AND @EstadoPago='Anulado'
   BEGIN
    COMMIT; SELECT * FROM dbo.Pagos WHERE IdPago=@IdPago; RETURN;
   END;
  UPDATE dbo.Pagos SET IdPedido=@IdPedido,Monto=@Monto,MetodoPago=@MetodoPago,EstadoPago=@EstadoPago,Referencia=@Referencia WHERE IdPago=@IdPago;
  IF @Anterior<>'Pagado' AND @EstadoPago='Pagado'
  BEGIN
   SELECT @Email=NULLIF(TRIM(c.Email),'') FROM dbo.Pedidos p JOIN dbo.Clientes c ON c.IdCliente=p.IdCliente WHERE p.IdPedido=@IdPedido;
   IF @Email IS NOT NULL
   BEGIN
    SELECT @Json=(SELECT pg.IdPago,pg.IdPedido,pg.FechaPago,pg.Monto,pg.MetodoPago,pg.EstadoPago,pg.Referencia,p.Total TotalPedido,c.IdCliente,c.Nombre,c.Apellidos,c.Email FROM dbo.Pagos pg JOIN dbo.Pedidos p ON p.IdPedido=pg.IdPedido JOIN dbo.Clientes c ON c.IdCliente=p.IdCliente WHERE pg.IdPago=@IdPago FOR JSON PATH,WITHOUT_ARRAY_WRAPPER);
    IF NOT EXISTS(SELECT 1 FROM dbo.CorreoEnvios WITH(UPDLOCK,HOLDLOCK) WHERE ClaveUnica=CONCAT('pago:',@IdPago,':comprobante')) INSERT dbo.CorreoEnvios(Tipo,ClaveUnica,IdPedido,IdPago,Destino,Asunto,DatosJson) VALUES('ComprobantePago',CONCAT('pago:',@IdPago,':comprobante'),@IdPedido,@IdPago,@Email,CONCAT('Comprobante de pago #',@IdPago),@Json);
   END;
  END;
  COMMIT; SELECT * FROM dbo.Pagos WHERE IdPago=@IdPago;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH;
END;

GO

-- ---- dbo.app_ActualizarPerfil ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_ActualizarPerfil]
    @IdUsuario INT, @Nombre VARCHAR(50), @Apellidos VARCHAR(100), @Telefono VARCHAR(20), @Email VARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    IF NULLIF(LTRIM(RTRIM(@Nombre)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@Apellidos)),'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Telefono)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@Email)),'') IS NULL
       THROW 50101, 'Completa los datos obligatorios del perfil.', 1;
    DECLARE @IdCliente INT, @IdEmpleado INT;
    SELECT @IdCliente=IdCliente,@IdEmpleado=IdEmpleado FROM dbo.Usuarios WHERE IdUsuario=@IdUsuario;
    IF @IdCliente IS NOT NULL UPDATE dbo.Clientes SET Nombre=@Nombre,Apellidos=@Apellidos,Telefono=@Telefono,Email=@Email WHERE IdCliente=@IdCliente;
    ELSE UPDATE dbo.Empleados SET Nombre=@Nombre,Apellidos=@Apellidos,Telefono=@Telefono,Email=@Email WHERE IdEmpleado=@IdEmpleado;
    EXEC dbo.app_ConsultarPerfil @IdUsuario;
END;

GO

-- ---- dbo.app_AutoRegistroCliente ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ---------------------------------------------------------------------------
-- 2. Auto-registro: toda cuenta nueva creada desde la página pública queda
--    pendiente de activar hasta confirmar el código enviado al correo.
-- ---------------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[app_AutoRegistroCliente]
    @Cedula VARCHAR(20), @Nombre VARCHAR(50), @Apellidos VARCHAR(100),
    @Telefono VARCHAR(20), @Email VARCHAR(150), @Direccion VARCHAR(250)=NULL,
    @NombreUsuario VARCHAR(50), @Hash VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF NULLIF(LTRIM(RTRIM(@Cedula)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@Nombre)),'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Apellidos)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@Telefono)),'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Email)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@NombreUsuario)),'') IS NULL
        THROW 50101,'Completa todos los datos obligatorios del cliente.',1;
    IF NULLIF(LTRIM(RTRIM(@Hash)),'') IS NULL OR LEFT(@Hash,14)<>'PBKDF2-SHA256$'
        THROW 50101,'No se pudo preparar la contraseña para guardarla.',1;
    DECLARE @IdCliente INT=NULL,@IdUsuario INT=NULL;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Guard de bootstrap: el auto-registro no puede crear el primer usuario si aún no hay administrador.
        IF NOT EXISTS(SELECT 1 FROM dbo.Usuarios WITH(TABLOCKX,HOLDLOCK))
            THROW 50102,'La creación inicial de la cuenta de administrador está pendiente. Configura primero el administrador.',1;
        -- UPDLOCK+HOLDLOCK serializa los pre-chequeos; un único mensaje genérico evita enumerar qué dato ya existe.
        IF EXISTS(SELECT 1 FROM dbo.Clientes WITH(UPDLOCK,HOLDLOCK) WHERE Cedula=TRIM(@Cedula))
            THROW 50103,'No pudimos crear la cuenta con esos datos. Si ya tienes una cuenta, inicia sesión o contacta al administrador.',1;
        IF EXISTS(SELECT 1 FROM dbo.Clientes WITH(UPDLOCK,HOLDLOCK) WHERE Email=TRIM(@Email))
            THROW 50103,'No pudimos crear la cuenta con esos datos. Si ya tienes una cuenta, inicia sesión o contacta al administrador.',1;
        IF EXISTS(SELECT 1 FROM dbo.Usuarios WITH(UPDLOCK,HOLDLOCK) WHERE NombreUsuario=TRIM(@NombreUsuario))
            THROW 50103,'No pudimos crear la cuenta con esos datos. Si ya tienes una cuenta, inicia sesión o contacta al administrador.',1;
        -- Siempre se crea un cliente nuevo; nunca se enlaza a un IdCliente existente (evita robo de cuenta).
        INSERT dbo.Clientes(Cedula,Nombre,Apellidos,Telefono,Email,Direccion,Activo)
        VALUES(TRIM(@Cedula),TRIM(@Nombre),TRIM(@Apellidos),TRIM(@Telefono),TRIM(@Email),NULLIF(TRIM(@Direccion),''),1);
        SET @IdCliente=CONVERT(INT,SCOPE_IDENTITY());
        -- Clave recibe un valor aleatorio y el hash va en ClaveHash.
        -- ActivacionPendiente=1: la cuenta existe pero no puede usar el sitio hasta verificar el correo.
        INSERT dbo.Usuarios(NombreUsuario,Clave,ClaveHash,TipoUsuario,IdCliente,Activo,ActivacionPendiente)
        VALUES(TRIM(@NombreUsuario),CONVERT(VARCHAR(255),NEWID()),@Hash,'Cliente',@IdCliente,1,1);
        SET @IdUsuario=CONVERT(INT,SCOPE_IDENTITY());
        COMMIT;
    END TRY BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH;
    SELECT @IdUsuario AS IdUsuario,@IdCliente AS IdCliente;
END;

GO

-- ---- dbo.app_Autorizar ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Complementos de Ramses para el miniaplicativo. No reemplaza SPs ni triggers existentes.
-- Se valida el estado actual de la cuenta en cada operación, no solo el rol de la cookie.
CREATE   PROCEDURE [dbo].[app_Autorizar]
    @IdUsuario INT, @SoloPersonal BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (
        SELECT 1 FROM dbo.Usuarios u
        LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
        LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
        WHERE u.IdUsuario=@IdUsuario AND u.Activo=1
          AND ((u.TipoUsuario='Cliente' AND c.Activo=1 AND @SoloPersonal=0)
          OR (u.TipoUsuario IN ('Empleado','Administrador') AND e.Activo=1))
    ) THROW 50100, 'La cuenta está inactiva o no tiene permiso para esta operación.', 1;
END;

GO

-- ---- dbo.app_BuscarPedidos ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_BuscarPedidos]
    @IdUsuario INT,@Desde DATE=NULL,@Hasta DATE=NULL,@Estado VARCHAR(20)='',@Busqueda VARCHAR(100)='',@IdServicio INT=NULL
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    IF @Desde>@Hasta THROW 50101,'La fecha inicial no puede ser posterior a la final.',1;
    DECLARE @Cliente INT=NULL;
    SELECT @Cliente=IdCliente FROM dbo.Usuarios WHERE IdUsuario=@IdUsuario AND TipoUsuario='Cliente';
    SELECT TOP (500) p.IdPedido,p.FechaPedido,p.FechaEntregaEstimada,p.Estado,p.Total,p.Observaciones,
        c.IdCliente,CONCAT(c.Nombre,' ',c.Apellidos) AS Cliente,c.Cedula,
        (SELECT COUNT(*) FROM dbo.DetallePedido d WHERE d.IdPedido=p.IdPedido) AS Servicios
    FROM dbo.Pedidos p JOIN dbo.Clientes c ON c.IdCliente=p.IdCliente
    WHERE (@Cliente IS NULL OR p.IdCliente=@Cliente)
      AND (@Desde IS NULL OR CAST(p.FechaPedido AS DATE)>=@Desde)
      AND (@Hasta IS NULL OR CAST(p.FechaPedido AS DATE)<=@Hasta)
      AND (@Estado='' OR p.Estado=@Estado)
      AND (@Busqueda='' OR CHARINDEX(@Busqueda,CONCAT(c.Nombre,' ',c.Apellidos,' ',c.Cedula,' ',p.IdPedido))>0)
      AND (@IdServicio IS NULL OR EXISTS(SELECT 1 FROM dbo.DetallePedido d WHERE d.IdPedido=p.IdPedido AND d.IdServicio=@IdServicio))
    ORDER BY p.FechaPedido DESC,p.IdPedido DESC;
END;

GO

-- ---- dbo.app_BuscarServicios ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_BuscarServicios] @IdUsuario INT,@Busqueda VARCHAR(100)='',@IncluirInactivos BIT=0
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    IF @IncluirInactivos=1 EXEC dbo.app_ExigirAdministrador @IdUsuario;
    SELECT * FROM dbo.Servicios
    WHERE (Activo=1 OR @IncluirInactivos=1)
      AND (@Busqueda='' OR CHARINDEX(@Busqueda,NombreServicio)>0 OR CHARINDEX(@Busqueda,COALESCE(Descripcion,''))>0)
    ORDER BY NombreServicio;
END;

GO

-- ---- dbo.app_CambiarEstadoCliente ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_CambiarEstadoCliente] @IdUsuario INT,@IdCliente INT,@Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    BEGIN TRANSACTION;
    UPDATE dbo.Clientes SET Activo=@Activo WHERE IdCliente=@IdCliente;
    IF @@ROWCOUNT=0
    BEGIN
        ROLLBACK;
        THROW 50104,'El cliente no existe.',1;
    END;
    -- Una cuenta de cliente no puede quedar activa si su perfil fue desactivado.
    IF @Activo=0 UPDATE dbo.Usuarios SET Activo=0 WHERE IdCliente=@IdCliente;
    COMMIT;
    SELECT @IdCliente AS IdCliente,@Activo AS Activo;
END;

GO

-- ---- dbo.app_CambiarEstadoEmpleado ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_CambiarEstadoEmpleado] @IdUsuario INT,@IdEmpleado INT,@Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF @Activo=0 AND @IdEmpleado=(SELECT IdEmpleado FROM dbo.Usuarios WHERE IdUsuario=@IdUsuario)
        THROW 50101,'No puedes desactivar el empleado de tu propia cuenta.',1;
    IF @Activo=0 AND EXISTS(SELECT 1 FROM dbo.Empleados WHERE IdEmpleado=@IdEmpleado AND Cargo='Administrador' AND Activo=1)
       AND NOT EXISTS(SELECT 1 FROM dbo.Empleados WHERE Cargo='Administrador' AND Activo=1 AND IdEmpleado<>@IdEmpleado)
        THROW 50101,'Debe quedar al menos un empleado administrador activo.',1;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE dbo.Empleados SET Activo=@Activo WHERE IdEmpleado=@IdEmpleado;
        IF @@ROWCOUNT=0
        BEGIN
            ROLLBACK;
            THROW 50104,'El empleado no existe.',1;
        END;
        -- Una cuenta de acceso no puede quedar activa si su empleado fue desactivado.
        IF @Activo=0 UPDATE dbo.Usuarios SET Activo=0 WHERE IdEmpleado=@IdEmpleado;
        COMMIT;
        SELECT @IdEmpleado AS IdEmpleado,@Activo AS Activo;
    END TRY BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK; THROW;
    END CATCH;
END;

GO

-- ---- dbo.app_CambiarEstadoInventario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_CambiarEstadoInventario] @IdUsuario INT,@IdInventario INT,@Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    UPDATE dbo.Inventario SET Activo=@Activo,FechaActualizacion=GETDATE() WHERE IdInventario=@IdInventario;
    IF @@ROWCOUNT=0 THROW 50104,'El producto no existe.',1;
    SELECT @IdInventario AS IdInventario,@Activo AS Activo;
END;

GO

-- ---- dbo.app_CambiarEstadoPedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_CambiarEstadoPedido] @IdUsuario INT,@IdPedido INT,@Estado VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF @Estado NOT IN ('Pendiente','Recibido','En proceso','Listo','Entregado','Cancelado')
        THROW 50101,'Estado de pedido inv?lido.',1;

    DECLARE @Anterior VARCHAR(20),@Total DECIMAL(10,2),@IdCliente INT,
            @Nombre VARCHAR(50),@Apellidos VARCHAR(100),@Email VARCHAR(150),
            @Clave VARCHAR(180),@Json NVARCHAR(MAX);
    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT @Anterior=p.Estado,@Total=p.Total,@IdCliente=p.IdCliente,
               @Nombre=c.Nombre,@Apellidos=c.Apellidos,@Email=NULLIF(TRIM(c.Email),'')
        FROM dbo.Pedidos p WITH(UPDLOCK,HOLDLOCK)
        JOIN dbo.Clientes c ON c.IdCliente=p.IdCliente
        WHERE p.IdPedido=@IdPedido;
        IF @Anterior IS NULL THROW 50104,'El pedido no existe.',1;

        IF @Anterior=@Estado
        BEGIN
            COMMIT;
            SELECT @IdPedido AS IdPedido,@Estado AS Estado;
            RETURN;
        END;
        IF @Anterior IN ('Entregado','Cancelado')
            THROW 50101,'El estado actual del pedido es terminal.',1;
        IF NOT ((@Anterior='Pendiente' AND @Estado IN ('Recibido','Cancelado'))
             OR (@Anterior='Recibido' AND @Estado IN ('En proceso','Cancelado'))
             OR (@Anterior='En proceso' AND @Estado IN ('Listo','Cancelado'))
             OR (@Anterior='Listo' AND @Estado IN ('Entregado','Cancelado')))
            THROW 50101,'La transici?n de estado del pedido no es v?lida.',1;

        UPDATE dbo.Pedidos SET Estado=@Estado WHERE IdPedido=@IdPedido;
        IF @Email IS NOT NULL
        BEGIN
            SET @Clave=CONCAT('pedido:',@IdPedido,':estado:',@Anterior,':',@Estado);
            SET @Json=(SELECT @IdPedido AS IdPedido,@Anterior AS EstadoAnterior,@Estado AS EstadoNuevo,
                              @Total AS Total,@Nombre AS Nombre,@Apellidos AS Apellidos,@Email AS Email,
                              JSON_QUERY((SELECT s.NombreServicio,d.Cantidad,d.Subtotal
                                          FROM dbo.DetallePedido d JOIN dbo.Servicios s ON s.IdServicio=d.IdServicio
                                          WHERE d.IdPedido=@IdPedido ORDER BY d.IdDetalle FOR JSON PATH)) AS Detalle
                       FOR JSON PATH,WITHOUT_ARRAY_WRAPPER);
            IF NOT EXISTS(SELECT 1 FROM dbo.CorreoEnvios WITH(UPDLOCK,HOLDLOCK) WHERE ClaveUnica=@Clave)
                INSERT dbo.CorreoEnvios(Tipo,ClaveUnica,IdPedido,Destino,Asunto,DatosJson)
                VALUES('PedidoEstado',@Clave,@IdPedido,@Email,CONCAT('Estado del pedido #',@IdPedido,': ',@Estado),@Json);
        END;
        COMMIT;
        SELECT @IdPedido AS IdPedido,@Estado AS Estado;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH;
END;

GO

-- ---- dbo.app_CambiarEstadoPromocion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_CambiarEstadoPromocion] @IdUsuario INT,@IdPromocion INT,@Activa BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    UPDATE dbo.Promociones SET Activa=@Activa WHERE IdPromocion=@IdPromocion;
    IF @@ROWCOUNT=0 THROW 50104,'La promoción no existe.',1;
    SELECT @IdPromocion AS IdPromocion,@Activa AS Activa;
END;

GO

-- ---- dbo.app_CambiarEstadoRecoleccion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_CambiarEstadoRecoleccion] @IdUsuario INT,@IdRecoleccion INT,@Estado VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF @Estado NOT IN ('Pendiente','Programada','Recolectada','Cancelada')
        THROW 50101,'El estado de la recolección no es válido.',1;
    UPDATE dbo.Recolecciones SET Estado=@Estado WHERE IdRecoleccion=@IdRecoleccion;
    IF @@ROWCOUNT=0 THROW 50104,'La recolección no existe.',1;
    SELECT @IdRecoleccion AS IdRecoleccion,@Estado AS Estado;
END;

GO

-- ---- dbo.app_CambiarEstadoUsuario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ---------------------------------------------------------------------------
-- 6. Activar/desactivar usuario: al activar también se quita la exigencia de
--    verificación (permite que un administrador habilite la cuenta si el
--    correo falla o el cliente no puede recibir el código).
-- ---------------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[app_CambiarEstadoUsuario] @IdUsuario INT,@IdUsuarioObjetivo INT,@Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_ExigirAdministrador @IdUsuario;
    if @IdUsuarioObjetivo=@IdUsuario AND @Activo=0
        THROW 50101,'No puedes desactivar tu propia cuenta.',1;
    IF @Activo=0 AND NOT EXISTS(SELECT 1 FROM dbo.Usuarios WHERE TipoUsuario='Administrador' AND Activo=1 AND IdUsuario<>@IdUsuarioObjetivo)
        THROW 50101,'Debe quedar al menos un administrador activo.',1;
    UPDATE dbo.Usuarios SET Activo=@Activo,
        ActivacionPendiente=CASE WHEN @Activo=1 THEN 0 ELSE ActivacionPendiente END
    WHERE IdUsuario=@IdUsuarioObjetivo;
    IF @@ROWCOUNT=0 THROW 50104,'La cuenta no existe.',1;
    SELECT @IdUsuarioObjetivo AS IdUsuario,@Activo AS Activo;
END;

GO

-- ---- dbo.app_ConfirmarCorreo ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ---------------------------------------------------------------------------
-- 3. Confirmar correo: además de marcar el correo, levanta la activación.
-- ---------------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[app_ConfirmarCorreo]
    @IdUsuario INT,@CodigoHash VARBINARY(32)
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    IF @CodigoHash IS NULL OR DATALENGTH(@CodigoHash)<>32
        THROW 50110,'Los datos del código de correo no son válidos.',1;
    DECLARE @IdToken INT=NULL,@HashGuardado VARBINARY(32)=NULL,@ExpiraEn DATETIME2(0)=NULL,
        @Intentos TINYINT=0,@EmailDestino VARCHAR(150)=NULL,@EmailActual VARCHAR(150)=NULL;
    DECLARE @Ahora DATETIME2(0)=SYSUTCDATETIME();
    DECLARE @MensajeCodigo NVARCHAR(2048)=N'El código no es válido o ya venció. Solicita uno nuevo.';
    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT TOP (1) @IdToken=t.IdToken,@HashGuardado=t.CodigoHash,@ExpiraEn=t.ExpiraEn,
            @Intentos=t.Intentos,@EmailDestino=t.EmailDestino
        FROM dbo.TokensCorreo t WITH(UPDLOCK,HOLDLOCK)
        WHERE t.IdUsuario=@IdUsuario AND t.Proposito='Verificacion' AND t.UsadoEn IS NULL
        ORDER BY t.IdToken DESC;
        IF @IdToken IS NULL
        BEGIN
            ROLLBACK;
            THROW 50114,@MensajeCodigo,1;
        END;
        IF @ExpiraEn<=@Ahora
        BEGIN
            -- Un código vencido se quema y obliga a solicitar uno nuevo.
            UPDATE dbo.TokensCorreo SET UsadoEn=@Ahora WHERE IdToken=@IdToken;
            COMMIT;
            THROW 50114,@MensajeCodigo,1;
        END;
        IF @Intentos>=5
        BEGIN
            UPDATE dbo.TokensCorreo SET UsadoEn=@Ahora WHERE IdToken=@IdToken;
            COMMIT;
            THROW 50115,N'Agotaste los intentos de este código. Solicita uno nuevo.',1;
        END;
        SELECT @EmailActual=COALESCE(c.Email,e.Email)
        FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
        LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
        WHERE u.IdUsuario=@IdUsuario;
        IF @EmailActual IS NULL OR @EmailActual<>@EmailDestino
        BEGIN
            UPDATE dbo.TokensCorreo SET UsadoEn=@Ahora WHERE IdToken=@IdToken;
            COMMIT;
            THROW 50116,N'El correo de la cuenta cambió. Solicita un nuevo código.',1;
        END;
        IF @HashGuardado<>@CodigoHash
        BEGIN
            DECLARE @NuevosIntentos TINYINT=CONVERT(TINYINT,@Intentos+1);
            IF @NuevosIntentos>=5
                UPDATE dbo.TokensCorreo SET Intentos=@NuevosIntentos,UsadoEn=@Ahora WHERE IdToken=@IdToken;
            ELSE
                UPDATE dbo.TokensCorreo SET Intentos=@NuevosIntentos WHERE IdToken=@IdToken;
            -- COMMIT explícito antes del THROW: el contador de intentos no debe revertirse.
            COMMIT;
            DECLARE @Restantes INT=CASE WHEN @NuevosIntentos>=5 THEN 0 ELSE 5-CONVERT(INT,@NuevosIntentos) END;
            DECLARE @MensajeIncorrecto NVARCHAR(2048)=N'Código incorrecto. Te quedan '+CONVERT(NVARCHAR(10),@Restantes)+N' intentos.';
            THROW 50113,@MensajeIncorrecto,1;
        END;
        UPDATE dbo.Usuarios SET EmailVerificado=@EmailDestino,EmailVerificadoEn=@Ahora,ActivacionPendiente=0
        WHERE IdUsuario=@IdUsuario;
        UPDATE dbo.TokensCorreo SET UsadoEn=@Ahora WHERE IdToken=@IdToken;
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH;
    SELECT CONVERT(BIT,1) AS Verificado,@EmailDestino AS EmailVerificado,@Ahora AS VerificadoEn;
END;

GO

-- ---- dbo.app_ConsultarClientes ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_ConsultarClientes] @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario, 1;
    SELECT IdCliente, Cedula, Nombre, Apellidos, Telefono, Email, Direccion, FechaRegistro, Activo
    FROM dbo.Clientes ORDER BY FechaRegistro DESC, IdCliente DESC;
END;

GO

-- ---- dbo.app_ConsultarEmpleados ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Empleados
CREATE   PROCEDURE [dbo].[app_ConsultarEmpleados]
    @IdUsuario INT,@Busqueda VARCHAR(100)='',@IncluirInactivos BIT=0
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    SELECT e.IdEmpleado,e.Cedula,e.Nombre,e.Apellidos,e.Telefono,e.Email,e.Cargo,e.FechaIngreso,e.Activo,
        (SELECT COUNT(*) FROM dbo.Usuarios u WHERE u.IdEmpleado=e.IdEmpleado) AS Cuentas
    FROM dbo.Empleados e
    WHERE (e.Activo=1 OR @IncluirInactivos=1)
      AND (@Busqueda='' OR CHARINDEX(@Busqueda,CONCAT(e.Nombre,' ',e.Apellidos,' ',e.Cedula,' ',e.Email,' ',e.Cargo))>0)
    ORDER BY e.Nombre,e.Apellidos;
END;

GO

-- ---- dbo.app_ConsultarInventario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Inventario
CREATE   PROCEDURE [dbo].[app_ConsultarInventario]
    @IdUsuario INT,@Busqueda VARCHAR(100)='',@SoloBajoMinimo BIT=0
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    SELECT IdInventario,NombreProducto,Descripcion,Cantidad,UnidadMedida,CantidadMinima,FechaActualizacion,Activo
    FROM dbo.Inventario
    WHERE (@Busqueda='' OR CHARINDEX(@Busqueda,CONCAT(NombreProducto,' ',COALESCE(Descripcion,'')))>0)
      AND (@SoloBajoMinimo=0 OR (Activo=1 AND Cantidad<=CantidadMinima))
    ORDER BY NombreProducto;
END;

GO

-- ---- dbo.app_ConsultarPagos ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Pagos
CREATE   PROCEDURE [dbo].[app_ConsultarPagos]
    @IdUsuario INT,@IdPedido INT=NULL,@Estado VARCHAR(20)='',@Busqueda VARCHAR(100)=''
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    DECLARE @Cliente INT=NULL;
    SELECT @Cliente=IdCliente FROM dbo.Usuarios WHERE IdUsuario=@IdUsuario AND TipoUsuario='Cliente';
    SELECT pg.IdPago,pg.IdPedido,pg.FechaPago,pg.Monto,pg.MetodoPago,pg.EstadoPago,pg.Referencia,
        p.Total AS TotalPedido,p.Estado AS EstadoPedido,
        CONCAT(c.Nombre,' ',c.Apellidos) AS Cliente,c.Email
    FROM dbo.Pagos pg JOIN dbo.Pedidos p ON p.IdPedido=pg.IdPedido JOIN dbo.Clientes c ON c.IdCliente=p.IdCliente
    WHERE (@Cliente IS NULL OR p.IdCliente=@Cliente)
      AND (@IdPedido IS NULL OR pg.IdPedido=@IdPedido)
      AND (@Estado='' OR pg.EstadoPago=@Estado)
      AND (@Busqueda='' OR CHARINDEX(@Busqueda,CONCAT(pg.IdPago,pg.IdPedido,c.Nombre,' ',c.Apellidos,' ',ISNULL(pg.Referencia,'')))>0)
    ORDER BY pg.FechaPago DESC,pg.IdPago DESC;
END;

GO

-- ---- dbo.app_ConsultarPerfil ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_ConsultarPerfil] @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    SELECT u.NombreUsuario,u.TipoUsuario,COALESCE(c.Nombre,e.Nombre) AS Nombre,
      COALESCE(c.Apellidos,e.Apellidos) AS Apellidos,COALESCE(c.Cedula,e.Cedula) AS Cedula,
      COALESCE(c.Telefono,e.Telefono) AS Telefono,COALESCE(c.Email,e.Email) AS Email
    FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
      LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado WHERE u.IdUsuario=@IdUsuario;
END;

GO

-- ---- dbo.app_ConsultarPromociones ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Promociones
CREATE   PROCEDURE [dbo].[app_ConsultarPromociones]
    @IdUsuario INT,@Busqueda VARCHAR(100)='',@IncluirInactivas BIT=0
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    SELECT pr.IdPromocion,pr.IdServicio,ISNULL(s.NombreServicio,'') AS Servicio,pr.NombrePromocion,pr.Descripcion,
        pr.PorcentajeDescuento,pr.FechaInicio,pr.FechaFin,pr.Activa
    FROM dbo.Promociones pr LEFT JOIN dbo.Servicios s ON s.IdServicio=pr.IdServicio
    WHERE (pr.Activa=1 OR @IncluirInactivas=1)
      AND (@Busqueda='' OR CHARINDEX(@Busqueda,pr.NombrePromocion)>0)
    ORDER BY pr.FechaInicio DESC,pr.IdPromocion DESC;
END;

GO

-- ---- dbo.app_ConsultarRecolecciones ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Recolecciones
CREATE   PROCEDURE [dbo].[app_ConsultarRecolecciones]
    @IdUsuario INT,@Busqueda VARCHAR(100)='',@Estado VARCHAR(20)=''
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    SELECT r.IdRecoleccion,r.IdPedido,r.Direccion,r.FechaProgramada,r.Estado,r.Observaciones,
        CONCAT(c.Nombre,' ',c.Apellidos) AS Cliente,c.Telefono
    FROM dbo.Recolecciones r JOIN dbo.Pedidos p ON p.IdPedido=r.IdPedido JOIN dbo.Clientes c ON c.IdCliente=p.IdCliente
    WHERE (@Busqueda='' OR CHARINDEX(@Busqueda,CONCAT(r.IdRecoleccion,r.IdPedido,c.Nombre,' ',c.Apellidos,' ',r.Direccion))>0)
      AND (@Estado='' OR r.Estado=@Estado)
    ORDER BY r.FechaProgramada DESC,r.IdRecoleccion DESC;
END;

GO

-- ---- dbo.app_ConsultarServicios ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_ConsultarServicios] @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    SELECT IdServicio, NombreServicio, Descripcion, TipoCobro, PrecioBase,
      CantidadIncluida, PrecioAdicional, Activo
    FROM dbo.Servicios WHERE Activo=1 ORDER BY NombreServicio;
END;

GO

-- ---- dbo.app_ConsultarUsuarios ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ---------------------------------------------------------------------------
-- 7. Consulta de usuarios: el mantenimiento muestra la activación pendiente.
-- ---------------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[app_ConsultarUsuarios]
    @IdUsuario INT,@Busqueda VARCHAR(100)='',@IncluirInactivos BIT=1
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_ExigirAdministrador @IdUsuario;
    SELECT u.IdUsuario,u.NombreUsuario,u.TipoUsuario,u.Activo,u.FechaCreacion,u.IdCliente,u.IdEmpleado,
        COALESCE(c.Nombre,e.Nombre) AS Nombre,COALESCE(c.Apellidos,e.Apellidos) AS Apellidos,
        CASE WHEN u.EmailVerificado IS NULL THEN 0 ELSE 1 END AS CorreoVerificado,
        ISNULL(u.ActivacionPendiente,0) AS ActivacionPendiente
    FROM dbo.Usuarios u
    LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
    LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
    WHERE (u.Activo=1 OR @IncluirInactivos=1)
      AND (@Busqueda='' OR CHARINDEX(@Busqueda,CONCAT(u.NombreUsuario,' ',u.TipoUsuario,' ',
            COALESCE(c.Nombre,e.Nombre),' ',COALESCE(c.Apellidos,e.Apellidos)))>0)
    ORDER BY u.TipoUsuario,u.NombreUsuario;
END;

GO

-- ---- dbo.app_CorreoEstado ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ---------------------------------------------------------------------------
-- 4. Estado de correo: expone ActivacionPendiente para que la app bloquee
--    el acceso hasta que el cliente autoregistrado verifique su correo.
-- ---------------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[app_CorreoEstado] @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    DECLARE @Email VARCHAR(150)=NULL,@Verificado BIT=0,@VerificadoEn DATETIME2(0)=NULL,@ActivacionPendiente BIT=0;
    SELECT @Email=COALESCE(c.Email,e.Email),
        @Verificado=CONVERT(BIT,CASE WHEN u.EmailVerificado IS NOT NULL AND u.EmailVerificado=COALESCE(c.Email,e.Email) THEN 1 ELSE 0 END),
        @VerificadoEn=u.EmailVerificadoEn,
        @ActivacionPendiente=ISNULL(u.ActivacionPendiente,0)
    FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
    LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
    WHERE u.IdUsuario=@IdUsuario;
    DECLARE @TienePendiente BIT=0,@ExpiraEn DATETIME2(0)=NULL,@IntentosRestantes TINYINT=0;
    SELECT TOP (1) @ExpiraEn=t.ExpiraEn,
        @IntentosRestantes=CONVERT(TINYINT,CASE WHEN t.Intentos>=5 THEN 0 ELSE 5-CONVERT(INT,t.Intentos) END)
    FROM dbo.TokensCorreo t
    WHERE t.IdUsuario=@IdUsuario AND t.Proposito='Verificacion' AND t.UsadoEn IS NULL
    ORDER BY t.IdToken DESC;
    IF @ExpiraEn IS NOT NULL SET @TienePendiente=1;
    DECLARE @UltimoEnvio DATETIME2(0)=NULL;
    SELECT @UltimoEnvio=MAX(t.CreadoEn) FROM dbo.TokensCorreo t
    WHERE t.IdUsuario=@IdUsuario AND t.Proposito='Verificacion';
    DECLARE @SegundosEspera INT=0;
    IF @UltimoEnvio IS NOT NULL SET @SegundosEspera=60-DATEDIFF(SECOND,@UltimoEnvio,SYSUTCDATETIME());
    IF @SegundosEspera<0 SET @SegundosEspera=0;
    IF @SegundosEspera>60 SET @SegundosEspera=60;
    SELECT @Email AS Email,@Verificado AS Verificado,@VerificadoEn AS VerificadoEn,
        @TienePendiente AS TienePendiente,@ExpiraEn AS ExpiraEn,
        @SegundosEspera AS SegundosEspera,@IntentosRestantes AS IntentosRestantes,
        @ActivacionPendiente AS ActivacionPendiente;
END;

GO

-- ---- dbo.app_CrearAdministradorInicial ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_CrearAdministradorInicial]
    @Cedula VARCHAR(20),@Nombre VARCHAR(50),@Apellidos VARCHAR(100),@Telefono VARCHAR(20),
    @Email VARCHAR(150),@NombreUsuario VARCHAR(50),@Clave VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF NULLIF(LTRIM(RTRIM(@Cedula)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@Nombre)),'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Apellidos)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@Telefono)),'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Email)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@NombreUsuario)),'') IS NULL
       OR DATALENGTH(@Clave)<8
       THROW 50101,'Completa los datos y usa una contraseña de al menos 8 caracteres.',1;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF EXISTS(SELECT 1 FROM dbo.Usuarios WITH(TABLOCKX,HOLDLOCK))
            THROW 50102,'Ya existen cuentas. La creación inicial ya no está disponible.',1;
        INSERT dbo.Empleados(Cedula,Nombre,Apellidos,Telefono,Email,Cargo,FechaIngreso)
        VALUES(@Cedula,@Nombre,@Apellidos,@Telefono,@Email,'Administrador',CONVERT(DATE,GETDATE()));
        DECLARE @IdEmpleado INT=SCOPE_IDENTITY();
        INSERT dbo.Usuarios(NombreUsuario,Clave,TipoUsuario,IdEmpleado)
        VALUES(@NombreUsuario,@Clave,'Administrador',@IdEmpleado);
        DECLARE @IdUsuario INT=SCOPE_IDENTITY();
        COMMIT TRANSACTION;
        SELECT @IdUsuario AS IdUsuario;
    END TRY BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

-- ---- dbo.app_CrearCuentaCliente ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_CrearCuentaCliente] @IdUsuario INT,@IdCliente INT,@NombreUsuario VARCHAR(50),@Hash VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_ExigirAdministrador @IdUsuario;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF NOT EXISTS(SELECT 1 FROM dbo.Clientes WITH(UPDLOCK,HOLDLOCK) WHERE IdCliente=@IdCliente AND Activo=1)
            THROW 50101,'El cliente no existe o está inactivo.',1;
        IF EXISTS(SELECT 1 FROM dbo.Usuarios WITH(UPDLOCK,HOLDLOCK) WHERE IdCliente=@IdCliente)
            THROW 50101,'Este cliente ya tiene una cuenta.',1;
        INSERT dbo.Usuarios(NombreUsuario,Clave,ClaveHash,TipoUsuario,IdCliente)
        VALUES(@NombreUsuario,CONVERT(VARCHAR(255),NEWID()),@Hash,'Cliente',@IdCliente);
        DECLARE @Creado INT=CONVERT(INT,SCOPE_IDENTITY());
        COMMIT;
        SELECT @Creado AS IdUsuario;
    END TRY BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH;
END;

GO

-- ---- dbo.app_CrearPedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_CrearPedido] @IdUsuario INT,@IdCliente INT=NULL,@Observaciones VARCHAR(300)='',@Lineas NVARCHAR(MAX)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON; EXEC dbo.app_Autorizar @IdUsuario;
 IF EXISTS(SELECT 1 FROM dbo.Usuarios WHERE IdUsuario=@IdUsuario AND TipoUsuario='Cliente') SELECT @IdCliente=IdCliente FROM dbo.Usuarios WHERE IdUsuario=@IdUsuario;
 IF NOT EXISTS(SELECT 1 FROM dbo.Clientes WHERE IdCliente=@IdCliente AND Activo=1) THROW 50101,'Selecciona un cliente activo.',1;
 IF ISJSON(@Lineas)<>1 THROW 50101,'El detalle del pedido no es v?lido.',1;
 DECLARE @Detalle TABLE(IdServicio INT PRIMARY KEY,Cantidad DECIMAL(10,2));
 IF EXISTS(SELECT IdServicio FROM OPENJSON(@Lineas) WITH(IdServicio INT '$.serviceId') GROUP BY IdServicio HAVING COUNT(*)>1) THROW 50101,'Cada servicio debe aparecer una sola vez.',1;
 INSERT @Detalle SELECT IdServicio,Cantidad FROM OPENJSON(@Lineas) WITH(IdServicio INT '$.serviceId',Cantidad DECIMAL(10,2) '$.quantity');
 IF (SELECT COUNT(*) FROM @Detalle) NOT BETWEEN 1 AND 30 OR EXISTS(SELECT 1 FROM @Detalle WHERE Cantidad IS NULL OR Cantidad<=0 OR Cantidad>10000) THROW 50101,'Agrega de 1 a 30 servicios con cantidades positivas.',1;
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @Tarifas TABLE(IdServicio INT PRIMARY KEY,Cantidad DECIMAL(10,2),Base DECIMAL(10,2),Adicional DECIMAL(18,2));
  INSERT @Tarifas SELECT d.IdServicio,d.Cantidad,s.PrecioBase,CASE WHEN d.Cantidad>s.CantidadIncluida THEN(d.Cantidad-s.CantidadIncluida)*COALESCE(s.PrecioAdicional,0) ELSE 0 END FROM @Detalle d JOIN dbo.Servicios s WITH(UPDLOCK,HOLDLOCK) ON s.IdServicio=d.IdServicio AND s.Activo=1;
  IF (SELECT COUNT(*) FROM @Tarifas)<>(SELECT COUNT(*) FROM @Detalle) THROW 50101,'Uno de los servicios no existe o est? inactivo.',1;
  IF EXISTS(SELECT 1 FROM @Detalle d JOIN dbo.Servicios s ON s.IdServicio=d.IdServicio WHERE s.TipoCobro<>'Kilogramo' AND d.Cantidad<>FLOOR(d.Cantidad)) THROW 50101,'Las cantidades deben ser enteras.',1;
  INSERT dbo.Pedidos(IdCliente,Estado,Total,Observaciones) VALUES(@IdCliente,'Pendiente',0,@Observaciones);
   DECLARE @IdPedido INT=CONVERT(INT,SCOPE_IDENTITY()),@Email VARCHAR(150),@Json NVARCHAR(MAX);
   INSERT dbo.DetallePedido(IdPedido,IdServicio,Cantidad,PrecioBase,MontoAdicional,Subtotal) SELECT @IdPedido,IdServicio,Cantidad,Base,Adicional,Base+Adicional FROM @Tarifas;
   UPDATE dbo.Pedidos SET Total=COALESCE((SELECT SUM(Subtotal) FROM dbo.DetallePedido WHERE IdPedido=@IdPedido),0) WHERE IdPedido=@IdPedido;
  SELECT @Email=NULLIF(TRIM(Email),'') FROM dbo.Clientes WHERE IdCliente=@IdCliente;
  IF @Email IS NOT NULL
  BEGIN
   SELECT @Json=(SELECT p.IdPedido,p.Estado,p.FechaPedido,p.Total,p.Observaciones,c.IdCliente,c.Nombre,c.Apellidos,c.Email,JSON_QUERY((SELECT d.IdDetalle,d.IdServicio,s.NombreServicio,d.Cantidad,d.PrecioBase,d.MontoAdicional,d.Subtotal FROM dbo.DetallePedido d JOIN dbo.Servicios s ON s.IdServicio=d.IdServicio WHERE d.IdPedido=p.IdPedido ORDER BY d.IdDetalle FOR JSON PATH)) Detalle FROM dbo.Pedidos p JOIN dbo.Clientes c ON c.IdCliente=p.IdCliente WHERE p.IdPedido=@IdPedido FOR JSON PATH,WITHOUT_ARRAY_WRAPPER);
   IF NOT EXISTS(SELECT 1 FROM dbo.CorreoEnvios WITH(UPDLOCK,HOLDLOCK) WHERE ClaveUnica=CONCAT('pedido:',@IdPedido,':confirmacion')) INSERT dbo.CorreoEnvios(Tipo,ClaveUnica,IdPedido,Destino,Asunto,DatosJson) VALUES('PedidoCreado',CONCAT('pedido:',@IdPedido,':confirmacion'),@IdPedido,@Email,CONCAT('Confirmaci?n de pedido #',@IdPedido),@Json);
  END;
  COMMIT; SELECT IdPedido,Total,Estado FROM dbo.Pedidos WHERE IdPedido=@IdPedido;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH;
END;

GO

-- ---- dbo.app_CrearTokenCorreo ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_CrearTokenCorreo]
    @IdUsuario INT,@Proposito VARCHAR(20),@CodigoHash VARBINARY(32),@MinutosValidez INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    IF @Proposito IS NULL OR @Proposito NOT IN ('Verificacion','Recuperacion')
       OR @CodigoHash IS NULL OR DATALENGTH(@CodigoHash)<>32
       OR @MinutosValidez IS NULL OR @MinutosValidez NOT BETWEEN 1 AND 60
        THROW 50110,'Los datos del código de correo no son válidos.',1;
    DECLARE @Email VARCHAR(150)=NULL;
    SELECT @Email=COALESCE(c.Email,e.Email)
    FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
    LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
    WHERE u.IdUsuario=@IdUsuario;
    IF @Email IS NULL
        THROW 50111,'Tu cuenta no tiene un correo registrado. Actualiza tu perfil para continuar.',1;
    DECLARE @Ahora DATETIME2(0)=SYSUTCDATETIME();
    DECLARE @ExpiraEn DATETIME2(0)=DATEADD(MINUTE,@MinutosValidez,@Ahora);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @LockResult INT;
        DECLARE @RecursoBloqueo NVARCHAR(255)=N'LavaFacil:TokensCorreo:Usuario:'+CONVERT(NVARCHAR(20),@IdUsuario);
        EXEC @LockResult=sp_getapplock
            @Resource=@RecursoBloqueo,
            @LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=0;
        IF @LockResult<>0
            THROW 50110,'No se pudo reservar el control de envíos de correo.',1;
        IF (SELECT COUNT(*) FROM dbo.TokensCorreo
            WHERE IdUsuario=@IdUsuario AND CreadoEn>=DATEADD(HOUR,-24,SYSUTCDATETIME()))>=10
            THROW 50120,'Alcanzaste el límite de envíos de correo. Intenta de nuevo más tarde.',1;
        -- Limpieza acotada: nunca toca tokens vigentes ni recientes.
        DELETE TOP (200) FROM dbo.TokensCorreo
        WHERE ExpiraEn<DATEADD(DAY,-7,SYSUTCDATETIME());
        -- Un único token vigente por propósito: el anterior se marca como usado.
        UPDATE t SET t.UsadoEn=@Ahora
        FROM dbo.TokensCorreo t WITH(UPDLOCK,HOLDLOCK)
        WHERE t.IdUsuario=@IdUsuario AND t.Proposito=@Proposito AND t.UsadoEn IS NULL;
        INSERT dbo.TokensCorreo(IdUsuario,Proposito,CodigoHash,EmailDestino,CreadoEn,ExpiraEn,Intentos)
        VALUES(@IdUsuario,@Proposito,@CodigoHash,@Email,@Ahora,@ExpiraEn,0);
        DECLARE @IdToken INT=CONVERT(INT,SCOPE_IDENTITY());
        COMMIT;
    END TRY BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH;
    SELECT @IdToken AS IdToken,@Email AS EmailDestino,@ExpiraEn AS ExpiraEn;
END;

GO

-- ---- dbo.app_Credencial ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ---------------------------------------------------------------------------
-- 5. Login: expone ActivacionPendiente para el frontend.
-- ---------------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[app_Credencial] @NombreUsuario VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.IdUsuario,u.NombreUsuario,u.TipoUsuario,u.ClaveVersion,u.ClaveHash,u.ActivacionPendiente
    FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
    LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
    WHERE u.NombreUsuario=@NombreUsuario AND u.Activo=1
      AND ((u.TipoUsuario='Cliente' AND c.Activo=1) OR (u.TipoUsuario IN ('Administrador','Empleado') AND e.Activo=1));
END;

GO

-- ---- dbo.app_DatosCorreoPedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_DatosCorreoPedido] @IdUsuario INT,@IdPedido INT
AS
BEGIN
 SET NOCOUNT ON;
 EXEC dbo.app_Autorizar @IdUsuario;
 IF NOT EXISTS(
     SELECT 1
     FROM dbo.Pedidos p JOIN dbo.Usuarios u ON u.IdUsuario=@IdUsuario
     WHERE p.IdPedido=@IdPedido
       AND (u.TipoUsuario IN ('Empleado','Administrador') OR p.IdCliente=u.IdCliente)
 ) THROW 50104,'Pedido no disponible para esta cuenta.',1;
 SELECT IdEnvio,Tipo,ClaveUnica,IdPedido,Destino,Asunto,DatosJson,Estado,Intentos,ProximoIntento,ProcesandoHasta,CreadoEn,EnviadoEn,UltimoError
 FROM dbo.CorreoEnvios WHERE IdPedido=@IdPedido AND Tipo='PedidoCreado';
END;

GO

-- ---- dbo.app_DetallePedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ---------------------------------------------------------------------------
-- 10. Detalle de pedido: expone IdDetalle para poder quitar líneas.
-- ---------------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[app_DetallePedido] @IdUsuario INT,@IdPedido INT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    IF NOT EXISTS(SELECT 1 FROM dbo.Pedidos p CROSS JOIN dbo.Usuarios u
        WHERE p.IdPedido=@IdPedido AND u.IdUsuario=@IdUsuario AND (u.TipoUsuario<>'Cliente' OR p.IdCliente=u.IdCliente))
        THROW 50104,'El pedido no existe o no está disponible para tu cuenta.',1;
    SELECT p.IdPedido,p.Estado,p.Total,p.FechaPedido,p.Observaciones,CONCAT(c.Nombre,' ',c.Apellidos) AS Cliente,
        d.IdDetalle,d.IdServicio,s.NombreServicio,s.TipoCobro,d.Cantidad,d.PrecioBase,d.MontoAdicional,d.Subtotal
    FROM dbo.Pedidos p JOIN dbo.Clientes c ON c.IdCliente=p.IdCliente
    JOIN dbo.DetallePedido d ON d.IdPedido=p.IdPedido JOIN dbo.Servicios s ON s.IdServicio=d.IdServicio
    WHERE p.IdPedido=@IdPedido ORDER BY d.IdDetalle;
END;

GO

-- ---- dbo.app_EliminarClienteSeguro ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_EliminarClienteSeguro] @IdUsuario INT,@IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF NOT EXISTS(SELECT 1 FROM dbo.Clientes WHERE IdCliente=@IdCliente)
        THROW 50104,'El cliente no existe.',1;
    IF EXISTS(SELECT 1 FROM dbo.Pedidos WHERE IdCliente=@IdCliente)
        THROW 50101,'El cliente tiene pedidos relacionados. Desactívalo para conservar su historial.',1;
    IF EXISTS(SELECT 1 FROM dbo.Usuarios WHERE IdCliente=@IdCliente)
        THROW 50101,'El cliente tiene una cuenta de acceso. Desactívalo para conservar su historial.',1;
    DELETE dbo.Clientes WHERE IdCliente=@IdCliente;
    SELECT @IdCliente AS IdCliente;
END;

GO

-- ---- dbo.app_EliminarDetallePedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ---------------------------------------------------------------------------
-- 9. Borrado de una línea del detalle (solo personal; pedido Pendiente, sin
--    pagos y conservando al menos un servicio). Recalcula el total.
-- ---------------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[app_EliminarDetallePedido] @IdUsuario INT,@IdDetalle INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF @IdDetalle IS NULL THROW 50101,'El detalle no es válido.',1;
    DECLARE @IdPedido INT=NULL,@Estado VARCHAR(20)=NULL,@Lineas INT=0,@Pagos INT=0;
    SELECT @IdPedido=IdPedido FROM dbo.DetallePedido WITH(UPDLOCK,HOLDLOCK) WHERE IdDetalle=@IdDetalle;
    IF @IdPedido IS NULL THROW 50104,'El detalle no existe.',1;
    SELECT @Estado=Estado FROM dbo.Pedidos WITH(UPDLOCK,HOLDLOCK) WHERE IdPedido=@IdPedido;
    IF @Estado IS NULL THROW 50104,'El pedido no existe.',1;
    SELECT @Pagos=COUNT(*) FROM dbo.Pagos WHERE IdPedido=@IdPedido;
    IF @Pagos>0 THROW 50101,'No se puede modificar un pedido con pagos registrados.',1;
    IF @Estado<>'Pendiente' THROW 50101,'Solo se pueden quitar servicios de pedidos pendientes.',1;
    SELECT @Lineas=COUNT(*) FROM dbo.DetallePedido WHERE IdPedido=@IdPedido;
    IF @Lineas<=1 THROW 50101,'El pedido debe conservar al menos un servicio.',1;
    BEGIN TRY
        BEGIN TRANSACTION;
        DELETE FROM dbo.DetallePedido WHERE IdDetalle=@IdDetalle;
        UPDATE dbo.Pedidos
            SET Total=ISNULL((SELECT SUM(Subtotal) FROM dbo.DetallePedido WHERE IdPedido=@IdPedido),0)
        WHERE IdPedido=@IdPedido;
        COMMIT;
    END TRY BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH;
    SELECT @IdPedido AS IdPedido,(@Lineas-1) AS Lineas;
END;

GO

-- ---- dbo.app_EliminarEmpleado ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_EliminarEmpleado] @IdUsuario INT,@IdEmpleado INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF NOT EXISTS(SELECT 1 FROM dbo.Empleados WHERE IdEmpleado=@IdEmpleado)
        THROW 50104,'El empleado no existe.',1;
    IF EXISTS(SELECT 1 FROM dbo.Usuarios WHERE IdEmpleado=@IdEmpleado)
        THROW 50101,'El empleado tiene una cuenta de acceso. Elimina la cuenta o desactívalo para conservar el historial.',1;
    DELETE dbo.Empleados WHERE IdEmpleado=@IdEmpleado;
    SELECT @IdEmpleado AS IdEmpleado;
END;

GO

-- ---- dbo.app_EliminarInventario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_EliminarInventario] @IdUsuario INT,@IdInventario INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF NOT EXISTS(SELECT 1 FROM dbo.Inventario WHERE IdInventario=@IdInventario)
        THROW 50104,'El producto no existe.',1;
    DELETE dbo.Inventario WHERE IdInventario=@IdInventario;
    SELECT @IdInventario AS IdInventario;
END;

GO

-- ---- dbo.app_EliminarPago ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_EliminarPago] @IdUsuario INT,@IdPago INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_ExigirAdministrador @IdUsuario;
    IF NOT EXISTS(SELECT 1 FROM dbo.Pagos WHERE IdPago=@IdPago)
        THROW 50104,'El pago no existe.',1;
    IF EXISTS(SELECT 1 FROM dbo.CorreoEnvios WHERE IdPago=@IdPago)
        THROW 50101,'El pago tiene comprobantes asociados. Anúlalo en lugar de eliminarlo.',1;
    if EXISTS(SELECT 1 FROM dbo.Pagos WHERE IdPago=@IdPago AND EstadoPago='Pagado')
        THROW 50101,'Un pago pagado no se elimina; anúlalo para conservar el historial.',1;
    DELETE dbo.Pagos WHERE IdPago=@IdPago;
    SELECT @IdPago AS IdPago;
END;

GO

-- ---- dbo.app_EliminarPedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ---------------------------------------------------------------------------
-- 8. Borrado físico de pedidos (solo personal; sin pagos ni recolecciones y
--    únicamente en estado Pendiente o Cancelado).
-- ---------------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[app_EliminarPedido] @IdUsuario INT,@IdPedido INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF @IdPedido IS NULL THROW 50101,'El pedido no es válido.',1;
    DECLARE @Estado VARCHAR(20)=NULL,@Pagos INT=0,@Recolecciones INT=0;
    SELECT @Estado=Estado FROM dbo.Pedidos WITH(UPDLOCK,HOLDLOCK) WHERE IdPedido=@IdPedido;
    IF @Estado IS NULL THROW 50104,'El pedido no existe.',1;
    SELECT @Pagos=COUNT(*) FROM dbo.Pagos WHERE IdPedido=@IdPedido;
    IF @Pagos>0 THROW 50101,'No se puede borrar un pedido con pagos registrados.',1;
    SELECT @Recolecciones=COUNT(*) FROM dbo.Recolecciones WHERE IdPedido=@IdPedido;
    IF @Recolecciones>0 THROW 50101,'No se puede borrar un pedido con recolecciones asociadas.',1;
    IF @Estado NOT IN ('Pendiente','Cancelado') THROW 50101,'Solo se pueden borrar pedidos pendientes o cancelados.',1;
    BEGIN TRY
        BEGIN TRANSACTION;
        DELETE FROM dbo.DetallePedido WHERE IdPedido=@IdPedido;
        -- Se conserva el historial de correos: se desvincula del pedido borrado.
        UPDATE dbo.CorreoEnvios SET IdPedido=NULL WHERE IdPedido=@IdPedido;
        DELETE FROM dbo.Pedidos WHERE IdPedido=@IdPedido;
        COMMIT;
    END TRY BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH;
    SELECT @IdPedido AS IdPedido;
END;

GO

-- ---- dbo.app_EliminarPromocion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_EliminarPromocion] @IdUsuario INT,@IdPromocion INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    if NOT EXISTS(SELECT 1 FROM dbo.Promociones WHERE IdPromocion=@IdPromocion)
        THROW 50104,'La promoción no existe.',1;
    DELETE dbo.Promociones WHERE IdPromocion=@IdPromocion;
    SELECT @IdPromocion AS IdPromocion;
END;

GO

-- ---- dbo.app_EliminarRecoleccion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_EliminarRecoleccion] @IdUsuario INT,@IdRecoleccion INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF NOT EXISTS(SELECT 1 FROM dbo.Recolecciones WHERE IdRecoleccion=@IdRecoleccion)
        THROW 50104,'La recolección no existe.',1;
    DELETE dbo.Recolecciones WHERE IdRecoleccion=@IdRecoleccion;
    SELECT @IdRecoleccion AS IdRecoleccion;
END;

GO

-- ---- dbo.app_EliminarServicio ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Borrado seguro de servicios (solo si no hay historial ni promociones asociadas).
CREATE   PROCEDURE [dbo].[app_EliminarServicio] @IdUsuario INT,@IdServicio INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_ExigirAdministrador @IdUsuario;
    IF NOT EXISTS(SELECT 1 FROM dbo.Servicios WHERE IdServicio=@IdServicio)
        THROW 50104,'El servicio no existe.',1;
    IF EXISTS(SELECT 1 FROM dbo.DetallePedido WHERE IdServicio=@IdServicio)
        THROW 50101,'El servicio aparece en pedidos anteriores. Desactívalo para conservar el historial.',1;
    IF EXISTS(SELECT 1 FROM dbo.Promociones WHERE IdServicio=@IdServicio)
        THROW 50101,'El servicio tiene promociones asociadas. Elimínalas primero o desactiva el servicio.',1;
    DELETE dbo.Servicios WHERE IdServicio=@IdServicio;
    SELECT @IdServicio AS IdServicio;
END;

GO

-- ---- dbo.app_EliminarUsuario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_EliminarUsuario] @IdUsuario INT,@IdUsuarioObjetivo INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_ExigirAdministrador @IdUsuario;
    IF @IdUsuarioObjetivo=@IdUsuario
        THROW 50101,'No puedes eliminar tu propia cuenta.',1;
    IF NOT EXISTS(SELECT 1 FROM dbo.Usuarios WHERE IdUsuario=@IdUsuarioObjetivo)
        THROW 50104,'La cuenta no existe.',1;
    IF EXISTS(SELECT 1 FROM dbo.Usuarios WHERE TipoUsuario='Administrador' AND Activo=1 AND IdUsuario=@IdUsuarioObjetivo)
       AND NOT EXISTS(SELECT 1 FROM dbo.Usuarios WHERE TipoUsuario='Administrador' AND Activo=1 AND IdUsuario<>@IdUsuarioObjetivo)
        THROW 50101,'Debe quedar al menos un administrador activo.',1;
    BEGIN TRY
        BEGIN TRANSACTION;
        DELETE dbo.TokensCorreo WHERE IdUsuario=@IdUsuarioObjetivo;
        DELETE dbo.PerfilesApp WHERE IdUsuario=@IdUsuarioObjetivo;
        DELETE dbo.Usuarios WHERE IdUsuario=@IdUsuarioObjetivo;
        IF @@ROWCOUNT=0 BEGIN ROLLBACK; THROW 50104,'La cuenta no existe.',1; END;
        COMMIT;
        SELECT @IdUsuarioObjetivo AS IdUsuario;
    END TRY BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK; THROW;
    END CATCH;
END;

GO

-- ---- dbo.app_EmpresaPublica ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_EmpresaPublica]
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP(1) Nombre,Eslogan,Descripcion,Telefono,Email,Direccion,Horario,Facebook,Instagram
    FROM dbo.Empresa ORDER BY IdEmpresa;
END;

GO

-- ---- dbo.app_EncolarComprobantePago ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_EncolarComprobantePago] @IdUsuario INT,@IdPago INT,@IdPedido INT,@Monto DECIMAL(10,2),@MetodoPago VARCHAR(20),@EstadoPago VARCHAR(20),@Referencia VARCHAR(100)=NULL
AS BEGIN SET NOCOUNT ON; EXEC dbo.app_ActualizarPagoSeguro @IdUsuario,@IdPago,@IdPedido,@Monto,@MetodoPago,@EstadoPago,@Referencia; END;

GO

-- ---- dbo.app_EstadoInicial ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_EstadoInicial]
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CONVERT(BIT,CASE WHEN EXISTS(SELECT 1 FROM dbo.Usuarios) THEN 0 ELSE 1 END) AS RequiereAdministrador;
END;

GO

-- ---- dbo.app_ExigirAdministrador ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_ExigirAdministrador] @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF NOT EXISTS(SELECT 1 FROM dbo.Usuarios WHERE IdUsuario=@IdUsuario AND TipoUsuario='Administrador')
        THROW 50100,'Esta operación requiere una cuenta administradora.',1;
END;

GO

-- ---- dbo.app_ExigirCuentaActivada ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ---------------------------------------------------------------------------
-- 11. Guarda de servidor: un cliente autoregistrado no puede crear pedidos
--     hasta activar su cuenta (evita depender solo del bloqueo visual).
-- ---------------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[app_ExigirCuentaActivada] @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.Usuarios
               WHERE IdUsuario=@IdUsuario AND TipoUsuario='Cliente'
                 AND ISNULL(ActivacionPendiente,0)=1)
        THROW 50101,'Debes verificar tu correo para activar tu cuenta antes de crear pedidos.',1;
END;

GO

-- ---- dbo.app_GuardarClave ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_GuardarClave] @IdUsuario INT,@Hash VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    UPDATE dbo.Usuarios SET ClaveHash=@Hash,Clave=CONVERT(VARCHAR(255),NEWID()),ClaveVersion=ClaveVersion+1 WHERE IdUsuario=@IdUsuario;
    SELECT @IdUsuario AS IdUsuario;
END;

GO

-- ---- dbo.app_GuardarEmpleado ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_GuardarEmpleado]
    @IdUsuario INT,@IdEmpleado INT=NULL,@Cedula VARCHAR(20),@Nombre VARCHAR(50),@Apellidos VARCHAR(100),
    @Telefono VARCHAR(20),@Email VARCHAR(150),@Cargo VARCHAR(30),@FechaIngreso DATE=NULL,@Activo BIT=1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF NULLIF(LTRIM(RTRIM(@Cedula)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@Nombre)),'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Apellidos)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@Telefono)),'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Email)),'') IS NULL OR @Cargo NOT IN ('Administrador','Empleado')
        THROW 50101,'Completa los datos y revisa el cargo del empleado.',1;
    IF EXISTS(SELECT 1 FROM dbo.Empleados WHERE Cedula=LTRIM(RTRIM(@Cedula)) AND (@IdEmpleado IS NULL OR IdEmpleado<>@IdEmpleado))
        THROW 50101,'Ya existe un empleado con esa cédula.',1;
    IF EXISTS(SELECT 1 FROM dbo.Empleados WHERE Email=LTRIM(RTRIM(@Email)) AND (@IdEmpleado IS NULL OR IdEmpleado<>@IdEmpleado))
        THROW 50101,'Ya existe un empleado con ese correo.',1;
    IF @IdEmpleado IS NULL
    BEGIN
        INSERT dbo.Empleados(Cedula,Nombre,Apellidos,Telefono,Email,Cargo,FechaIngreso,Activo)
        VALUES(LTRIM(RTRIM(@Cedula)),LTRIM(RTRIM(@Nombre)),LTRIM(RTRIM(@Apellidos)),LTRIM(RTRIM(@Telefono)),
            LTRIM(RTRIM(@Email)),@Cargo,ISNULL(@FechaIngreso,CONVERT(DATE,GETDATE())),@Activo);
        SET @IdEmpleado=CONVERT(INT,SCOPE_IDENTITY());
    END
    ELSE
    BEGIN
        UPDATE dbo.Empleados SET Cedula=LTRIM(RTRIM(@Cedula)),Nombre=LTRIM(RTRIM(@Nombre)),Apellidos=LTRIM(RTRIM(@Apellidos)),
            Telefono=LTRIM(RTRIM(@Telefono)),Email=LTRIM(RTRIM(@Email)),Cargo=@Cargo,
            FechaIngreso=ISNULL(@FechaIngreso,FechaIngreso),Activo=@Activo
        WHERE IdEmpleado=@IdEmpleado;
        IF @@ROWCOUNT=0 THROW 50104,'El empleado no existe.',1;
    END;
    SELECT @IdEmpleado AS IdEmpleado;
END;

GO

-- ---- dbo.app_GuardarEmpresa ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_GuardarEmpresa]
    @IdUsuario INT,@Nombre VARCHAR(150),@Eslogan VARCHAR(200)='',@Descripcion NVARCHAR(1000)='',
    @Telefono VARCHAR(20)='',@Email VARCHAR(150)='',@Direccion VARCHAR(250)='',
    @Horario VARCHAR(200)='',@Facebook VARCHAR(200)='',@Instagram VARCHAR(200)=''
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_ExigirAdministrador @IdUsuario;
    IF NULLIF(LTRIM(RTRIM(@Nombre)),'') IS NULL
        THROW 50101,'El nombre de la empresa es obligatorio.',1;
    UPDATE dbo.Empresa SET Nombre=LTRIM(RTRIM(@Nombre)),Eslogan=@Eslogan,Descripcion=@Descripcion,
        Telefono=@Telefono,Email=@Email,Direccion=@Direccion,Horario=@Horario,Facebook=@Facebook,Instagram=@Instagram
    WHERE IdEmpresa=(SELECT TOP(1) IdEmpresa FROM dbo.Empresa ORDER BY IdEmpresa);
    IF @@ROWCOUNT=0
        INSERT dbo.Empresa(Nombre,Eslogan,Descripcion,Telefono,Email,Direccion,Horario,Facebook,Instagram)
        VALUES(LTRIM(RTRIM(@Nombre)),@Eslogan,@Descripcion,@Telefono,@Email,@Direccion,@Horario,@Facebook,@Instagram);
    SELECT TOP(1) Nombre,Eslogan,Descripcion,Telefono,Email,Direccion,Horario,Facebook,Instagram
    FROM dbo.Empresa ORDER BY IdEmpresa;
END;

GO

-- ---- dbo.app_GuardarInventario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_GuardarInventario]
    @IdUsuario INT,@IdInventario INT=NULL,@NombreProducto VARCHAR(100),@Descripcion VARCHAR(250)='',
    @Cantidad DECIMAL(9,2),@UnidadMedida VARCHAR(20),@CantidadMinima DECIMAL(9,2)=0,@Activo BIT=1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF NULLIF(LTRIM(RTRIM(@NombreProducto)),'') IS NULL OR @UnidadMedida NOT IN ('Unidad','Gramo','Kilogramo','Mililitro','Litro')
       OR @Cantidad<0 OR @CantidadMinima<0
        THROW 50101,'Revisa el nombre, la unidad y las cantidades del producto.',1;
    IF EXISTS(SELECT 1 FROM dbo.Inventario WHERE NombreProducto=LTRIM(RTRIM(@NombreProducto)) AND (@IdInventario IS NULL OR IdInventario<>@IdInventario))
        THROW 50101,'Ya existe un producto con ese nombre.',1;
    IF @IdInventario IS NULL
    BEGIN
        INSERT dbo.Inventario(NombreProducto,Descripcion,Cantidad,UnidadMedida,CantidadMinima,Activo)
        VALUES(LTRIM(RTRIM(@NombreProducto)),@Descripcion,@Cantidad,@UnidadMedida,@CantidadMinima,@Activo);
        SET @IdInventario=CONVERT(INT,SCOPE_IDENTITY());
    END
    ELSE
    BEGIN
        UPDATE dbo.Inventario SET NombreProducto=LTRIM(RTRIM(@NombreProducto)),Descripcion=@Descripcion,Cantidad=@Cantidad,
            UnidadMedida=@UnidadMedida,CantidadMinima=@CantidadMinima,Activo=@Activo,FechaActualizacion=GETDATE()
        WHERE IdInventario=@IdInventario;
        IF @@ROWCOUNT=0 THROW 50104,'El producto no existe.',1;
    END;
    SELECT @IdInventario AS IdInventario;
END;

GO

-- ---- dbo.app_GuardarPago ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_GuardarPago]
    @IdUsuario INT,@IdPago INT=NULL,@IdPedido INT,@Monto DECIMAL(10,2),@MetodoPago VARCHAR(20),
    @EstadoPago VARCHAR(20)='Pendiente',@Referencia VARCHAR(100)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_ExigirAdministrador @IdUsuario;
    IF @IdPedido IS NULL OR NOT EXISTS(SELECT 1 FROM dbo.Pedidos WHERE IdPedido=@IdPedido)
        THROW 50101,'Selecciona un pedido válido.',1;
    IF @Monto<=0 OR @Monto>(SELECT Total FROM dbo.Pedidos WHERE IdPedido=@IdPedido)
        THROW 50101,'El monto debe ser mayor que cero y no superar el total del pedido.',1;
    IF @MetodoPago NOT IN ('Efectivo','SINPE Movil')
        THROW 50101,'El método de pago no es válido.',1;
    IF @EstadoPago NOT IN ('Pendiente','Pagado','Anulado')
        THROW 50101,'El estado del pago no es válido.',1;
    IF @IdPago IS NOT NULL
    BEGIN
        EXEC dbo.app_ActualizarPagoSeguro @IdUsuario,@IdPago,@IdPedido,@Monto,@MetodoPago,@EstadoPago,@Referencia;
        RETURN;
    END;
    -- Alta: se registra el pago y se delega en el procedimiento seguro para validar
    -- el estado, encolar el comprobante y respetar la transición hacia 'Pagado'.
    -- La transacción externa garantiza que un pago rechazado no deje una fila suelta.
    DECLARE @Nuevo INT;
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT dbo.Pagos(IdPedido,Monto,MetodoPago,EstadoPago,Referencia)
        VALUES(@IdPedido,@Monto,@MetodoPago,'Pendiente',@Referencia);
        SET @Nuevo=CONVERT(INT,SCOPE_IDENTITY());
        EXEC dbo.app_ActualizarPagoSeguro @IdUsuario,@Nuevo,@IdPedido,@Monto,@MetodoPago,@EstadoPago,@Referencia;
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH
END;

GO

-- ---- dbo.app_GuardarPreferencias ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_GuardarPreferencias]
    @IdUsuario INT,@Avatar VARCHAR(20),@Tema VARCHAR(20),@Biografia NVARCHAR(200),@Direccion VARCHAR(250)='',@AvatarImagen NVARCHAR(MAX)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    IF @Avatar NOT IN ('Iniciales','Burbuja','Gota','Camisa','Flor') OR @Tema NOT IN ('Oceano','Bosque','Violeta')
        THROW 50101,'Selecciona un avatar y tema válidos.',1;
    IF @AvatarImagen IS NOT NULL AND LEN(@AvatarImagen)>0
       AND (LEN(@AvatarImagen)>700000 OR @AvatarImagen NOT LIKE 'data:image/%')
        THROW 50101,'La imagen del avatar no es válida o supera el tamaño permitido.',1;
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

-- ---- dbo.app_GuardarPromocion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_GuardarPromocion]
    @IdUsuario INT,@IdPromocion INT=NULL,@IdServicio INT=NULL,@NombrePromocion VARCHAR(100),
    @Descripcion VARCHAR(250)='',@PorcentajeDescuento DECIMAL(5,2),@FechaInicio DATE,@FechaFin DATE,@Activa BIT=1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF NULLIF(LTRIM(RTRIM(@NombrePromocion)),'') IS NULL OR @PorcentajeDescuento<=0 OR @PorcentajeDescuento>100
       OR @FechaInicio IS NULL OR @FechaFin IS NULL OR @FechaFin<@FechaInicio
        THROW 50101,'Revisa el nombre, el porcentaje y las fechas de la promoción.',1;
    IF @IdServicio IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.Servicios WHERE IdServicio=@IdServicio)
        THROW 50101,'El servicio indicado no existe.',1;
    IF @IdPromocion IS NULL
    BEGIN
        INSERT dbo.Promociones(IdServicio,NombrePromocion,Descripcion,PorcentajeDescuento,FechaInicio,FechaFin,Activa)
        VALUES(@IdServicio,LTRIM(RTRIM(@NombrePromocion)),@Descripcion,@PorcentajeDescuento,@FechaInicio,@FechaFin,@Activa);
        SET @IdPromocion=CONVERT(INT,SCOPE_IDENTITY());
    END
    ELSE
    BEGIN
        UPDATE dbo.Promociones SET IdServicio=@IdServicio,NombrePromocion=LTRIM(RTRIM(@NombrePromocion)),Descripcion=@Descripcion,
            PorcentajeDescuento=@PorcentajeDescuento,FechaInicio=@FechaInicio,FechaFin=@FechaFin,Activa=@Activa
        WHERE IdPromocion=@IdPromocion;
        IF @@ROWCOUNT=0 THROW 50104,'La promoción no existe.',1;
    END;
    SELECT @IdPromocion AS IdPromocion;
END;

GO

-- ---- dbo.app_GuardarRecoleccion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_GuardarRecoleccion]
    @IdUsuario INT,@IdRecoleccion INT=NULL,@IdPedido INT,@Direccion VARCHAR(250),
    @FechaProgramada DATETIME,@Estado VARCHAR(20)='Pendiente',@Observaciones VARCHAR(300)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario,1;
    IF @IdPedido IS NULL OR NOT EXISTS(SELECT 1 FROM dbo.Pedidos WHERE IdPedido=@IdPedido)
        THROW 50101,'Selecciona un pedido válido.',1;
    IF NULLIF(LTRIM(RTRIM(@Direccion)),'') IS NULL
        THROW 50101,'La dirección de recolección es obligatoria.',1;
    IF @Estado NOT IN ('Pendiente','Programada','Recolectada','Cancelada')
        THROW 50101,'El estado de la recolección no es válido.',1;
    IF @FechaProgramada IS NULL THROW 50101,'Indica la fecha programada.',1;
    if @IdRecoleccion IS NULL
    BEGIN
        INSERT dbo.Recolecciones(IdPedido,Direccion,FechaProgramada,Estado,Observaciones)
        VALUES(@IdPedido,LTRIM(RTRIM(@Direccion)),@FechaProgramada,@Estado,@Observaciones);
        SET @IdRecoleccion=CONVERT(INT,SCOPE_IDENTITY());
    END
    ELSE
    BEGIN
        UPDATE dbo.Recolecciones SET IdPedido=@IdPedido,Direccion=LTRIM(RTRIM(@Direccion)),FechaProgramada=@FechaProgramada,
            Estado=@Estado,Observaciones=@Observaciones WHERE IdRecoleccion=@IdRecoleccion;
        IF @@ROWCOUNT=0 THROW 50104,'La recolección no existe.',1;
    END;
    SELECT @IdRecoleccion AS IdRecoleccion;
END;

GO

-- ---- dbo.app_GuardarServicio ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_GuardarServicio]
    @IdUsuario INT,@IdServicio INT=NULL,@NombreServicio VARCHAR(100),@Descripcion VARCHAR(250),
    @TipoCobro VARCHAR(20),@PrecioBase DECIMAL(10,2),@CantidadIncluida DECIMAL(10,2),@PrecioAdicional DECIMAL(10,2),@Activo BIT=1
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_ExigirAdministrador @IdUsuario;
    IF NULLIF(TRIM(@NombreServicio),'') IS NULL OR @TipoCobro NOT IN ('Kilogramo','Unidad','Uniforme')
       OR @PrecioBase<0 OR @CantidadIncluida<=0 OR @PrecioAdicional<0
        THROW 50101,'Revisa el nombre, tipo de cobro y los importes del servicio.',1;
    IF @IdServicio IS NULL
    BEGIN
        INSERT dbo.Servicios(NombreServicio,Descripcion,TipoCobro,PrecioBase,CantidadIncluida,PrecioAdicional,Activo)
        VALUES(TRIM(@NombreServicio),@Descripcion,@TipoCobro,@PrecioBase,@CantidadIncluida,@PrecioAdicional,@Activo);
        SET @IdServicio=CONVERT(INT,SCOPE_IDENTITY());
    END
    ELSE
    BEGIN
        UPDATE dbo.Servicios SET NombreServicio=TRIM(@NombreServicio),Descripcion=@Descripcion,TipoCobro=@TipoCobro,
            PrecioBase=@PrecioBase,CantidadIncluida=@CantidadIncluida,PrecioAdicional=@PrecioAdicional,Activo=@Activo
        WHERE IdServicio=@IdServicio;
        IF @@ROWCOUNT=0 THROW 50104,'El servicio no existe.',1;
    END;
    SELECT @IdServicio AS IdServicio;
END;

GO

-- ---- dbo.app_GuardarUsuario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_GuardarUsuario]
    @IdUsuario INT,@IdUsuarioObjetivo INT=NULL,@NombreUsuario VARCHAR(50),@TipoUsuario VARCHAR(20),
    @IdCliente INT=NULL,@IdEmpleado INT=NULL,@Activo BIT=1,@NuevoHash VARCHAR(255)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_ExigirAdministrador @IdUsuario;
    IF NULLIF(LTRIM(RTRIM(@NombreUsuario)),'') IS NULL OR @TipoUsuario NOT IN ('Cliente','Empleado','Administrador')
        THROW 50101,'Revisa el nombre de usuario y el rol.',1;
    IF @TipoUsuario='Cliente' AND (@IdCliente IS NULL OR @IdEmpleado IS NOT NULL)
        THROW 50101,'Un cliente debe tener un cliente asociado y ningún empleado.',1;
    IF @TipoUsuario<>'Cliente' AND (@IdEmpleado IS NULL OR @IdCliente IS NOT NULL)
        THROW 50101,'Un empleado o administrador debe tener un empleado asociado y ningún cliente.',1;
    IF @TipoUsuario='Cliente' AND NOT EXISTS(SELECT 1 FROM dbo.Clientes WHERE IdCliente=@IdCliente AND Activo=1)
        THROW 50101,'El cliente no existe o está inactivo.',1;
    IF @TipoUsuario<>'Cliente' AND NOT EXISTS(SELECT 1 FROM dbo.Empleados WHERE IdEmpleado=@IdEmpleado AND Activo=1)
        THROW 50101,'El empleado no existe o está inactivo.',1;
    IF EXISTS(SELECT 1 FROM dbo.Usuarios WHERE NombreUsuario=LTRIM(RTRIM(@NombreUsuario)) AND (@IdUsuarioObjetivo IS NULL OR IdUsuario<>@IdUsuarioObjetivo))
        THROW 50101,'Ese nombre de usuario ya está en uso.',1;
    IF @IdUsuarioObjetivo IS NULL AND @NuevoHash IS NULL
        THROW 50101,'La contraseña inicial es obligatoria para una cuenta nueva.',1;
    if @NuevoHash IS NOT NULL AND (LEFT(@NuevoHash,14)<>'PBKDF2-SHA256$' OR DATALENGTH(@NuevoHash)>250)
        THROW 50101,'No se pudo preparar la contraseña para guardarla.',1;
    IF @IdUsuarioObjetivo=@IdUsuario AND (@Activo=0 OR @TipoUsuario<>'Administrador')
        THROW 50101,'No puedes desactivar tu cuenta ni quitarte el rol de administrador.',1;
    IF @IdUsuarioObjetivo IS NOT NULL AND @Activo=0
       AND NOT EXISTS(SELECT 1 FROM dbo.Usuarios WHERE TipoUsuario='Administrador' AND Activo=1 AND IdUsuario<>@IdUsuarioObjetivo)
        THROW 50101,'Debe quedar al menos un administrador activo.',1;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF @IdUsuarioObjetivo IS NULL
        BEGIN
            IF EXISTS(SELECT 1 FROM dbo.Usuarios WITH(UPDLOCK,HOLDLOCK) WHERE IdCliente=@IdCliente AND @IdCliente IS NOT NULL)
                THROW 50101,'Ese cliente ya tiene una cuenta de acceso.',1;
            INSERT dbo.Usuarios(NombreUsuario,Clave,ClaveHash,TipoUsuario,IdCliente,IdEmpleado,Activo)
            VALUES(LTRIM(RTRIM(@NombreUsuario)),CONVERT(VARCHAR(255),NEWID()),@NuevoHash,@TipoUsuario,@IdCliente,@IdEmpleado,@Activo);
            SET @IdUsuarioObjetivo=CONVERT(INT,SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            UPDATE dbo.Usuarios SET NombreUsuario=LTRIM(RTRIM(@NombreUsuario)),TipoUsuario=@TipoUsuario,
                IdCliente=@IdCliente,IdEmpleado=@IdEmpleado,Activo=@Activo WHERE IdUsuario=@IdUsuarioObjetivo;
            IF @@ROWCOUNT=0 BEGIN ROLLBACK; THROW 50104,'La cuenta no existe.',1; END;
            IF @NuevoHash IS NOT NULL
                UPDATE dbo.Usuarios SET ClaveHash=@NuevoHash,Clave=CONVERT(VARCHAR(255),NEWID()),ClaveVersion=ClaveVersion+1
                WHERE IdUsuario=@IdUsuarioObjetivo;
        END;
        COMMIT;
        SELECT @IdUsuarioObjetivo AS IdUsuario;
    END TRY BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK; THROW;
    END CATCH;
END;

GO

-- ---- dbo.app_Preferencias ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_Preferencias] @IdUsuario INT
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

-- ---- dbo.app_ReclamarCorreo ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_ReclamarCorreo] @Lote INT=10
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON; IF @Lote IS NULL OR @Lote NOT BETWEEN 1 AND 1000 THROW 50101,'El lote debe estar entre 1 y 1000.',1;
 DECLARE @Ahora DATETIME2(0)=SYSUTCDATETIME(); BEGIN TRANSACTION;
 ;WITH C AS(SELECT TOP(@Lote) * FROM dbo.CorreoEnvios WITH(UPDLOCK,READPAST,ROWLOCK) WHERE(Estado='Pendiente' AND ProximoIntento<=@Ahora) OR(Estado='Procesando' AND ProcesandoHasta<=@Ahora) ORDER BY ProximoIntento,IdEnvio)
  UPDATE C SET Estado='Procesando',TokenLease=NEWID(),ProcesandoHasta=DATEADD(MINUTE,2,@Ahora)
  OUTPUT inserted.IdEnvio,inserted.Tipo,inserted.ClaveUnica,inserted.IdPedido,inserted.IdPago,inserted.Destino,inserted.Asunto,inserted.DatosJson,inserted.Estado,inserted.Intentos,inserted.ProximoIntento,inserted.TokenLease,inserted.ProcesandoHasta,inserted.CreadoEn,inserted.EnviadoEn,inserted.UltimoError;
 COMMIT;
END;

GO

-- ---- dbo.app_RegistrarCliente ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_RegistrarCliente]
    @IdUsuario INT, @Cedula VARCHAR(20), @Nombre VARCHAR(50), @Apellidos VARCHAR(100),
    @Telefono VARCHAR(20), @Email VARCHAR(150), @Direccion VARCHAR(250)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.app_Autorizar @IdUsuario, 1;
    IF NULLIF(LTRIM(RTRIM(@Cedula)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@Nombre)),'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Apellidos)),'') IS NULL OR NULLIF(LTRIM(RTRIM(@Telefono)),'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Email)),'') IS NULL
       THROW 50101, 'Completa todos los datos obligatorios del cliente.', 1;
    INSERT dbo.Clientes (Cedula,Nombre,Apellidos,Telefono,Email,Direccion)
    VALUES (@Cedula,@Nombre,@Apellidos,@Telefono,@Email,NULLIF(@Direccion,''));
    SELECT CONVERT(INT,SCOPE_IDENTITY()) AS IdCliente;
END;

GO

-- ---- dbo.app_ResolverCorreo ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_ResolverCorreo] @IdEnvio BIGINT,@TokenLease UNIQUEIDENTIFIER,@Exito BIT,@Error VARCHAR(1000)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON; DECLARE @Ahora DATETIME2(0)=SYSUTCDATETIME(); BEGIN TRY BEGIN TRANSACTION;
   IF NOT EXISTS(SELECT 1 FROM dbo.CorreoEnvios WITH(UPDLOCK,HOLDLOCK) WHERE IdEnvio=@IdEnvio AND Estado='Procesando' AND TokenLease=@TokenLease) THROW 50104,'El env?o no existe, no est? en procesamiento o el lease ya expir?.',1;
   IF @Exito=1 UPDATE dbo.CorreoEnvios SET Estado='Enviado',TokenLease=NULL,EnviadoEn=@Ahora,ProcesandoHasta=NULL,UltimoError=NULL WHERE IdEnvio=@IdEnvio AND Estado='Procesando' AND TokenLease=@TokenLease;
   ELSE UPDATE dbo.CorreoEnvios SET Intentos=Intentos+1,Estado=CASE WHEN Intentos+1>=5 THEN 'Error' ELSE 'Pendiente' END,ProximoIntento=DATEADD(MINUTE,CASE Intentos+1 WHEN 1 THEN 1 WHEN 2 THEN 5 WHEN 3 THEN 15 ELSE 60 END,@Ahora),TokenLease=NULL,ProcesandoHasta=NULL,UltimoError=LEFT(COALESCE(@Error,'Error no especificado'),1000) WHERE IdEnvio=@IdEnvio AND Estado='Procesando' AND TokenLease=@TokenLease;
  COMMIT; SELECT * FROM dbo.CorreoEnvios WHERE IdEnvio=@IdEnvio;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH;
END;

GO

-- ---- dbo.app_RestablecerClave ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_RestablecerClave]
    @Identificador VARCHAR(150),@CodigoHash VARBINARY(32),@NuevoHash VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;
    IF @NuevoHash IS NULL OR LEFT(@NuevoHash,14)<>'PBKDF2-SHA256$'
        THROW 50112,'No se pudo preparar la nueva contraseña.',1;
    IF @CodigoHash IS NULL OR DATALENGTH(@CodigoHash)<>32
        THROW 50110,'Los datos del código de correo no son válidos.',1;
    SET @Identificador=NULLIF(LTRIM(RTRIM(@Identificador)),'');
    DECLARE @MensajeCodigo NVARCHAR(2048)=N'Código incorrecto o vencido. Solicita uno nuevo.';
    IF @Identificador IS NULL THROW 50113,@MensajeCodigo,1;
    DECLARE @IdUsuario INT=NULL,@Coincidencias INT=0,@Email VARCHAR(150)=NULL;
    SELECT @IdUsuario=MIN(u.IdUsuario),@Coincidencias=COUNT(*)
    FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
    LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
    WHERE u.NombreUsuario=@Identificador AND u.Activo=1
      AND ((u.TipoUsuario='Cliente' AND c.Activo=1) OR (u.TipoUsuario IN ('Empleado','Administrador') AND e.Activo=1));
    IF @Coincidencias<>1 SET @IdUsuario=NULL;
    IF @IdUsuario IS NULL
    BEGIN
        SET @Coincidencias=0;
        SELECT @IdUsuario=MIN(u.IdUsuario),@Coincidencias=COUNT(*)
        FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
        LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
        WHERE (c.Email=@Identificador OR e.Email=@Identificador) AND u.Activo=1
          AND ((u.TipoUsuario='Cliente' AND c.Activo=1) OR (u.TipoUsuario IN ('Empleado','Administrador') AND e.Activo=1));
        IF @Coincidencias<>1 SET @IdUsuario=NULL;
    END;
    -- Mismo mensaje genérico que un código incorrecto: no se revela si la cuenta existe.
    IF @IdUsuario IS NULL THROW 50113,@MensajeCodigo,1;
    SELECT @Email=COALESCE(c.Email,e.Email)
    FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
    LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
    WHERE u.IdUsuario=@IdUsuario;
    IF @Email IS NULL THROW 50113,@MensajeCodigo,1;
    DECLARE @IdToken INT=NULL,@HashGuardado VARBINARY(32)=NULL,@ExpiraEn DATETIME2(0)=NULL,
        @Intentos TINYINT=0,@EmailDestino VARCHAR(150)=NULL,@EmailActual VARCHAR(150)=NULL;
    DECLARE @Ahora DATETIME2(0)=SYSUTCDATETIME();
    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT TOP (1) @IdToken=t.IdToken,@HashGuardado=t.CodigoHash,@ExpiraEn=t.ExpiraEn,
            @Intentos=t.Intentos,@EmailDestino=t.EmailDestino
        FROM dbo.TokensCorreo t WITH(UPDLOCK,HOLDLOCK)
        WHERE t.IdUsuario=@IdUsuario AND t.Proposito='Recuperacion' AND t.UsadoEn IS NULL
        ORDER BY t.IdToken DESC;
        IF @IdToken IS NULL
        BEGIN
            ROLLBACK;
            THROW 50114,@MensajeCodigo,1;
        END;
        IF @ExpiraEn<=@Ahora
        BEGIN
            UPDATE dbo.TokensCorreo SET UsadoEn=@Ahora WHERE IdToken=@IdToken;
            COMMIT;
            THROW 50114,@MensajeCodigo,1;
        END;
        IF @Intentos>=5
        BEGIN
            UPDATE dbo.TokensCorreo SET UsadoEn=@Ahora WHERE IdToken=@IdToken;
            COMMIT;
            THROW 50115,N'Agotaste los intentos de este código. Solicita uno nuevo.',1;
        END;
        SELECT @EmailActual=COALESCE(c.Email,e.Email)
        FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
        LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
        WHERE u.IdUsuario=@IdUsuario;
        IF @EmailActual IS NULL OR @EmailActual<>@EmailDestino
        BEGIN
            UPDATE dbo.TokensCorreo SET UsadoEn=@Ahora WHERE IdToken=@IdToken;
            COMMIT;
            THROW 50116,N'El correo de la cuenta cambió. Solicita un nuevo código.',1;
        END;
        IF @HashGuardado<>@CodigoHash
        BEGIN
            DECLARE @NuevosIntentos TINYINT=CONVERT(TINYINT,@Intentos+1);
            IF @NuevosIntentos>=5
                UPDATE dbo.TokensCorreo SET Intentos=@NuevosIntentos,UsadoEn=@Ahora WHERE IdToken=@IdToken;
            ELSE
                UPDATE dbo.TokensCorreo SET Intentos=@NuevosIntentos WHERE IdToken=@IdToken;
            COMMIT;
            THROW 50113,@MensajeCodigo,1;
        END;
        UPDATE dbo.Usuarios SET ClaveHash=@NuevoHash,Clave=CONVERT(VARCHAR(255),NEWID()),ClaveVersion=ClaveVersion+1,
            EmailVerificado=@EmailDestino,EmailVerificadoEn=@Ahora
        WHERE IdUsuario=@IdUsuario;
        UPDATE dbo.TokensCorreo SET UsadoEn=@Ahora WHERE IdUsuario=@IdUsuario AND UsadoEn IS NULL;
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH;
    SELECT @IdUsuario AS IdUsuario;
END;

GO

-- ---- dbo.app_Resumen ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_Resumen] @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.app_Autorizar @IdUsuario;
    SELECT (SELECT COUNT(*) FROM dbo.Servicios WHERE Activo=1) AS ServiciosActivos,
      CASE WHEN EXISTS(SELECT 1 FROM dbo.Usuarios WHERE IdUsuario=@IdUsuario AND TipoUsuario IN ('Empleado','Administrador'))
      THEN (SELECT COUNT(*) FROM dbo.Clientes WHERE Activo=1) ELSE NULL END AS ClientesActivos;
END;

GO

-- ---- dbo.app_ServiciosPublicos ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_ServiciosPublicos]
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdServicio,NombreServicio,Descripcion,TipoCobro,PrecioBase,CantidadIncluida,PrecioAdicional
    FROM dbo.Servicios WHERE Activo=1 ORDER BY NombreServicio;
END;

GO

-- ---- dbo.app_SolicitarRecuperacion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[app_SolicitarRecuperacion]
    @Identificador VARCHAR(150),@CodigoHash VARBINARY(32),@MinutosValidez INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @Identificador=NULLIF(LTRIM(RTRIM(@Identificador)),'');
    IF @Identificador IS NULL OR @CodigoHash IS NULL OR DATALENGTH(@CodigoHash)<>32
       OR @MinutosValidez IS NULL OR @MinutosValidez NOT BETWEEN 1 AND 60
        THROW 50110,'Los datos del código de correo no son válidos.',1;
    DECLARE @IdUsuario INT=NULL,@Coincidencias INT=0,@Email VARCHAR(150)=NULL,@Nombre VARCHAR(50)=NULL;
    -- Resolución silenciosa por nombre de usuario: solo cuentas y dueños activos.
    SELECT @IdUsuario=MIN(u.IdUsuario),@Coincidencias=COUNT(*)
    FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
    LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
    WHERE u.NombreUsuario=@Identificador AND u.Activo=1
      AND ((u.TipoUsuario='Cliente' AND c.Activo=1) OR (u.TipoUsuario IN ('Empleado','Administrador') AND e.Activo=1));
    IF @Coincidencias<>1 SET @IdUsuario=NULL;
    IF @IdUsuario IS NULL
    BEGIN
        -- Si el identificador no es un nombre de usuario, se intenta por correo.
        SET @Coincidencias=0;
        SELECT @IdUsuario=MIN(u.IdUsuario),@Coincidencias=COUNT(*)
        FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
        LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
        WHERE (c.Email=@Identificador OR e.Email=@Identificador) AND u.Activo=1
          AND ((u.TipoUsuario='Cliente' AND c.Activo=1) OR (u.TipoUsuario IN ('Empleado','Administrador') AND e.Activo=1));
        IF @Coincidencias<>1 SET @IdUsuario=NULL;
    END;
    -- Sin coincidencia única se devuelven 0 filas: no se revela si la cuenta existe.
    IF @IdUsuario IS NULL RETURN;
    SELECT @Email=COALESCE(c.Email,e.Email),@Nombre=COALESCE(c.Nombre,e.Nombre)
    FROM dbo.Usuarios u LEFT JOIN dbo.Clientes c ON c.IdCliente=u.IdCliente
    LEFT JOIN dbo.Empleados e ON e.IdEmpleado=u.IdEmpleado
    WHERE u.IdUsuario=@IdUsuario;
    IF @Email IS NULL RETURN;
    DECLARE @Ahora DATETIME2(0)=SYSUTCDATETIME();
    DECLARE @ExpiraEn DATETIME2(0)=DATEADD(MINUTE,@MinutosValidez,@Ahora);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @LockResult INT;
        DECLARE @RecursoBloqueo NVARCHAR(255)=N'LavaFacil:TokensCorreo:Usuario:'+CONVERT(NVARCHAR(20),@IdUsuario);
        EXEC @LockResult=sp_getapplock
            @Resource=@RecursoBloqueo,
            @LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=0;
        IF @LockResult<>0
        BEGIN
            ROLLBACK;
            RETURN;
        END;
        IF (SELECT COUNT(*) FROM dbo.TokensCorreo
            WHERE IdUsuario=@IdUsuario AND CreadoEn>=DATEADD(HOUR,-24,SYSUTCDATETIME()))>=10
        BEGIN
            ROLLBACK;
            RETURN;
        END;
        UPDATE t SET t.UsadoEn=@Ahora
        FROM dbo.TokensCorreo t WITH(UPDLOCK,HOLDLOCK)
        WHERE t.IdUsuario=@IdUsuario AND t.Proposito='Recuperacion' AND t.UsadoEn IS NULL;
        INSERT dbo.TokensCorreo(IdUsuario,Proposito,CodigoHash,EmailDestino,CreadoEn,ExpiraEn,Intentos)
        VALUES(@IdUsuario,'Recuperacion',@CodigoHash,@Email,@Ahora,@ExpiraEn,0);
        COMMIT;
    END TRY BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH;
    SELECT @IdUsuario AS IdUsuario,@Email AS EmailDestino,@Nombre AS Nombre;
END;

GO

-- ---- dbo.ConsultarClientes ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ConsultarClientes]
    @TipoConsulta INT,
    @IdCliente INT = NULL
AS
BEGIN

    IF @TipoConsulta = 1
    BEGIN
        SELECT * FROM Clientes;
    END

    IF @TipoConsulta = 2
    BEGIN
        SELECT * FROM Clientes
        WHERE IdCliente = @IdCliente;
    END

END;

GO

-- ---- dbo.ConsultarDetallePedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ConsultarDetallePedido]
    @TipoConsulta INT,
    @IdDetalle INT = NULL
AS
BEGIN

    IF @TipoConsulta = 1
    BEGIN
        SELECT * FROM DetallePedido;
    END

    IF @TipoConsulta = 2
    BEGIN
        SELECT * FROM DetallePedido
        WHERE IdDetalle = @IdDetalle;
    END

END;

GO

-- ---- dbo.ConsultarEmpleados ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ConsultarEmpleados]
    @TipoConsulta INT,
    @IdEmpleado INT = NULL
AS
BEGIN

    IF @TipoConsulta = 1
    BEGIN
        SELECT * FROM Empleados;
    END

    IF @TipoConsulta = 2
    BEGIN
        SELECT * FROM Empleados
        WHERE IdEmpleado = @IdEmpleado;
    END

END;

GO

-- ---- dbo.ConsultarInventario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ConsultarInventario]
    @TipoConsulta INT,
    @IdInventario INT = NULL
AS
BEGIN

    IF @TipoConsulta = 1
    BEGIN
        SELECT * FROM Inventario;
    END

    IF @TipoConsulta = 2
    BEGIN
        SELECT * FROM Inventario
        WHERE IdInventario = @IdInventario;
    END

END;

GO

-- ---- dbo.ConsultarPagos ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ConsultarPagos]
    @TipoConsulta INT,
    @IdPago INT = NULL
AS
BEGIN

    IF @TipoConsulta = 1
    BEGIN
        SELECT * FROM Pagos;
    END

    IF @TipoConsulta = 2
    BEGIN
        SELECT * FROM Pagos
        WHERE IdPago = @IdPago;
    END

END;

GO

-- ---- dbo.ConsultarPedidos ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ConsultarPedidos]
    @TipoConsulta INT,
    @IdPedido INT = NULL
AS
BEGIN

    IF @TipoConsulta = 1
    BEGIN
        SELECT * FROM Pedidos;
    END

    IF @TipoConsulta = 2
    BEGIN
        SELECT * FROM Pedidos
        WHERE IdPedido = @IdPedido;
    END

END;

GO

-- ---- dbo.ConsultarPromociones ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ConsultarPromociones]
    @TipoConsulta INT,
    @IdPromocion INT = NULL
AS
BEGIN

    IF @TipoConsulta = 1
    BEGIN
        SELECT * FROM Promociones;
    END

    IF @TipoConsulta = 2
    BEGIN
        SELECT * FROM Promociones
        WHERE IdPromocion = @IdPromocion;
    END

END;

GO

-- ---- dbo.ConsultarRecolecciones ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ConsultarRecolecciones]
    @TipoConsulta INT,
    @IdRecoleccion INT = NULL
AS
BEGIN

    IF @TipoConsulta = 1
    BEGIN
        SELECT * FROM Recolecciones;
    END

    IF @TipoConsulta = 2
    BEGIN
        SELECT * FROM Recolecciones
        WHERE IdRecoleccion = @IdRecoleccion;
    END

END;

GO

-- ---- dbo.ConsultarServicios ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ConsultarServicios]
	@TipoConsulta INT,
	@IdServicio INT = NULL
AS
BEGIN
	 IF @TipoConsulta = 1
    BEGIN
        SELECT * FROM Servicios;
    END

    IF @TipoConsulta = 2
    BEGIN
        SELECT * FROM Servicios
        WHERE IdServicio = @IdServicio;
    END

END;

GO

-- ---- dbo.ConsultarUsuarios ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[ConsultarUsuarios]
    @TipoConsulta INT,
    @IdUsuario INT = NULL
AS
BEGIN

    IF @TipoConsulta = 1
    BEGIN
        SELECT * FROM Usuarios;
    END

    IF @TipoConsulta = 2
    BEGIN
        SELECT * FROM Usuarios
        WHERE IdUsuario = @IdUsuario;
    END

END;

GO

-- ---- dbo.EliminarCliente ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[EliminarCliente]
    @IdCliente INT
AS
BEGIN

    DELETE FROM Clientes
    WHERE IdCliente = @IdCliente;

END;

GO

-- ---- dbo.EliminarDetallePedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[EliminarDetallePedido]
    @IdDetalle INT
AS
BEGIN

    DELETE FROM DetallePedido
    WHERE IdDetalle = @IdDetalle;

END;

GO

-- ---- dbo.EliminarEmpleado ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[EliminarEmpleado]
    @IdEmpleado INT
AS
BEGIN

    DELETE FROM Empleados
    WHERE IdEmpleado = @IdEmpleado;

END;

GO

-- ---- dbo.EliminarInventario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[EliminarInventario]
    @IdInventario INT
AS
BEGIN

    DELETE FROM Inventario
    WHERE IdInventario = @IdInventario;

END;

GO

-- ---- dbo.EliminarPago ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[EliminarPago]
    @IdPago INT
AS
BEGIN

    DELETE FROM Pagos
    WHERE IdPago = @IdPago;

END;

GO

-- ---- dbo.EliminarPedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[EliminarPedido]
    @IdPedido INT
AS
BEGIN

    DELETE FROM Pedidos
    WHERE IdPedido = @IdPedido;

END;

GO

-- ---- dbo.EliminarPromocion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[EliminarPromocion]
    @IdPromocion INT
AS
BEGIN

    DELETE FROM Promociones
    WHERE IdPromocion = @IdPromocion;

END;

GO

-- ---- dbo.EliminarRecoleccion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[EliminarRecoleccion]
    @IdRecoleccion INT
AS
BEGIN

    DELETE FROM Recolecciones
    WHERE IdRecoleccion = @IdRecoleccion;

END;

GO

-- ---- dbo.EliminarServicio ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[EliminarServicio]
	@IdServicio INT
AS
BEGIN
	DELETE FROM Servicios
	WHERE IdServicio = @IdServicio;
END;

GO

-- ---- dbo.EliminarUsuario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[EliminarUsuario]
    @IdUsuario INT
AS
BEGIN

    DELETE FROM Usuarios
    WHERE IdUsuario = @IdUsuario;

END;

GO

-- ---- dbo.InsertarCliente ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertarCliente]
    @Cedula VARCHAR(20),
    @Nombre VARCHAR(50),
    @Apellidos VARCHAR(100),
    @Telefono VARCHAR(20),
    @Email VARCHAR(150),
    @Direccion VARCHAR(250)
AS
BEGIN

    INSERT INTO Clientes
    (
        Cedula,
        Nombre,
        Apellidos,
        Telefono,
        Email,
        Direccion
    )
    VALUES
    (
        @Cedula,
        @Nombre,
        @Apellidos,
        @Telefono,
        @Email,
        @Direccion
    );

END;

GO

-- ---- dbo.InsertarDetallePedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertarDetallePedido]
    @IdPedido INT,
    @IdServicio INT,
    @Cantidad DECIMAL(10,2),
    @PrecioBase DECIMAL(10,2),
    @MontoAdicional DECIMAL(10,2),
    @Subtotal DECIMAL(10,2)
AS
BEGIN

    INSERT INTO DetallePedido
    (
        IdPedido,
        IdServicio,
        Cantidad,
        PrecioBase,
        MontoAdicional,
        Subtotal
    )
    VALUES
    (
        @IdPedido,
        @IdServicio,
        @Cantidad,
        @PrecioBase,
        @MontoAdicional,
        @Subtotal
    );

END;

GO

-- ---- dbo.InsertarEmpleado ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertarEmpleado]
    @Cedula VARCHAR(20),
    @Nombre VARCHAR(50),
    @Apellidos VARCHAR(100),
    @Telefono VARCHAR(20),
    @Email VARCHAR(150),
    @Cargo VARCHAR(30),
    @FechaIngreso DATE
AS
BEGIN

    INSERT INTO Empleados
    (
        Cedula,
        Nombre,
        Apellidos,
        Telefono,
        Email,
        Cargo,
        FechaIngreso
    )
    VALUES
    (
        @Cedula,
        @Nombre,
        @Apellidos,
        @Telefono,
        @Email,
        @Cargo,
        @FechaIngreso
    );

END;

GO

-- ---- dbo.InsertarInventario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertarInventario]
    @NombreProducto VARCHAR(100),
    @Descripcion VARCHAR(250),
    @Cantidad DECIMAL(10,2),
    @UnidadMedida VARCHAR(20),
    @CantidadMinima DECIMAL(10,2)
AS
BEGIN

    INSERT INTO Inventario
    (
        NombreProducto,
        Descripcion,
        Cantidad,
        UnidadMedida,
        CantidadMinima
    )
    VALUES
    (
        @NombreProducto,
        @Descripcion,
        @Cantidad,
        @UnidadMedida,
        @CantidadMinima
    );

END;

GO

-- ---- dbo.InsertarPago ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertarPago]
    @IdPedido INT,
    @Monto DECIMAL(10,2),
    @MetodoPago VARCHAR(20),
    @EstadoPago VARCHAR(20),
    @Referencia VARCHAR(100)
AS
BEGIN

    INSERT INTO Pagos
    (
        IdPedido,
        Monto,
        MetodoPago,
        EstadoPago,
        Referencia
    )
    VALUES
    (
        @IdPedido,
        @Monto,
        @MetodoPago,
        @EstadoPago,
        @Referencia
    );

END;

GO

-- ---- dbo.InsertarPedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertarPedido]
    @IdCliente INT,
    @FechaEntregaEstimada DATETIME,
    @Estado VARCHAR(20),
    @Total DECIMAL(10,2),
    @Observaciones VARCHAR(300)
AS
BEGIN

    INSERT INTO Pedidos
    (
        IdCliente,
        FechaEntregaEstimada,
        Estado,
        Total,
        Observaciones
    )
    VALUES
    (
        @IdCliente,
        @FechaEntregaEstimada,
        @Estado,
        @Total,
        @Observaciones
    );

END;

GO

-- ---- dbo.InsertarPromocion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertarPromocion]
    @IdServicio INT,
    @NombrePromocion VARCHAR(100),
    @Descripcion VARCHAR(250),
    @PorcentajeDescuento DECIMAL(5,2),
    @FechaInicio DATE,
    @FechaFin DATE
AS
BEGIN

    INSERT INTO Promociones
    (
        IdServicio,
        NombrePromocion,
        Descripcion,
        PorcentajeDescuento,
        FechaInicio,
        FechaFin
    )
    VALUES
    (
        @IdServicio,
        @NombrePromocion,
        @Descripcion,
        @PorcentajeDescuento,
        @FechaInicio,
        @FechaFin
    );

END;

GO

-- ---- dbo.InsertarRecoleccion ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertarRecoleccion]
    @IdPedido INT,
    @Direccion VARCHAR(250),
    @FechaProgramada DATETIME,
    @Estado VARCHAR(20),
    @Observaciones VARCHAR(300)
AS
BEGIN

    INSERT INTO Recolecciones
    (
        IdPedido,
        Direccion,
        FechaProgramada,
        Estado,
        Observaciones
    )
    VALUES
    (
        @IdPedido,
        @Direccion,
        @FechaProgramada,
        @Estado,
        @Observaciones
    );

END;

GO

-- ---- dbo.InsertarServicio ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertarServicio]
	@NombreServicio VARCHAR(100),
	@Descripcion VARCHAR(250),
	@TipoCobro VARCHAR(20),
	@PrecioBase DECIMAL(10,2),
	@CantidadIncluida DECIMAL(10,2),
	@PrecioAdicional DECIMAL(10,2)
AS
BEGIN

	INSERT INTO Servicios
	(
	NombreServicio,
	Descripcion,
	TipoCobro,
	PrecioBase,
	CantidadIncluida,
	PrecioAdicional
	)
	Values
	(
	@NombreServicio,
	@Descripcion,
	@TipoCobro,
	@PrecioBase,
	@CantidadIncluida,
	@PrecioAdicional
	);
	END;

GO

-- ---- dbo.InsertarUsuario ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertarUsuario]
    @NombreUsuario VARCHAR(50),
    @Clave VARCHAR(255),
    @TipoUsuario VARCHAR(20),
    @IdCliente INT,
    @IdEmpleado INT
AS
BEGIN

    INSERT INTO Usuarios
    (
        NombreUsuario,
        Clave,
        TipoUsuario,
        IdCliente,
        IdEmpleado
    )
    VALUES
    (
        @NombreUsuario,
        @Clave,
        @TipoUsuario,
        @IdCliente,
        @IdEmpleado
    );

END;

GO

-- ---- dbo.SP_Reporte_InventarioStock ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Reporte_InventarioStock]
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

-- ---- dbo.SP_Reporte_RendimientoPedidos ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Reporte_RendimientoPedidos]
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

-- ---- dbo.SP_Reporte_TopClientes ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Reporte_TopClientes]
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

-- ---- dbo.SP_Reporte_VentasPorServicio ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Reporte_VentasPorServicio]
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

-- ---- dbo.usp_ValidarLogin ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[usp_ValidarLogin]
    @NombreUsuario VARCHAR(50),
    @Clave VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @IdUsuario INT;
    SELECT @IdUsuario = u.IdUsuario
    FROM dbo.Usuarios AS u
    LEFT JOIN dbo.Clientes AS c ON c.IdCliente = u.IdCliente
    LEFT JOIN dbo.Empleados AS e ON e.IdEmpleado = u.IdEmpleado
    WHERE u.NombreUsuario = @NombreUsuario
      AND u.Clave COLLATE Latin1_General_100_BIN2 = @Clave COLLATE Latin1_General_100_BIN2
      AND DATALENGTH(u.Clave) = DATALENGTH(@Clave)
      AND u.Activo = 1
      AND ((u.TipoUsuario = 'Cliente' AND c.Activo = 1)
        OR (u.TipoUsuario IN ('Empleado', 'Administrador') AND e.Activo = 1));
    IF @IdUsuario IS NOT NULL
    BEGIN
        SELECT CAST(1 AS BIT) AS LoginValido, IdUsuario, NombreUsuario, TipoUsuario,
            ClaveVersion, IdCliente, IdEmpleado, ActivacionPendiente
        FROM dbo.Usuarios WHERE IdUsuario = @IdUsuario;
    END
    ELSE
    BEGIN
        SELECT CAST(0 AS BIT) AS LoginValido, CAST(NULL AS INT) AS IdUsuario,
            CAST(NULL AS VARCHAR(50)) AS NombreUsuario, CAST(NULL AS VARCHAR(20)) AS TipoUsuario,
            CAST(NULL AS INT) AS ClaveVersion, CAST(NULL AS INT) AS IdCliente,
            CAST(NULL AS INT) AS IdEmpleado, CAST(0 AS BIT) AS ActivacionPendiente;
    END;
END;

GO

-- ##########################################################################
-- 7. TRIGGERS
-- ##########################################################################

-- ---- Trigger trg_DetallePedido_ActualizarTotal sobre dbo.DetallePedido ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/* =========================================================
   2. TRIGGER PARA RECALCULAR EL TOTAL DEL PEDIDO
   Se ejecuta al insertar, actualizar o eliminar detalles.
   También impide reducir el total por debajo de lo pagado.
   ========================================================= */

CREATE   TRIGGER [dbo].[trg_DetallePedido_ActualizarTotal]
ON [dbo].[DetallePedido]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PedidosAfectados TABLE
    (
        IdPedido INT PRIMARY KEY
    );

    INSERT INTO @PedidosAfectados (IdPedido)
    SELECT IdPedido FROM inserted
    UNION
    SELECT IdPedido FROM deleted;

    UPDATE p
    SET Total = COALESCE
    (
        (
            SELECT SUM(d.Subtotal)
            FROM dbo.DetallePedido AS d
            WHERE d.IdPedido = p.IdPedido
        ),
        0
    )
    FROM dbo.Pedidos AS p
    INNER JOIN @PedidosAfectados AS a
        ON a.IdPedido = p.IdPedido;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.Pedidos AS p
        INNER JOIN @PedidosAfectados AS a
            ON a.IdPedido = p.IdPedido
        WHERE
        (
            SELECT COALESCE(SUM(pg.Monto), 0)
            FROM dbo.Pagos AS pg
            WHERE pg.IdPedido = p.IdPedido
              AND pg.EstadoPago = 'Pagado'
        ) > p.Total
    )
    BEGIN
        THROW 50001,
            'No se puede reducir el total del pedido por debajo del monto ya pagado.',
            1;
    END;
END;

ALTER TABLE [dbo].[DetallePedido] ENABLE TRIGGER [trg_DetallePedido_ActualizarTotal]
GO

-- ---- Trigger trg_Pagos_ValidarMonto sobre dbo.Pagos ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/* =========================================================
   3. TRIGGER PARA VALIDAR LOS PAGOS
   Permite abonos, pero la suma de pagos confirmados
   no puede superar el total del pedido.
   ========================================================= */

CREATE   TRIGGER [dbo].[trg_Pagos_ValidarMonto]
ON [dbo].[Pagos]
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PedidosAfectados TABLE
    (
        IdPedido INT PRIMARY KEY,
        Total DECIMAL(10,2)
    );

    -- Bloquea los pedidos afectados hasta terminar
    -- la transacción para coordinar pagos concurrentes.
    INSERT INTO @PedidosAfectados (IdPedido, Total)
    SELECT p.IdPedido, p.Total
    FROM dbo.Pedidos AS p WITH (UPDLOCK, HOLDLOCK)
    INNER JOIN
    (
        SELECT IdPedido FROM inserted
        UNION
        SELECT IdPedido FROM deleted
    ) AS a
        ON a.IdPedido = p.IdPedido;

    IF EXISTS
    (
        SELECT 1
        FROM @PedidosAfectados AS a
        WHERE
        (
            SELECT COALESCE(SUM(pg.Monto), 0)
            FROM dbo.Pagos AS pg
            WHERE pg.IdPedido = a.IdPedido
              AND pg.EstadoPago = 'Pagado'
        ) > a.Total
    )
    BEGIN
        THROW 50002,
            'Los pagos confirmados no pueden superar el total del pedido.',
            1;
    END;
END;

ALTER TABLE [dbo].[Pagos] ENABLE TRIGGER [trg_Pagos_ValidarMonto]
GO


-- ---- Reportes avanzados (analisis de crecimiento) ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- REPORTE 5A: Crecimiento mes a mes (tendencia y variación porcentual)
-- Pregunta: ¿estamos vendiendo más que el mes anterior, y a qué ritmo?
-- Técnica: CTE + LAG() para el mes previo + SUM() OVER para el acumulado.
-- ============================================================================
CREATE PROCEDURE dbo.SP_Reporte_CrecimientoMensual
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
CREATE PROCEDURE dbo.SP_Reporte_ParticipacionServicios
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
CREATE PROCEDURE dbo.SP_Reporte_ReincidenciaClientes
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
GO

-- ---- Reportes de estacionalidad y proyeccion (Reporte 6) ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE dbo.SP_Reporte_EstacionalidadMensual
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
GO


-- ---- Reportes de estacionalidad y proyeccion (Reporte 6) ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE dbo.SP_Reporte_ProyeccionTendencia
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
GO


-- ---- Reportes de estacionalidad y proyeccion (Reporte 6) ----
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE dbo.SP_Reporte_DistribucionSemanaHorario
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
GO

PRINT 'Base LavaFacil creada correctamente.';
GO
