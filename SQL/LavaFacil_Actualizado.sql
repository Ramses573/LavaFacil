-- ============================================================================
--  LavaFacil - Script completo actualizado (estructura + datos + programacion)
--  Generado: 2026-11-30 12:56 desde [DESKTOP-EEOH9C5\SQLEXPRESS].[LavaFacil]
--  Tablas: 32 | Procedimientos: 54 | Vistas: 0 | Funciones: 0
--  USO: SSMS > Consulta > Modo SQLCMD, ejecutar sobre una instancia sin la base LavaFacil.
-- ============================================================================
:ON ERROR EXIT
USE [master]
GO
IF DB_ID(N'LavaFacil') IS NULL EXEC(N'CREATE DATABASE [LavaFacil]')
GO
ALTER DATABASE [LavaFacil] SET RECOVERY SIMPLE;
GO
USE [LavaFacil]
GO
IF EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped = 0)
    THROW 50000, 'La base [LavaFacil] ya contiene tablas. Ejecute este script sobre una base vacia.', 1;
GO
SET NOCOUNT ON;
GO

-- ##########################################################################
-- 0. ESQUEMAS
-- ##########################################################################
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'EvidenciaAsistenteFinal20261117') EXEC(N'CREATE SCHEMA [EvidenciaAsistenteFinal20261117]');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'EvidenciaBCPFinal20261117') EXEC(N'CREATE SCHEMA [EvidenciaBCPFinal20261117]');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'EvidenciaConsola') EXEC(N'CREATE SCHEMA [EvidenciaConsola]');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'EvidenciaConsolaFinal') EXEC(N'CREATE SCHEMA [EvidenciaConsolaFinal]');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'EvidenciaSSMS20261104') EXEC(N'CREATE SCHEMA [EvidenciaSSMS20261104]');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'EvidenciaTerminal') EXEC(N'CREATE SCHEMA [EvidenciaTerminal]');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'EvidenciaTerminalCaptura') EXEC(N'CREATE SCHEMA [EvidenciaTerminalCaptura]');
GO

