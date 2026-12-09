-- ============================================================================
-- LavaFacil - Proyecto 3: Índices de apoyo para reportes y consultas frecuentes
-- Idempotente: se puede ejecutar varias veces sin error.
--
-- Motivo: SQL Server no crea índices automáticamente en columnas de llave
-- foránea. Sin ellos, los reportes y los listados hacen recorridos completos
-- (table scan) sobre Pedidos, DetallePedido, Pagos, etc.
-- ============================================================================

USE [LavaFacil]
GO

SET NOCOUNT ON;
GO

-- ---- Pedidos: filtros por cliente, fecha y estado ----
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Pedidos_IdCliente_FechaPedido' AND object_id = OBJECT_ID('dbo.Pedidos'))
    CREATE NONCLUSTERED INDEX IX_Pedidos_IdCliente_FechaPedido ON dbo.Pedidos (IdCliente, FechaPedido);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Pedidos_FechaPedido' AND object_id = OBJECT_ID('dbo.Pedidos'))
    CREATE NONCLUSTERED INDEX IX_Pedidos_FechaPedido ON dbo.Pedidos (FechaPedido);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Pedidos_Estado' AND object_id = OBJECT_ID('dbo.Pedidos'))
    CREATE NONCLUSTERED INDEX IX_Pedidos_Estado ON dbo.Pedidos (Estado);
GO

-- ---- DetallePedido: reporte de ventas por servicio y detalle de pedido ----
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_DetallePedido_IdPedido' AND object_id = OBJECT_ID('dbo.DetallePedido'))
    CREATE NONCLUSTERED INDEX IX_DetallePedido_IdPedido ON dbo.DetallePedido (IdPedido);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_DetallePedido_IdServicio' AND object_id = OBJECT_ID('dbo.DetallePedido'))
    CREATE NONCLUSTERED INDEX IX_DetallePedido_IdServicio ON dbo.DetallePedido (IdServicio);
GO

-- ---- Pagos y recolecciones por pedido ----
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Pagos_IdPedido' AND object_id = OBJECT_ID('dbo.Pagos'))
    CREATE NONCLUSTERED INDEX IX_Pagos_IdPedido ON dbo.Pagos (IdPedido);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Recolecciones_IdPedido' AND object_id = OBJECT_ID('dbo.Recolecciones'))
    CREATE NONCLUSTERED INDEX IX_Recolecciones_IdPedido ON dbo.Recolecciones (IdPedido);
GO

-- ---- Promociones por servicio ----
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Promociones_IdServicio' AND object_id = OBJECT_ID('dbo.Promociones'))
    CREATE NONCLUSTERED INDEX IX_Promociones_IdServicio ON dbo.Promociones (IdServicio);
GO

-- ---- Usuarios: relación con cliente y empleado ----
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Usuarios_IdCliente' AND object_id = OBJECT_ID('dbo.Usuarios'))
    CREATE NONCLUSTERED INDEX IX_Usuarios_IdCliente ON dbo.Usuarios (IdCliente);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Usuarios_IdEmpleado' AND object_id = OBJECT_ID('dbo.Usuarios'))
    CREATE NONCLUSTERED INDEX IX_Usuarios_IdEmpleado ON dbo.Usuarios (IdEmpleado);
GO

-- ---- Correo: búsqueda por pedido o pago ----
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_CorreoEnvios_IdPedido' AND object_id = OBJECT_ID('dbo.CorreoEnvios'))
    CREATE NONCLUSTERED INDEX IX_CorreoEnvios_IdPedido ON dbo.CorreoEnvios (IdPedido);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_CorreoEnvios_IdPago' AND object_id = OBJECT_ID('dbo.CorreoEnvios'))
    CREATE NONCLUSTERED INDEX IX_CorreoEnvios_IdPago ON dbo.CorreoEnvios (IdPago);
GO

PRINT 'Índices de apoyo del Proyecto 3 verificados en la base [LavaFacil].';
GO
