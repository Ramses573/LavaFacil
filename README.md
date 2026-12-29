# LavaFácil

**Aplicación web para gestionar el servicio de una lavandería**, desde el pedido y la recolección hasta el pago, el control de inventario y los reportes. Proyecto en equipo de Bases de Datos Avanzadas.

## Qué problema resuelve

Cuando los pedidos, las recolecciones y los pagos se registran por separado, cuesta saber qué falta recoger, cuánto se ha cobrado y cuándo hay que reponer insumos. LavaFácil reúne esa operación en un solo sistema y usa los mismos datos para analizar ventas, inventario y demanda.

## Capturas

| Importación de empleados en SSMS · Ramsés | Carga de servicios por BCP · Rachel |
| --- | --- |
| ![Vista previa de los registros de prueba de empleados en el asistente de SQL Server](Proyecto2/05-Capturas/Finales_20261117/Asistente_Empleados_02_VistaPrevia.png) | ![Carga de servicios por BCP y conteo de tres filas con SQLCMD](Proyecto2/05-Capturas/Finales_20261117/BCP_Servicios_Terminal_Real.png) |

## Cómo usé SQL Server

- **Modelo de operación.** La base relaciona clientes, pedidos y sus detalles con servicios, recolecciones y pagos. También registra empleados, usuarios, promociones e inventario.
- **Reglas en la base.** El esquema incluye restricciones, procedimientos almacenados y triggers. La API GraphQL en ASP.NET Core con Hot Chocolate llama a procedimientos almacenados y usa roles de SQL Server para distinguir el acceso de invitados, clientes y empleados.
- **Carga y verificación.** Importamos archivos CSV por dos vías, el asistente de SSMS y BCP. Coordinamos el orden para cargar primero los registros de los que dependían otras tablas y verificamos los resultados en SQL Server.

[Script de estructura y carga](Proyecto2/01-Script/00_LavaFacil_Proyecto2_ENTREGA_FINAL.sql) · [Guía de carga masiva](Proyecto2/04-Documentacion/GUIA_CARGA_MASIVA.md)

## Alta disponibilidad con SQL Server Database Mirroring

La configuración del laboratorio contemplaba dos instancias de SQL Server. La **principal** atendía las operaciones de LavaFácil y enviaba los cambios del registro de transacciones a la **espejo**. La cadena de conexión de la aplicación identificaba ambas instancias mediante `Data Source` y `Failover Partner`, para que el cliente pudiera conectarse al nuevo principal si SQL Server cambiaba los roles.

El panel **Estado de servidores** separaba el diagnóstico de cada instancia de la comprobación de la base que usaba LavaFácil:

1. Abría una conexión directa a `master` en cada instancia, sin redirección al compañero. Consultaba el rol y el estado de sincronización desde los metadatos de SQL Server.
2. Abría una tercera conexión con la configuración de la aplicación para identificar qué instancia atendía la base `LavaFacil`. El panel avisaba si detectaba un cambio.
3. Si una instancia dejaba de responder, mostraba el último rol confirmado con su fecha, o «Desconocido» si faltaban datos. Una falta de respuesta podía deberse a la red, a SQL Server o a la autenticación.

El monitor usaba consultas de solo lectura. **SQL Server gestionaba el mirroring y la conmutación**. Probamos diez escenarios simulados, entre ellos roles intercambiados, réplica suspendida y pérdida de conectividad. En una base local de QA, verificamos que solo el administrador recibiera la topología y que SQL Express sin mirroring mostrara un rol desconocido. También realizamos una prueba de conmutación real entre los equipos del laboratorio. La entrega posterior de carga masiva y GraphQL usó una sola instancia.

[Diseño y pruebas del monitor](Documentos/Monitor_Servidores.md) · [Configuración del Proyecto 2](Proyecto2/README.md)

## Mi aporte · Ramses573

- **Importación con SSMS.** Me encargué de los CSV y la carga de Empleados, Inventario, Usuarios, Recolecciones y DetallePedido. Documenté las verificaciones y las incidencias encontradas durante las pruebas. [Cambios y evidencias](https://github.com/Ramses573/LavaFacil/commit/4266cd5)
- **Monitor de SQL Server.** Trabajé en el diagnóstico de conectividad y en la visualización del rol y la sincronización de las instancias desde el panel administrativo. [Cambios del monitor](https://github.com/Ramses573/LavaFacil/commit/70d376f)
- **Validación de GraphQL.** Preparé pruebas para el catálogo de operaciones y corregí problemas de formatos de fecha, restricciones y permisos. [Pruebas y correcciones](https://github.com/Ramses573/LavaFacil/commit/f2fc624)
- **Reportes e inventario.** Implementé el reporte de estacionalidad y proyección semanal en SQL, API y aplicación. También trabajé en el panel de reposición de stock. [Reporte de demanda](https://github.com/Ramses573/LavaFacil/commit/82ed8a7) · [Panel de stock](https://github.com/Ramses573/LavaFacil/commit/9da0384)

## Dónde explorar el proyecto

- [Aplicación web](LavaFacil.Web/)
- [API GraphQL y preparación de SQL Server](Proyecto2/README.md)
- [Demostración de la aplicación y los reportes](DOCS/GUION_DEMOSTRACION_PROYECTO3.md)
- [Conexión de Power BI](DOCS/CONEXION_POWERBI.md)