-- ##########################################################################
-- 1. TABLAS (estructura)
-- ##########################################################################
/****** Object:  Table [dbo].[Clientes]    Script Date: 30/11/2026 12:56:30 ******/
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
GO
/****** Object:  Table [dbo].[DetallePedido]    Script Date: 30/11/2026 12:56:33 ******/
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
GO
/****** Object:  Table [dbo].[Empleados]    Script Date: 30/11/2026 12:56:33 ******/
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
GO
/****** Object:  Table [dbo].[Inventario]    Script Date: 30/11/2026 12:56:33 ******/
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
GO
/****** Object:  Table [dbo].[Pagos]    Script Date: 30/11/2026 12:56:35 ******/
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
GO
/****** Object:  Table [dbo].[Pedidos]    Script Date: 30/11/2026 12:56:36 ******/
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
GO
/****** Object:  Table [dbo].[Promociones]    Script Date: 30/11/2026 12:56:36 ******/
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
GO
/****** Object:  Table [dbo].[Recolecciones]    Script Date: 30/11/2026 12:56:37 ******/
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
GO
/****** Object:  Table [dbo].[Servicios]    Script Date: 30/11/2026 12:56:38 ******/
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
GO
/****** Object:  Table [dbo].[Usuarios]    Script Date: 30/11/2026 12:56:38 ******/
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
GO
/****** Object:  Table [EvidenciaBCPFinal20261117].[Clientes]    Script Date: 30/11/2026 12:56:38 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaBCPFinal20261117].[Clientes](
	[IdCliente] [int] IDENTITY(1,1) NOT NULL,
	[Cedula] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Nombre] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Apellidos] [varchar](100) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Telefono] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Email] [varchar](150) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Direccion] [varchar](250) COLLATE Modern_Spanish_CI_AS NULL,
	[FechaRegistro] [datetime] NOT NULL,
	[Activo] [bit] NOT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaBCPFinal20261117].[Pagos]    Script Date: 30/11/2026 12:56:39 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaBCPFinal20261117].[Pagos](
	[IdPago] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[FechaPago] [datetime] NOT NULL,
	[Monto] [decimal](10, 2) NOT NULL,
	[MetodoPago] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[EstadoPago] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Referencia] [varchar](100) COLLATE Modern_Spanish_CI_AS NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaBCPFinal20261117].[Pedidos]    Script Date: 30/11/2026 12:56:39 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaBCPFinal20261117].[Pedidos](
	[IdPedido] [int] IDENTITY(1,1) NOT NULL,
	[IdCliente] [int] NOT NULL,
	[FechaPedido] [datetime] NOT NULL,
	[FechaEntregaEstimada] [datetime] NULL,
	[Estado] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Total] [decimal](10, 2) NOT NULL,
	[Observaciones] [varchar](300) COLLATE Modern_Spanish_CI_AS NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaBCPFinal20261117].[Promociones]    Script Date: 30/11/2026 12:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaBCPFinal20261117].[Promociones](
	[IdPromocion] [int] IDENTITY(1,1) NOT NULL,
	[IdServicio] [int] NULL,
	[NombrePromocion] [varchar](100) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Descripcion] [varchar](250) COLLATE Modern_Spanish_CI_AS NULL,
	[PorcentajeDescuento] [decimal](5, 2) NOT NULL,
	[FechaInicio] [date] NOT NULL,
	[FechaFin] [date] NOT NULL,
	[Activa] [bit] NOT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaBCPFinal20261117].[Servicios]    Script Date: 30/11/2026 12:56:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaBCPFinal20261117].[Servicios](
	[IdServicio] [int] IDENTITY(1,1) NOT NULL,
	[NombreServicio] [varchar](100) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Descripcion] [varchar](250) COLLATE Modern_Spanish_CI_AS NULL,
	[TipoCobro] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[PrecioBase] [decimal](10, 2) NOT NULL,
	[CantidadIncluida] [decimal](10, 2) NOT NULL,
	[PrecioAdicional] [decimal](10, 2) NULL,
	[Activo] [bit] NOT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaConsola].[DetallePedido]    Script Date: 30/11/2026 12:56:44 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [EvidenciaConsola].[DetallePedido](
	[IdDetalle] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[IdServicio] [int] NOT NULL,
	[Cantidad] [decimal](10, 2) NOT NULL,
	[PrecioBase] [decimal](10, 2) NOT NULL,
	[MontoAdicional] [decimal](10, 2) NOT NULL,
	[Subtotal] [decimal](10, 2) NOT NULL
) ON [PRIMARY]
GO
/****** Object:  Table [EvidenciaConsola].[Recolecciones]    Script Date: 30/11/2026 12:56:44 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaConsola].[Recolecciones](
	[IdRecoleccion] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[Direccion] [varchar](250) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[FechaProgramada] [datetime] NOT NULL,
	[Estado] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Observaciones] [varchar](300) COLLATE Modern_Spanish_CI_AS NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaConsola].[Usuarios]    Script Date: 30/11/2026 12:56:46 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaConsola].[Usuarios](
	[IdUsuario] [int] IDENTITY(1,1) NOT NULL,
	[NombreUsuario] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Clave] [varchar](255) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[TipoUsuario] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[IdCliente] [int] NULL,
	[IdEmpleado] [int] NULL,
	[Activo] [bit] NOT NULL,
	[FechaCreacion] [datetime] NOT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaConsolaFinal].[DetallePedido]    Script Date: 30/11/2026 12:56:46 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [EvidenciaConsolaFinal].[DetallePedido](
	[IdDetalle] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[IdServicio] [int] NOT NULL,
	[Cantidad] [decimal](10, 2) NOT NULL,
	[PrecioBase] [decimal](10, 2) NOT NULL,
	[MontoAdicional] [decimal](10, 2) NOT NULL,
	[Subtotal] [decimal](10, 2) NOT NULL
) ON [PRIMARY]
GO
/****** Object:  Table [EvidenciaConsolaFinal].[Recolecciones]    Script Date: 30/11/2026 12:56:46 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaConsolaFinal].[Recolecciones](
	[IdRecoleccion] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[Direccion] [varchar](250) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[FechaProgramada] [datetime] NOT NULL,
	[Estado] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Observaciones] [varchar](300) COLLATE Modern_Spanish_CI_AS NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaConsolaFinal].[Usuarios]    Script Date: 30/11/2026 12:56:49 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaConsolaFinal].[Usuarios](
	[IdUsuario] [int] IDENTITY(1,1) NOT NULL,
	[NombreUsuario] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Clave] [varchar](255) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[TipoUsuario] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[IdCliente] [int] NULL,
	[IdEmpleado] [int] NULL,
	[Activo] [bit] NOT NULL,
	[FechaCreacion] [datetime] NOT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaSSMS20261104].[DetallePedido]    Script Date: 30/11/2026 12:56:49 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [EvidenciaSSMS20261104].[DetallePedido](
	[IdDetalle] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[IdServicio] [int] NOT NULL,
	[Cantidad] [decimal](10, 2) NOT NULL,
	[PrecioBase] [decimal](10, 2) NOT NULL,
	[MontoAdicional] [decimal](10, 2) NOT NULL,
	[Subtotal] [decimal](10, 2) NOT NULL
) ON [PRIMARY]
GO
/****** Object:  Table [EvidenciaSSMS20261104].[Inventario]    Script Date: 30/11/2026 12:56:49 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaSSMS20261104].[Inventario](
	[IdInventario] [int] IDENTITY(1,1) NOT NULL,
	[NombreProducto] [varchar](100) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Descripcion] [varchar](250) COLLATE Modern_Spanish_CI_AS NULL,
	[Cantidad] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[UnidadMedida] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[CantidadMinima] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[FechaActualizacion] [datetime] NOT NULL,
	[Activo] [bit] NOT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaSSMS20261104].[InventarioTexto]    Script Date: 30/11/2026 12:56:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaSSMS20261104].[InventarioTexto](
	[IdInventario] [int] IDENTITY(1,1) NOT NULL,
	[NombreProducto] [varchar](100) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Descripcion] [varchar](250) COLLATE Modern_Spanish_CI_AS NULL,
	[Cantidad] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[UnidadMedida] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[CantidadMinima] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[FechaActualizacion] [datetime] NOT NULL,
	[Activo] [bit] NOT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaSSMS20261104].[Recolecciones]    Script Date: 30/11/2026 12:56:52 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaSSMS20261104].[Recolecciones](
	[IdRecoleccion] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[Direccion] [varchar](250) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[FechaProgramada] [datetime] NOT NULL,
	[Estado] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Observaciones] [varchar](300) COLLATE Modern_Spanish_CI_AS NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaSSMS20261104].[Usuarios]    Script Date: 30/11/2026 12:56:54 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaSSMS20261104].[Usuarios](
	[IdUsuario] [int] IDENTITY(1,1) NOT NULL,
	[NombreUsuario] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Clave] [varchar](255) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[TipoUsuario] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[IdCliente] [int] NULL,
	[IdEmpleado] [int] NULL,
	[Activo] [bit] NOT NULL,
	[FechaCreacion] [datetime] NOT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaTerminal].[DetallePedido]    Script Date: 30/11/2026 12:56:54 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [EvidenciaTerminal].[DetallePedido](
	[IdDetalle] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[IdServicio] [int] NOT NULL,
	[Cantidad] [decimal](10, 2) NOT NULL,
	[PrecioBase] [decimal](10, 2) NOT NULL,
	[MontoAdicional] [decimal](10, 2) NOT NULL,
	[Subtotal] [decimal](10, 2) NOT NULL
) ON [PRIMARY]
GO
/****** Object:  Table [EvidenciaTerminal].[Recolecciones]    Script Date: 30/11/2026 12:56:55 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaTerminal].[Recolecciones](
	[IdRecoleccion] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[Direccion] [varchar](250) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[FechaProgramada] [datetime] NOT NULL,
	[Estado] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Observaciones] [varchar](300) COLLATE Modern_Spanish_CI_AS NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaTerminal].[Usuarios]    Script Date: 30/11/2026 12:57:05 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaTerminal].[Usuarios](
	[IdUsuario] [int] IDENTITY(1,1) NOT NULL,
	[NombreUsuario] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Clave] [varchar](255) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[TipoUsuario] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[IdCliente] [int] NULL,
	[IdEmpleado] [int] NULL,
	[Activo] [bit] NOT NULL,
	[FechaCreacion] [datetime] NOT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaTerminalCaptura].[DetallePedido]    Script Date: 30/11/2026 12:57:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [EvidenciaTerminalCaptura].[DetallePedido](
	[IdDetalle] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[IdServicio] [int] NOT NULL,
	[Cantidad] [decimal](10, 2) NOT NULL,
	[PrecioBase] [decimal](10, 2) NOT NULL,
	[MontoAdicional] [decimal](10, 2) NOT NULL,
	[Subtotal] [decimal](10, 2) NOT NULL
) ON [PRIMARY]
GO
/****** Object:  Table [EvidenciaTerminalCaptura].[Recolecciones]    Script Date: 30/11/2026 12:57:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaTerminalCaptura].[Recolecciones](
	[IdRecoleccion] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[Direccion] [varchar](250) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[FechaProgramada] [datetime] NOT NULL,
	[Estado] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Observaciones] [varchar](300) COLLATE Modern_Spanish_CI_AS NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO
/****** Object:  Table [EvidenciaTerminalCaptura].[Usuarios]    Script Date: 30/11/2026 12:57:08 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
CREATE TABLE [EvidenciaTerminalCaptura].[Usuarios](
	[IdUsuario] [int] IDENTITY(1,1) NOT NULL,
	[NombreUsuario] [varchar](50) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[Clave] [varchar](255) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[TipoUsuario] [varchar](20) COLLATE Modern_Spanish_CI_AS NOT NULL,
	[IdCliente] [int] NULL,
	[IdEmpleado] [int] NULL,
	[Activo] [bit] NOT NULL,
	[FechaCreacion] [datetime] NOT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO

-- ##########################################################################
-- 2. DATOS
-- ##########################################################################
SET IDENTITY_INSERT [dbo].[Clientes] ON 

INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (1007, N'DEMO-CLIENTE-1', N'Cliente Demo 1', N'Datos Ficticios', N'00000000', N'cliente.demo.1@example.test', N'Direccion ficticia del proyecto 1', CAST(N'2026-10-11T20:11:00.753' AS DateTime), 1)
INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (1008, N'DEMO-CLIENTE-2', N'Cliente Demo 2', N'Datos Ficticios', N'00000000', N'cliente.demo.2@example.test', N'Direccion ficticia del proyecto 2', CAST(N'2026-10-11T20:11:00.753' AS DateTime), 1)
INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (1009, N'DEMO-CLIENTE-3', N'Cliente Demo 3', N'Datos Ficticios', N'00000000', N'cliente.demo.3@example.test', N'Direccion ficticia del proyecto 3', CAST(N'2026-10-11T20:11:00.753' AS DateTime), 1)
INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (2001, N'DEMO-P2-C001', N'Ana', N'Vargas Mora', N'70000001', N'ana.p2@example.test', N'Turrialba centro', CAST(N'2026-10-24T08:00:00.000' AS DateTime), 1)
INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (2002, N'DEMO-P2-C002', N'Luis', N'Solano Rojas', N'70000002', N'luis.p2@example.test', N'La Suiza Turrialba', CAST(N'2026-10-24T08:05:00.000' AS DateTime), 1)
INSERT [dbo].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (2003, N'DEMO-P2-C003', N'María', N'Castro Díaz', N'70000003', N'maria.p2@example.test', N'Santa Cruz Turrialba', CAST(N'2026-10-24T08:10:00.000' AS DateTime), 1)
SET IDENTITY_INSERT [dbo].[Clientes] OFF
GO
SET IDENTITY_INSERT [dbo].[DetallePedido] ON 

INSERT [dbo].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (3, 2, 4, CAST(1.00 AS Decimal(10, 2)), CAST(1500.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(1500.00 AS Decimal(10, 2)))
INSERT [dbo].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (4, 3, 5, CAST(1.00 AS Decimal(10, 2)), CAST(2500.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(2500.00 AS Decimal(10, 2)))
INSERT [dbo].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (5, 4, 6, CAST(1.00 AS Decimal(10, 2)), CAST(6000.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6000.00 AS Decimal(10, 2)))
INSERT [dbo].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2001, 2001, 2001, CAST(2.00 AS Decimal(10, 2)), CAST(1800.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(3600.00 AS Decimal(10, 2)))
INSERT [dbo].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2002, 2002, 2002, CAST(1.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)))
INSERT [dbo].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2003, 2003, 2003, CAST(2.00 AS Decimal(10, 2)), CAST(3000.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6000.00 AS Decimal(10, 2)))
SET IDENTITY_INSERT [dbo].[DetallePedido] OFF
GO
SET IDENTITY_INSERT [dbo].[Empleados] ON 

INSERT [dbo].[Empleados] ([IdEmpleado], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Cargo], [FechaIngreso], [Activo]) VALUES (6, N'305430020', N'Jose Ramses', N'Aguilar', N'85992849', N'jm0760195@gmail.com', N'Administrador', CAST(N'2026-10-11' AS Date), 1)
INSERT [dbo].[Empleados] ([IdEmpleado], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Cargo], [FechaIngreso], [Activo]) VALUES (1006, N'DEMO-EMPLEADO-1', N'Empleado Demo 1', N'Datos Ficticios', N'00000000', N'empleado.demo.1@example.test', N'Empleado', CAST(N'2026-10-11' AS Date), 1)
INSERT [dbo].[Empleados] ([IdEmpleado], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Cargo], [FechaIngreso], [Activo]) VALUES (1007, N'DEMO-EMPLEADO-2', N'Empleado Demo 2', N'Datos Ficticios', N'00000000', N'empleado.demo.2@example.test', N'Empleado', CAST(N'2026-10-11' AS Date), 1)
INSERT [dbo].[Empleados] ([IdEmpleado], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Cargo], [FechaIngreso], [Activo]) VALUES (2001, N'DEMO-P2-E001', N'Carlos', N'Jiménez Soto', N'71000001', N'carlos.p2@example.test', N'Empleado', CAST(N'2026-10-24' AS Date), 1)
INSERT [dbo].[Empleados] ([IdEmpleado], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Cargo], [FechaIngreso], [Activo]) VALUES (2002, N'DEMO-P2-E002', N'Sofía', N'Mora López', N'71000002', N'sofia.p2@example.test', N'Empleado', CAST(N'2026-10-24' AS Date), 1)
INSERT [dbo].[Empleados] ([IdEmpleado], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Cargo], [FechaIngreso], [Activo]) VALUES (2003, N'DEMO-P2-E003', N'Daniel', N'Rojas Vega', N'71000003', N'daniel.p2@example.test', N'Administrador', CAST(N'2026-10-24' AS Date), 1)
SET IDENTITY_INSERT [dbo].[Empleados] OFF
GO
SET IDENTITY_INSERT [dbo].[Inventario] ON 

INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (1, N'Detergente demo', N'Datos ficticios del proyecto', CAST(10.00 AS Decimal(10, 2)), N'Litro', CAST(2.00 AS Decimal(10, 2)), CAST(N'2026-10-11T20:11:00.930' AS DateTime), 1)
INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (2, N'Suavizante demo', N'Datos ficticios del proyecto', CAST(10.00 AS Decimal(10, 2)), N'Litro', CAST(2.00 AS Decimal(10, 2)), CAST(N'2026-10-11T20:11:00.933' AS DateTime), 1)
INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (3, N'Bolsas demo 3', N'Datos ficticios del proyecto', CAST(10.00 AS Decimal(10, 2)), N'Unidad', CAST(2.00 AS Decimal(10, 2)), CAST(N'2026-10-11T20:11:00.933' AS DateTime), 1)
INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (2001, N'Detergente lÃ­quido', N'Detergente concentrado', CAST(25.00 AS Decimal(10, 2)), N'Litro', CAST(5.00 AS Decimal(10, 2)), CAST(N'2026-10-24T10:00:00.000' AS DateTime), 1)
INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (2002, N'Suavizante', N'Suavizante floral', CAST(18.00 AS Decimal(10, 2)), N'Litro', CAST(4.00 AS Decimal(10, 2)), CAST(N'2026-10-24T10:00:00.000' AS DateTime), 1)
INSERT [dbo].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (2003, N'Bolsas transparentes', N'Bolsas para entrega', CAST(150.00 AS Decimal(10, 2)), N'Unidad', CAST(30.00 AS Decimal(10, 2)), CAST(N'2026-10-24T10:00:00.000' AS DateTime), 1)
SET IDENTITY_INSERT [dbo].[Inventario] OFF
GO
SET IDENTITY_INSERT [dbo].[Pagos] ON 

INSERT [dbo].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (3, 2, CAST(N'2026-10-11T20:11:00.923' AS DateTime), CAST(1000.00 AS Decimal(10, 2)), N'Efectivo', N'Pendiente', N'DEMO-ENTREGA-PAGO-1')
INSERT [dbo].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (4, 3, CAST(N'2026-10-11T20:11:00.930' AS DateTime), CAST(1000.00 AS Decimal(10, 2)), N'Efectivo', N'Pendiente', N'DEMO-ENTREGA-PAGO-2')
INSERT [dbo].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (5, 4, CAST(N'2026-10-11T20:11:00.930' AS DateTime), CAST(1000.00 AS Decimal(10, 2)), N'Efectivo', N'Pendiente', N'DEMO-ENTREGA-PAGO-3')
INSERT [dbo].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (2001, 2001, CAST(N'2026-10-24T09:05:00.000' AS DateTime), CAST(3600.00 AS Decimal(10, 2)), N'Efectivo', N'Pagado', N'P2-BCP-001')
INSERT [dbo].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (2002, 2002, CAST(N'2026-10-24T09:20:00.000' AS DateTime), CAST(6500.00 AS Decimal(10, 2)), N'SINPE Movil', N'Pagado', N'P2-BCP-002')
INSERT [dbo].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (2003, 2003, CAST(N'2026-10-24T09:35:00.000' AS DateTime), CAST(3000.00 AS Decimal(10, 2)), N'Efectivo', N'Pendiente', N'P2-BCP-003')
SET IDENTITY_INSERT [dbo].[Pagos] OFF
GO
SET IDENTITY_INSERT [dbo].[Pedidos] ON 

INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2, 1007, CAST(N'2026-10-11T20:11:00.757' AS DateTime), CAST(N'2026-10-15T00:00:00.000' AS DateTime), N'Pendiente', CAST(1500.00 AS Decimal(10, 2)), N'Pedido ficticio para entrega del proyecto')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (3, 1008, CAST(N'2026-10-11T20:11:00.760' AS DateTime), CAST(N'2026-10-15T00:00:00.000' AS DateTime), N'Pendiente', CAST(2500.00 AS Decimal(10, 2)), N'Pedido ficticio para entrega del proyecto')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (4, 1009, CAST(N'2026-10-11T20:11:00.760' AS DateTime), CAST(N'2026-10-15T00:00:00.000' AS DateTime), N'Pendiente', CAST(6000.00 AS Decimal(10, 2)), N'Pedido ficticio para entrega del proyecto')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2001, 2001, CAST(N'2026-10-24T09:00:00.000' AS DateTime), CAST(N'2026-10-26T15:00:00.000' AS DateTime), N'Pendiente', CAST(3600.00 AS Decimal(10, 2)), N'Carga BCP Proyecto 2')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2002, 2002, CAST(N'2026-10-24T09:15:00.000' AS DateTime), CAST(N'2026-10-27T16:00:00.000' AS DateTime), N'Recibido', CAST(6500.00 AS Decimal(10, 2)), N'Carga BCP Proyecto 2')
INSERT [dbo].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2003, 2003, CAST(N'2026-10-24T09:30:00.000' AS DateTime), CAST(N'2026-10-28T14:00:00.000' AS DateTime), N'En proceso', CAST(6000.00 AS Decimal(10, 2)), N'Carga BCP Proyecto 2')
SET IDENTITY_INSERT [dbo].[Pedidos] OFF
GO
SET IDENTITY_INSERT [dbo].[Promociones] ON 

INSERT [dbo].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (1, 4, N'Promocion demo 1', N'Datos ficticios del proyecto', CAST(10.00 AS Decimal(5, 2)), CAST(N'2026-10-11' AS Date), CAST(N'2026-10-31' AS Date), 1)
INSERT [dbo].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (2, 5, N'Promocion demo 2', N'Datos ficticios del proyecto', CAST(10.00 AS Decimal(5, 2)), CAST(N'2026-10-11' AS Date), CAST(N'2026-10-31' AS Date), 1)
INSERT [dbo].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (3, 6, N'Promocion demo 3', N'Datos ficticios del proyecto', CAST(10.00 AS Decimal(5, 2)), CAST(N'2026-10-11' AS Date), CAST(N'2026-10-31' AS Date), 1)
INSERT [dbo].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (2001, 2001, N'Bienvenida', N'Descuento para primera compra', CAST(10.00 AS Decimal(5, 2)), CAST(N'2026-10-24' AS Date), CAST(N'2026-12-31' AS Date), 1)
INSERT [dbo].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (2002, 2002, N'Edredón de temporada', N'Promoción de temporada seca', CAST(15.00 AS Decimal(5, 2)), CAST(N'2026-11-01' AS Date), CAST(N'2027-01-31' AS Date), 1)
INSERT [dbo].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (2003, 2003, N'Equipos deportivos', N'Descuento para grupos deportivos', CAST(12.50 AS Decimal(5, 2)), CAST(N'2026-10-24' AS Date), CAST(N'2026-12-15' AS Date), 1)
SET IDENTITY_INSERT [dbo].[Promociones] OFF
GO
SET IDENTITY_INSERT [dbo].[Recolecciones] ON 

INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (1, 2, N'Direccion ficticia 1', CAST(N'2026-10-14T00:00:00.000' AS DateTime), N'Programada', N'Recoleccion ficticia para entrega')
INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2, 3, N'Direccion ficticia 2', CAST(N'2026-10-14T00:00:00.000' AS DateTime), N'Programada', N'Recoleccion ficticia para entrega')
INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (3, 4, N'Direccion ficticia 3', CAST(N'2026-10-14T00:00:00.000' AS DateTime), N'Programada', N'Recoleccion ficticia para entrega')
INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2001, 2001, N'Turrialba centro', CAST(N'2026-10-24T11:00:00.000' AS DateTime), N'Programada', N'Dato de prueba Proyecto 2')
INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2002, 2002, N'La Suiza Turrialba', CAST(N'2026-10-24T11:30:00.000' AS DateTime), N'Recolectada', N'Dato de prueba Proyecto 2')
INSERT [dbo].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2003, 2003, N'Santa Cruz Turrialba', CAST(N'2026-10-24T12:00:00.000' AS DateTime), N'Cancelada', N'Dato de prueba Proyecto 2')
SET IDENTITY_INSERT [dbo].[Recolecciones] OFF
GO
SET IDENTITY_INSERT [dbo].[Servicios] ON 

INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (4, N'Lavado, secado y doblado', N'Servicio de demostracion del proyecto', N'Kilogramo', CAST(1500.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (5, N'Uniformes deportivos', N'Servicio de demostracion del proyecto', N'Uniforme', CAST(2500.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (6, N'Edredones demo 3', N'Servicio de demostracion del proyecto', N'Unidad', CAST(6000.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (2001, N'Lavado estándar', N'Lavado y secado de ropa diaria', N'Kilogramo', CAST(1800.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(900.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (2002, N'Lavado de edredón', N'Lavado especializado de edredones', N'Unidad', CAST(6500.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), 1)
INSERT [dbo].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (2003, N'Lavado de uniformes', N'Tratamiento para uniformes deportivos', N'Uniforme', CAST(3000.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(500.00 AS Decimal(10, 2)), 1)
SET IDENTITY_INSERT [dbo].[Servicios] OFF
GO
SET IDENTITY_INSERT [dbo].[Usuarios] ON 

INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (10, N'ramses.aguilar', N'ramsesaguilar2024', N'Administrador', NULL, 6, 1, CAST(N'2026-10-11T19:42:34.843' AS DateTime))
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (1010, N'demo.entrega.1', N'ramses007', N'Cliente', 1007, NULL, 0, CAST(N'2026-10-11T20:11:00.757' AS DateTime))
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (1011, N'demo.entrega.2', N'ramses007', N'Empleado', NULL, 1006, 0, CAST(N'2026-10-11T20:11:00.757' AS DateTime))
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2001, N'cliente_p2_01', N'DemoTemporal2026!1', N'Cliente', 2001, NULL, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2002, N'empleado_p2_01', N'DemoTemporal2026!2', N'Empleado', NULL, 2001, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [dbo].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2003, N'admin_p2_01', N'DemoTemporal2026!3', N'Administrador', NULL, 2003, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
SET IDENTITY_INSERT [dbo].[Usuarios] OFF
GO
SET IDENTITY_INSERT [EvidenciaBCPFinal20261117].[Clientes] ON 

INSERT [EvidenciaBCPFinal20261117].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (2001, N'DEMO-P2-C001', N'Ana', N'Vargas Mora', N'70000001', N'ana.p2@example.test', N'Turrialba centro', CAST(N'2026-10-24T08:00:00.000' AS DateTime), 1)
INSERT [EvidenciaBCPFinal20261117].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (2002, N'DEMO-P2-C002', N'Luis', N'Solano Rojas', N'70000002', N'luis.p2@example.test', N'La Suiza Turrialba', CAST(N'2026-10-24T08:05:00.000' AS DateTime), 1)
INSERT [EvidenciaBCPFinal20261117].[Clientes] ([IdCliente], [Cedula], [Nombre], [Apellidos], [Telefono], [Email], [Direccion], [FechaRegistro], [Activo]) VALUES (2003, N'DEMO-P2-C003', N'María', N'Castro Díaz', N'70000003', N'maria.p2@example.test', N'Santa Cruz Turrialba', CAST(N'2026-10-24T08:10:00.000' AS DateTime), 1)
SET IDENTITY_INSERT [EvidenciaBCPFinal20261117].[Clientes] OFF
GO
SET IDENTITY_INSERT [EvidenciaBCPFinal20261117].[Pagos] ON 

INSERT [EvidenciaBCPFinal20261117].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (2001, 2001, CAST(N'2026-10-24T09:05:00.000' AS DateTime), CAST(3600.00 AS Decimal(10, 2)), N'Efectivo', N'Pagado', N'P2-BCP-001')
INSERT [EvidenciaBCPFinal20261117].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (2002, 2002, CAST(N'2026-10-24T09:20:00.000' AS DateTime), CAST(6500.00 AS Decimal(10, 2)), N'SINPE Movil', N'Pagado', N'P2-BCP-002')
INSERT [EvidenciaBCPFinal20261117].[Pagos] ([IdPago], [IdPedido], [FechaPago], [Monto], [MetodoPago], [EstadoPago], [Referencia]) VALUES (2003, 2003, CAST(N'2026-10-24T09:35:00.000' AS DateTime), CAST(3000.00 AS Decimal(10, 2)), N'Efectivo', N'Pendiente', N'P2-BCP-003')
SET IDENTITY_INSERT [EvidenciaBCPFinal20261117].[Pagos] OFF
GO
SET IDENTITY_INSERT [EvidenciaBCPFinal20261117].[Pedidos] ON 

INSERT [EvidenciaBCPFinal20261117].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2001, 2001, CAST(N'2026-10-24T09:00:00.000' AS DateTime), CAST(N'2026-10-26T15:00:00.000' AS DateTime), N'Pendiente', CAST(3600.00 AS Decimal(10, 2)), N'Carga BCP Proyecto 2')
INSERT [EvidenciaBCPFinal20261117].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2002, 2002, CAST(N'2026-10-24T09:15:00.000' AS DateTime), CAST(N'2026-10-27T16:00:00.000' AS DateTime), N'Recibido', CAST(6500.00 AS Decimal(10, 2)), N'Carga BCP Proyecto 2')
INSERT [EvidenciaBCPFinal20261117].[Pedidos] ([IdPedido], [IdCliente], [FechaPedido], [FechaEntregaEstimada], [Estado], [Total], [Observaciones]) VALUES (2003, 2003, CAST(N'2026-10-24T09:30:00.000' AS DateTime), CAST(N'2026-10-28T14:00:00.000' AS DateTime), N'En proceso', CAST(6000.00 AS Decimal(10, 2)), N'Carga BCP Proyecto 2')
SET IDENTITY_INSERT [EvidenciaBCPFinal20261117].[Pedidos] OFF
GO
SET IDENTITY_INSERT [EvidenciaBCPFinal20261117].[Promociones] ON 

INSERT [EvidenciaBCPFinal20261117].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (2001, 2001, N'Bienvenida', N'Descuento para primera compra', CAST(10.00 AS Decimal(5, 2)), CAST(N'2026-10-24' AS Date), CAST(N'2026-12-31' AS Date), 1)
INSERT [EvidenciaBCPFinal20261117].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (2002, 2002, N'Edredón de temporada', N'Promoción de temporada seca', CAST(15.00 AS Decimal(5, 2)), CAST(N'2026-11-01' AS Date), CAST(N'2027-01-31' AS Date), 1)
INSERT [EvidenciaBCPFinal20261117].[Promociones] ([IdPromocion], [IdServicio], [NombrePromocion], [Descripcion], [PorcentajeDescuento], [FechaInicio], [FechaFin], [Activa]) VALUES (2003, 2003, N'Equipos deportivos', N'Descuento para grupos deportivos', CAST(12.50 AS Decimal(5, 2)), CAST(N'2026-10-24' AS Date), CAST(N'2026-12-15' AS Date), 1)
SET IDENTITY_INSERT [EvidenciaBCPFinal20261117].[Promociones] OFF
GO
SET IDENTITY_INSERT [EvidenciaBCPFinal20261117].[Servicios] ON 

INSERT [EvidenciaBCPFinal20261117].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (2001, N'Lavado estándar', N'Lavado y secado de ropa diaria', N'Kilogramo', CAST(1800.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(900.00 AS Decimal(10, 2)), 1)
INSERT [EvidenciaBCPFinal20261117].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (2002, N'Lavado de edredón', N'Lavado especializado de edredones', N'Unidad', CAST(6500.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), 1)
INSERT [EvidenciaBCPFinal20261117].[Servicios] ([IdServicio], [NombreServicio], [Descripcion], [TipoCobro], [PrecioBase], [CantidadIncluida], [PrecioAdicional], [Activo]) VALUES (2003, N'Lavado de uniformes', N'Tratamiento para uniformes deportivos', N'Uniforme', CAST(3000.00 AS Decimal(10, 2)), CAST(1.00 AS Decimal(10, 2)), CAST(500.00 AS Decimal(10, 2)), 1)
SET IDENTITY_INSERT [EvidenciaBCPFinal20261117].[Servicios] OFF
GO
SET IDENTITY_INSERT [EvidenciaConsola].[DetallePedido] ON 

INSERT [EvidenciaConsola].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2001, 2001, 2001, CAST(2.00 AS Decimal(10, 2)), CAST(1800.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(3600.00 AS Decimal(10, 2)))
INSERT [EvidenciaConsola].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2002, 2002, 2002, CAST(1.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)))
INSERT [EvidenciaConsola].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2003, 2003, 2003, CAST(2.00 AS Decimal(10, 2)), CAST(3000.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6000.00 AS Decimal(10, 2)))
SET IDENTITY_INSERT [EvidenciaConsola].[DetallePedido] OFF
GO
SET IDENTITY_INSERT [EvidenciaConsola].[Recolecciones] ON 

INSERT [EvidenciaConsola].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2001, 2001, N'Turrialba centro', CAST(N'2026-10-24T11:00:00.000' AS DateTime), N'Programada', N'Dato de prueba Proyecto 2')
INSERT [EvidenciaConsola].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2002, 2002, N'La Suiza Turrialba', CAST(N'2026-10-24T11:30:00.000' AS DateTime), N'Recolectada', N'Dato de prueba Proyecto 2')
INSERT [EvidenciaConsola].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2003, 2003, N'Santa Cruz Turrialba', CAST(N'2026-10-24T12:00:00.000' AS DateTime), N'Cancelada', N'Dato de prueba Proyecto 2')
SET IDENTITY_INSERT [EvidenciaConsola].[Recolecciones] OFF
GO
SET IDENTITY_INSERT [EvidenciaConsola].[Usuarios] ON 

INSERT [EvidenciaConsola].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2001, N'cliente_p2_01', N'DemoTemporal2026!1', N'Cliente', 2001, NULL, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [EvidenciaConsola].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2002, N'empleado_p2_01', N'DemoTemporal2026!2', N'Empleado', NULL, 2001, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [EvidenciaConsola].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2003, N'admin_p2_01', N'DemoTemporal2026!3', N'Administrador', NULL, 2003, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
SET IDENTITY_INSERT [EvidenciaConsola].[Usuarios] OFF
GO
SET IDENTITY_INSERT [EvidenciaConsolaFinal].[DetallePedido] ON 

INSERT [EvidenciaConsolaFinal].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2001, 2001, 2001, CAST(2.00 AS Decimal(10, 2)), CAST(1800.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(3600.00 AS Decimal(10, 2)))
INSERT [EvidenciaConsolaFinal].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2002, 2002, 2002, CAST(1.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)))
INSERT [EvidenciaConsolaFinal].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2003, 2003, 2003, CAST(2.00 AS Decimal(10, 2)), CAST(3000.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6000.00 AS Decimal(10, 2)))
SET IDENTITY_INSERT [EvidenciaConsolaFinal].[DetallePedido] OFF
GO
SET IDENTITY_INSERT [EvidenciaConsolaFinal].[Recolecciones] ON 

INSERT [EvidenciaConsolaFinal].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2001, 2001, N'Turrialba centro', CAST(N'2026-10-24T11:00:00.000' AS DateTime), N'Programada', N'Dato de prueba Proyecto 2')
INSERT [EvidenciaConsolaFinal].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2002, 2002, N'La Suiza Turrialba', CAST(N'2026-10-24T11:30:00.000' AS DateTime), N'Recolectada', N'Dato de prueba Proyecto 2')
INSERT [EvidenciaConsolaFinal].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2003, 2003, N'Santa Cruz Turrialba', CAST(N'2026-10-24T12:00:00.000' AS DateTime), N'Cancelada', N'Dato de prueba Proyecto 2')
SET IDENTITY_INSERT [EvidenciaConsolaFinal].[Recolecciones] OFF
GO
SET IDENTITY_INSERT [EvidenciaConsolaFinal].[Usuarios] ON 

INSERT [EvidenciaConsolaFinal].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2001, N'cliente_p2_01', N'DemoTemporal2026!1', N'Cliente', 2001, NULL, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [EvidenciaConsolaFinal].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2002, N'empleado_p2_01', N'DemoTemporal2026!2', N'Empleado', NULL, 2001, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [EvidenciaConsolaFinal].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2003, N'admin_p2_01', N'DemoTemporal2026!3', N'Administrador', NULL, 2003, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
SET IDENTITY_INSERT [EvidenciaConsolaFinal].[Usuarios] OFF
GO
SET IDENTITY_INSERT [EvidenciaSSMS20261104].[DetallePedido] ON 

INSERT [EvidenciaSSMS20261104].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2001, 2001, 2001, CAST(2.00 AS Decimal(10, 2)), CAST(1800.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(3600.00 AS Decimal(10, 2)))
INSERT [EvidenciaSSMS20261104].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2002, 2002, 2002, CAST(1.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)))
INSERT [EvidenciaSSMS20261104].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2003, 2003, 2003, CAST(2.00 AS Decimal(10, 2)), CAST(3000.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6000.00 AS Decimal(10, 2)))
SET IDENTITY_INSERT [EvidenciaSSMS20261104].[DetallePedido] OFF
GO
SET IDENTITY_INSERT [EvidenciaSSMS20261104].[Inventario] ON 

INSERT [EvidenciaSSMS20261104].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (1, N'Detergente lÃ­quido', N'Detergente concentrado', N'25.00', N'Litro', N'5.00', CAST(N'2026-10-24T10:00:00.000' AS DateTime), 1)
INSERT [EvidenciaSSMS20261104].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (2, N'Suavizante', N'Suavizante floral', N'18.00', N'Litro', N'4.00', CAST(N'2026-10-24T10:00:00.000' AS DateTime), 1)
INSERT [EvidenciaSSMS20261104].[Inventario] ([IdInventario], [NombreProducto], [Descripcion], [Cantidad], [UnidadMedida], [CantidadMinima], [FechaActualizacion], [Activo]) VALUES (3, N'Bolsas transparentes', N'Bolsas para entrega', N'150.00', N'Unidad', N'30.00', CAST(N'2026-10-24T10:00:00.000' AS DateTime), 1)
SET IDENTITY_INSERT [EvidenciaSSMS20261104].[Inventario] OFF
GO
SET IDENTITY_INSERT [EvidenciaSSMS20261104].[Recolecciones] ON 

INSERT [EvidenciaSSMS20261104].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2001, 2001, N'Turrialba centro', CAST(N'2026-10-24T11:00:00.000' AS DateTime), N'Programada', N'Dato de prueba Proyecto 2')
INSERT [EvidenciaSSMS20261104].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2002, 2002, N'La Suiza Turrialba', CAST(N'2026-10-24T11:30:00.000' AS DateTime), N'Recolectada', N'Dato de prueba Proyecto 2')
INSERT [EvidenciaSSMS20261104].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2003, 2003, N'Santa Cruz Turrialba', CAST(N'2026-10-24T12:00:00.000' AS DateTime), N'Cancelada', N'Dato de prueba Proyecto 2')
SET IDENTITY_INSERT [EvidenciaSSMS20261104].[Recolecciones] OFF
GO
SET IDENTITY_INSERT [EvidenciaSSMS20261104].[Usuarios] ON 

INSERT [EvidenciaSSMS20261104].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2001, N'cliente_p2_01', N'DemoTemporal2026!1', N'Cliente', 2001, NULL, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [EvidenciaSSMS20261104].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2002, N'empleado_p2_01', N'DemoTemporal2026!2', N'Empleado', NULL, 2001, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [EvidenciaSSMS20261104].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2003, N'admin_p2_01', N'DemoTemporal2026!3', N'Administrador', NULL, 2003, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
SET IDENTITY_INSERT [EvidenciaSSMS20261104].[Usuarios] OFF
GO
SET IDENTITY_INSERT [EvidenciaTerminal].[DetallePedido] ON 

INSERT [EvidenciaTerminal].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2001, 2001, 2001, CAST(2.00 AS Decimal(10, 2)), CAST(1800.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(3600.00 AS Decimal(10, 2)))
INSERT [EvidenciaTerminal].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2002, 2002, 2002, CAST(1.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6500.00 AS Decimal(10, 2)))
INSERT [EvidenciaTerminal].[DetallePedido] ([IdDetalle], [IdPedido], [IdServicio], [Cantidad], [PrecioBase], [MontoAdicional], [Subtotal]) VALUES (2003, 2003, 2003, CAST(2.00 AS Decimal(10, 2)), CAST(3000.00 AS Decimal(10, 2)), CAST(0.00 AS Decimal(10, 2)), CAST(6000.00 AS Decimal(10, 2)))
SET IDENTITY_INSERT [EvidenciaTerminal].[DetallePedido] OFF
GO
SET IDENTITY_INSERT [EvidenciaTerminal].[Recolecciones] ON 

INSERT [EvidenciaTerminal].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2001, 2001, N'Turrialba centro', CAST(N'2026-10-24T11:00:00.000' AS DateTime), N'Programada', N'Dato de prueba Proyecto 2')
INSERT [EvidenciaTerminal].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2002, 2002, N'La Suiza Turrialba', CAST(N'2026-10-24T11:30:00.000' AS DateTime), N'Recolectada', N'Dato de prueba Proyecto 2')
INSERT [EvidenciaTerminal].[Recolecciones] ([IdRecoleccion], [IdPedido], [Direccion], [FechaProgramada], [Estado], [Observaciones]) VALUES (2003, 2003, N'Santa Cruz Turrialba', CAST(N'2026-10-24T12:00:00.000' AS DateTime), N'Cancelada', N'Dato de prueba Proyecto 2')
SET IDENTITY_INSERT [EvidenciaTerminal].[Recolecciones] OFF
GO
SET IDENTITY_INSERT [EvidenciaTerminal].[Usuarios] ON 

INSERT [EvidenciaTerminal].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2001, N'cliente_p2_01', N'DemoTemporal2026!1', N'Cliente', 2001, NULL, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [EvidenciaTerminal].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2002, N'empleado_p2_01', N'DemoTemporal2026!2', N'Empleado', NULL, 2001, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [EvidenciaTerminal].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2003, N'admin_p2_01', N'DemoTemporal2026!3', N'Administrador', NULL, 2003, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
SET IDENTITY_INSERT [EvidenciaTerminal].[Usuarios] OFF
GO
SET IDENTITY_INSERT [EvidenciaTerminalCaptura].[Usuarios] ON 

INSERT [EvidenciaTerminalCaptura].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2001, N'cliente_p2_01', N'DemoTemporal2026!1', N'Cliente', 2001, NULL, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [EvidenciaTerminalCaptura].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2002, N'empleado_p2_01', N'DemoTemporal2026!2', N'Empleado', NULL, 2001, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
INSERT [EvidenciaTerminalCaptura].[Usuarios] ([IdUsuario], [NombreUsuario], [Clave], [TipoUsuario], [IdCliente], [IdEmpleado], [Activo], [FechaCreacion]) VALUES (2003, N'admin_p2_01', N'DemoTemporal2026!3', N'Administrador', NULL, 2003, 1, CAST(N'2026-10-24T10:10:00.000' AS DateTime))
SET IDENTITY_INSERT [EvidenciaTerminalCaptura].[Usuarios] OFF
GO

-- ##########################################################################
-- 3. CLAVES FORANEAS
-- ##########################################################################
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
ALTER TABLE [dbo].[Promociones]  WITH CHECK ADD  CONSTRAINT [FK_Promociones_Servicios] FOREIGN KEY([IdServicio])
REFERENCES [dbo].[Servicios] ([IdServicio])
ALTER TABLE [dbo].[Promociones] CHECK CONSTRAINT [FK_Promociones_Servicios]
GO
ALTER TABLE [dbo].[Recolecciones]  WITH CHECK ADD  CONSTRAINT [FK_Recolecciones_Pedidos] FOREIGN KEY([IdPedido])
REFERENCES [dbo].[Pedidos] ([IdPedido])
ALTER TABLE [dbo].[Recolecciones] CHECK CONSTRAINT [FK_Recolecciones_Pedidos]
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
-- 3b. TRIGGERS
-- ##########################################################################
/****** Object:  Trigger [dbo].[trg_DetallePedido_ActualizarTotal]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  Trigger [dbo].[trg_Pagos_ValidarMonto]    Script Date: 30/11/2026 12:57:40 ******/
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

-- ##########################################################################
-- 4. PROCEDIMIENTOS ALMACENADOS
-- ##########################################################################
/****** Object:  StoredProcedure [dbo].[ActualizarCliente]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  StoredProcedure [dbo].[ActualizarDetallePedido]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  StoredProcedure [dbo].[ActualizarEmpleado]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  StoredProcedure [dbo].[ActualizarInventario]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  StoredProcedure [dbo].[ActualizarPago]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  StoredProcedure [dbo].[ActualizarPedido]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  StoredProcedure [dbo].[ActualizarPromocion]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  StoredProcedure [dbo].[ActualizarRecoleccion]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  StoredProcedure [dbo].[ActualizarServicio]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  StoredProcedure [dbo].[ActualizarUsuario]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  StoredProcedure [dbo].[app_ActualizarPerfil]    Script Date: 30/11/2026 12:57:40 ******/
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
/****** Object:  StoredProcedure [dbo].[app_Autorizar]    Script Date: 30/11/2026 12:57:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Procedimiento de autorización del aplicativo LavaFacil.
-- Valida el estado y los permisos de la cuenta en cada operación.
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
/****** Object:  StoredProcedure [dbo].[app_ConsultarClientes]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[app_ConsultarPerfil]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[app_ConsultarServicios]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[app_CrearAdministradorInicial]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[app_EstadoInicial]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[app_RegistrarCliente]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[app_Resumen]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[ConsultarClientes]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[ConsultarDetallePedido]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[ConsultarEmpleados]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[ConsultarInventario]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[ConsultarPagos]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[ConsultarPedidos]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[ConsultarPromociones]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[ConsultarRecolecciones]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[ConsultarServicios]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[ConsultarUsuarios]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[EliminarCliente]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[EliminarDetallePedido]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[EliminarEmpleado]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[EliminarInventario]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[EliminarPago]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[EliminarPedido]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[EliminarPromocion]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[EliminarRecoleccion]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[EliminarServicio]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[EliminarUsuario]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[InsertarCliente]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[InsertarDetallePedido]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[InsertarEmpleado]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[InsertarInventario]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[InsertarPago]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[InsertarPedido]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[InsertarPromocion]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[InsertarRecoleccion]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[InsertarServicio]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[InsertarUsuario]    Script Date: 30/11/2026 12:57:41 ******/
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
/****** Object:  StoredProcedure [dbo].[SP_Reporte_InventarioStock]    Script Date: 30/11/2026 12:57:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO
CREATE PROCEDURE [dbo].[SP_Reporte_InventarioStock]
    @UmbralAlerta INT = 10
AS
BEGIN
    SET NOCOUNT ON;

    SET @UmbralAlerta = ISNULL(@UmbralAlerta, 10);

    SELECT 
        i.IdInventario,
        i.NombreProducto AS Insumo,
        i.Cantidad AS StockActual,
        i.UnidadMedida,
        i.CantidadMinima AS StockMinimo,
        i.FechaActualizacion,
        CASE 
            WHEN i.Cantidad <= @UmbralAlerta THEN 'ALERTA: STOCK BAJO'
            ELSE 'Ã“PTIMO'
        END AS EstadoStock
    FROM dbo.Inventario i
    ORDER BY i.Cantidad ASC;
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Reporte_RendimientoPedidos]    Script Date: 30/11/2026 12:57:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO
CREATE PROCEDURE [dbo].[SP_Reporte_RendimientoPedidos]
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @FechaInicio = ISNULL(@FechaInicio, '2025-01-01');
    SET @FechaFin = ISNULL(@FechaFin, GETDATE());

    SELECT 
        p.Estado,
        COUNT(p.IdPedido) AS CantidadPedidos,
        ISNULL(SUM(p.Total), 0.00) AS ValorTotalPedidos,
        ISNULL(AVG(p.Total), 0.00) AS PromedioValorPedido,
        MIN(p.FechaPedido) AS PrimerPedidoEnRango,
        MAX(p.FechaPedido) AS UltimoPedidoEnRango
    FROM dbo.Pedidos p
    WHERE p.FechaPedido BETWEEN @FechaInicio AND @FechaFin
    GROUP BY p.Estado
    ORDER BY CantidadPedidos DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Reporte_TopClientes]    Script Date: 30/11/2026 12:57:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO
CREATE PROCEDURE [dbo].[SP_Reporte_TopClientes]
    @TopN INT = 10,
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @TopN = ISNULL(@TopN, 10);
    SET @FechaInicio = ISNULL(@FechaInicio, '2025-01-01');
    SET @FechaFin = ISNULL(@FechaFin, GETDATE());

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
    WHERE p.FechaPedido BETWEEN @FechaInicio AND @FechaFin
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
/****** Object:  StoredProcedure [dbo].[SP_Reporte_VentasPorServicio]    Script Date: 30/11/2026 12:57:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO
CREATE PROCEDURE [dbo].[SP_Reporte_VentasPorServicio]
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @FechaInicio = ISNULL(@FechaInicio, '2025-01-01');
    SET @FechaFin = ISNULL(@FechaFin, GETDATE());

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
        AND p.FechaPedido BETWEEN @FechaInicio AND @FechaFin
    GROUP BY 
        s.IdServicio, 
        s.NombreServicio, 
        s.TipoCobro, 
        s.PrecioBase
    ORDER BY 
        IngresoTotalGenerado DESC, TotalCantidadVendida DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[usp_ValidarLogin]    Script Date: 30/11/2026 12:57:41 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/* =========================================================
   1. PROCEDIMIENTO DE VALIDACION DE LOGIN
   Devuelve una fila con LoginValido = 1 o 0.
   No devuelve la clave.
   ========================================================= */

CREATE   PROCEDURE [dbo].[usp_ValidarLogin]
    @NombreUsuario VARCHAR(50),
    @Clave VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @IdUsuario INT;

    SELECT @IdUsuario = u.IdUsuario
    FROM dbo.Usuarios AS u
    LEFT JOIN dbo.Clientes AS c
        ON c.IdCliente = u.IdCliente
    LEFT JOIN dbo.Empleados AS e
        ON e.IdEmpleado = u.IdEmpleado
    WHERE u.NombreUsuario = @NombreUsuario
      AND u.Clave COLLATE Latin1_General_100_BIN2
          = @Clave COLLATE Latin1_General_100_BIN2
      AND DATALENGTH(u.Clave) = DATALENGTH(@Clave)
      AND u.Activo = 1
      AND
      (
          (u.TipoUsuario = 'Cliente' AND c.Activo = 1)
          OR
          (u.TipoUsuario IN ('Empleado', 'Administrador')
           AND e.Activo = 1)
      );

    IF @IdUsuario IS NOT NULL
    BEGIN
        SELECT
            CAST(1 AS BIT) AS LoginValido,
            IdUsuario,
            NombreUsuario,
            TipoUsuario,
            IdCliente,
            IdEmpleado
        FROM dbo.Usuarios
        WHERE IdUsuario = @IdUsuario;
    END
    ELSE
    BEGIN
        SELECT
            CAST(0 AS BIT) AS LoginValido,
            CAST(NULL AS INT) AS IdUsuario,
            CAST(NULL AS VARCHAR(50)) AS NombreUsuario,
            CAST(NULL AS VARCHAR(20)) AS TipoUsuario,
            CAST(NULL AS INT) AS IdCliente,
            CAST(NULL AS INT) AS IdEmpleado;
    END;
END;
GO

PRINT 'Script LavaFacil ejecutado correctamente.';
GO
