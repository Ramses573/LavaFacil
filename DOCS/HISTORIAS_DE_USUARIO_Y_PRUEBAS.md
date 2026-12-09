# Historias de usuario y prueba del flujo completo — LavaFácil

Documento de apoyo para la entrega y la demostración del **Proyecto 3**
(TI-156). Reúne las historias de usuario del sistema y una lista de
verificación para probar el flujo completo de punta a punta, incluyendo los
4 reportes y la exportación a CSV.

---

## 1. Alcance

| Aspecto | Detalle |
|---|---|
| Aplicación | SPA estática (`wwwroot/`) + minimal API (`/api/*`) |
| Base de datos | SQL Server, base `LavaFacil` (14 tablas, 110 procedimientos) |
| Autenticación | Cookie de sesión + token CSRF (`X-CSRF-TOKEN`) |
| Roles | Cliente, Empleado, Administrador |
| Reportes | 4 procedimientos + página `#reportes` (SVG + CSV) + `LavaFacil.pbix` |

El frontend **nunca** abre conexión a SQL Server: todo pasa por `/api/*`.
La lógica de negocio y la autorización viven en los procedimientos
almacenados (`app_Autorizar`, `app_ExigirAdministrador`).

---

## 2. Roles y cuentas de prueba

| Rol | Cómo se crea | Alcance |
|---|---|---|
| Administrador | Pantalla de primer arranque (`/api/first-account`) o mantenimiento de usuarios | Todo, incluidos usuarios, empresa y cuentas de cliente |
| Empleado | Mantenimiento de empleados / usuarios (solo administrador) | Operación: pedidos, clientes, inventario, promociones, recolecciones, pagos, reportes |
| Cliente | Registro público `#registro` + verificación por correo, o cuenta creada por el administrador | Catálogo, sus pedidos, su perfil y su clave |

> Los usuarios creados por `01_Script_Base_Datos/LavaFacil_Final.sql` usan la
> clave de demostración `LavaFacil2026!`.

---

## 3. Historias de usuario

### Acceso y cuenta

**HU-01 — Registro de cliente**
Como visitante quiero crear una cuenta con mis datos para pedir servicios en línea.
- El formulario pide cédula, nombre, apellidos, teléfono, correo, dirección (opcional), usuario y clave.
- La clave exige mínimo 10 caracteres y debe coincidir con la confirmación.
- Cédula, correo y usuario duplicados se rechazan con mensaje claro.
- Al crear la cuenta se envía un código de 6 dígitos al correo.

**HU-02 — Verificación del correo**
Como cliente nuevo quiero confirmar mi correo con un código para activar la cuenta.
- El código tiene 6 dígitos y vence a los 30 minutos.
- "Reenviar código" genera uno nuevo e invalida el anterior.
- Un código incorrecto o vencido muestra error sin bloquear la cuenta.

**HU-03 — Inicio y cierre de sesión**
Como usuario quiero entrar y salir de forma segura.
- Credenciales inválidas muestran "Usuario o contraseña incorrectos".
- Tras iniciar sesión se muestra la pantalla principal según el rol.
- Cerrar sesión borra la cookie y vuelve a `#inicio`.

**HU-04 — Recuperación de contraseña**
Como usuario que olvidó su clave quiero recuperarla por correo.
- `#recuperar` envía un enlace/código solo si el correo existe (sin revelarlo).
- El enlace permite definir una clave nueva y luego iniciar sesión con ella.

**HU-05 — Cambio de contraseña**
Como usuario autenticado quiero cambiar mi clave desde mi perfil.
- Se exige la clave actual.
- La clave nueva tiene mínimo 10 caracteres y confirmación.
- Al guardar se cierra la sesión y se pide iniciar de nuevo.

**HU-06 — Personalización del perfil**
Como usuario quiero ajustar mi presentación para sentir la app mía.
- Se puede elegir avatar y tema (Océano, Bosque, Violeta) y escribir una biografía (máx. 200).
- El cliente además puede editar su dirección.
- Los cambios persisten al recargar y se aplican al encabezado.

### Cliente

**HU-07 — Catálogo de servicios**
Como cliente quiero ver servicios, precios y promociones para elegir qué pedir.
- `#services` lista servicios activos con precio, categoría y unidad.
- Se puede buscar por texto y filtrar por estado/categoría.
- Solo se muestran servicios activos.

**HU-08 — Crear pedido**
Como cliente quiero registrar un pedido con varios servicios.
- `#new-order` permite agregar líneas (servicio, cantidad) y calcula el total en vivo.
- El resumen muestra subtotal, descuento por promoción y total.
- Al guardar se crea el pedido y aparece en `#orders`.

**HU-09 — Cálculo y comprobante**
Como cliente quiero un comprobante con el detalle y el costo.
- El detalle muestra cantidad, precio unitario y subtotal por línea.
- El total coincide con la suma menos descuentos.
- "Comprobante" descarga/abre un PDF con el pedido.

**HU-10 — Historial de pedidos**
Como cliente quiero consultar mis pedidos anteriores.
- `#orders` muestra solo los pedidos del cliente autenticado.
- Se puede filtrar por fecha y estado.
- El empleado ve todos los pedidos y puede filtrar por cliente o cédula.
- El personal abre el **Historial** de un cliente desde `#clients` (`#client-history`) y ve sus pedidos, pagos y recolecciones.

**HU-11 — Seguimiento del estado**
Como cliente quiero saber en qué va mi pedido.
- Los estados posibles son Pendiente, Recibido, En proceso, Listo, Entregado, Cancelado.
- Cada cambio de estado queda registrado y se refleja al recargar.

**HU-12 — Notificaciones por correo**
Como cliente quiero enterarme cuando mi pedido avanza.
- Se envía correo al crear el pedido, al cambiar de estado y al registrar el pago.
- El comprobante PDF se adjunta en el correo de creación y en el del pago; los cambios de estado se notifican sin adjunto.
- `#email/estado` confirma si el correo está configurado y verificado.

### Operación (Empleado / Administrador)

**HU-13 — Panel de administración**
Como empleado quiero un punto de entrada con todas las tareas.
- `#admin` muestra accesos a pedidos, clientes, inventario, promociones, recolecciones, pagos y reportes.
- Solo el administrador ve usuarios y empresa.

**HU-14 — Mantenimiento de clientes**
Como empleado quiero mantener los datos de los clientes.
- Listar, buscar, crear, editar y desactivar clientes.
- La baja es lógica (no borra el historial).
- Cada cliente tiene un botón **Historial** que muestra pedidos, pagos y recolecciones, con el total facturado y el total pagado.

**HU-15 — Mantenimiento de empleados**
Como empleado quiero administrar el personal.
- Alta con cédula, nombre, teléfono, correo, puesto y salario.
- Edición, activación/desactivación y baja lógica.

**HU-16 — Mantenimiento de inventario**
Como empleado quiero controlar insumos y stock.
- Alta/edición con stock actual, mínimo y unidad.
- Alerta cuando `stock actual <= stock mínimo`.
- La baja es lógica.

**HU-17 — Promociones, recolecciones y pagos**
Como empleado quiero registrar la operación diaria.
- Promociones: descripción, descuento y vigencia; se aplican en el pedido.
- Recolecciones: pedido, dirección y fecha; se puede marcar completada.
- Pagos: pedido, monto, método y fecha; el total pagado no debe superar el del pedido.

**HU-18 — Catálogo y empresa**
Como empleado quiero mantener servicios y datos del negocio.
- `#services` (modo staff) permite alta, edición, precio y baja lógica.
- `#empresa` (solo administrador) guarda nombre, teléfono, correo y dirección; se refleja en el pie y en la página pública.

### Administración

**HU-19 — Usuarios y roles**
Como administrador quiero crear usuarios y asignar roles.
- Alta con rol Cliente, Empleado o Administrador.
- No se puede eliminar el último administrador activo.
- El cambio de rol se refleja al iniciar sesión.

**HU-20 — Cuentas de cliente**
Como administrador quiero crear la cuenta de un cliente existente.
- `#client-account` vincula un cliente con usuario y clave inicial.
- La cuenta creada solo tiene rol Cliente.

**HU-21 — Activación de mejoras**
Como responsable técnico quiero saber si faltan scripts.
- Si faltan procedimientos, la app avisa qué script ejecutar en vez de fallar.

### Reportes de análisis

**HU-22 — Ventas por servicio**
Como administrador quiero ver ingresos por servicio para decidir precios.
- Filtro por fecha; barras por ingreso + tabla con cantidad, ingreso y pedidos.
- Exportación CSV con el rango aplicado.

**HU-23 — Top clientes**
Como administrador quiero identificar a los mejores clientes.
- Parámetro Top N y rango de fechas.
- Barras por monto gastado + tabla con pedidos y último pedido.

**HU-24 — Rendimiento de pedidos**
Como administrador quiero ver la distribución por estado.
- Dona por estado, total de pedidos y valor; tabla con promedio y fechas extremas.

**HU-25 — Inventario y stock**
Como administrador quiero detectar faltantes.
- Umbral configurable; barras con stock actual, línea de stock mínimo y color de alerta.

**HU-26 — Reportes en Power BI**
Como administrador quiero los mismos indicadores en Power BI.
- `LavaFacil.pbix` con 4 páginas (Ventas, Clientes, Pedidos, Inventario).
- Parámetros `pServidor`, `pBaseDatos`, `pFechaInicio`, `pFechaFin`, `pTopN`, `pUmbral`.

---

## 4. Lista de prueba del flujo completo

Marcar cada casilla al ejecutarla. Datos de referencia al final.

### Fase 0 — Preparación

- [ ] Base restaurada con `01_Script_Base_Datos/LavaFacil_Final.sql` o `02_Backup/LavaFacil.bak`.
- [ ] `sqlcmd -Q "SELECT COUNT(*) FROM sys.tables"` devuelve **14** tablas.
- [ ] `dotnet run --project LavaFacil.Web` inicia sin errores y abre la URL que imprime la consola.
- [ ] Primera ejecución: aparece la pantalla de conexión y guarda la configuración.
- [ ] Con DevTools → Network abierto, ninguna petición va a SQL Server: solo `/api/*`.

### Fase 1 — Sitio público

- [ ] `#inicio` muestra hero, servicios, nosotros y contacto, con datos de la base.
- [ ] Enlace "Servicios" del menú público lleva a la sección correspondiente.
- [ ] `#login` y `#registro` cargan sin errores de consola.
- [ ] El pie muestra los datos de la empresa configurada.

### Fase 2 — Registro y verificación

- [ ] `#registro` rechaza clave de menos de 10 caracteres.
- [ ] `#registro` rechaza confirmación distinta.
- [ ] Registro válido lleva a `#verificar` y llega el correo con el código de 6 dígitos.
- [ ] Código incorrecto muestra error y permite reintentar.
- [ ] "Reenviar código" invalida el anterior.
- [ ] Código correcto activa la cuenta y permite iniciar sesión.

### Fase 3 — Sesión y perfil

- [ ] Login con clave errónea muestra mensaje y no inicia sesión.
- [ ] Login correcto muestra `#home` con las opciones del rol.
- [ ] `#profile` muestra cédula, teléfono, correo y dirección.
- [ ] El acceso **Cambiar clave** de `#home` abre `#profile` con el campo de clave enfocado.
- [ ] Avatar y tema se guardan y persisten tras recargar (F5).
- [ ] Cambio de clave con la clave actual incorrecta es rechazado.
- [ ] Cambio de clave correcto cierra la sesión y permite entrar con la nueva.

### Fase 4 — Pedido del cliente

- [ ] `#services` lista servicios activos con precio y permite buscar.
- [ ] `#new-order` agrega 2 servicios distintos y calcula el total en vivo.
- [ ] El resumen muestra subtotal, descuento y total (coincide con el cálculo manual).
- [ ] Al guardar, el pedido aparece en `#orders` con estado inicial.
- [ ] El comprobante PDF abre/descarga con el detalle y el total correcto.
- [ ] Llega el correo de pedido creado (si el SMTP está configurado).

### Fase 5 — Operación del empleado

- [ ] Login como Empleado: el menú muestra Pedidos, Clientes y Administración, sin Usuarios ni Empresa.
- [ ] `#orders` muestra todos los pedidos y permite filtrar por cliente, cédula, estado y fecha.
- [ ] Cambiar el estado a "En proceso" se refleja en el pedido del cliente.
- [ ] `#inventory` marca en rojo el insumo bajo el mínimo.
- [ ] `#promotions` crea una promoción vigente y se aplica en un pedido nuevo.
- [ ] `#collections` registra una recolección y se puede marcar completada.
- [ ] `#payments` registra un pago; un monto mayor al total del pedido es rechazado.
- [ ] `#clients` → **Historial** abre `#client-history` con pedidos, pagos y recolecciones; los totales facturado y pagado coinciden con los filtros del mismo cliente.
- [ ] `#services` (staff) crea un servicio, lo edita y lo desactiva.

### Fase 6 — Administración

- [ ] Login como Administrador: aparecen Usuarios y Empresa.
- [ ] `#users` crea un usuario Empleado y ese usuario puede iniciar sesión.
- [ ] Intentar eliminar el último administrador activo es rechazado.
- [ ] `#client-account` crea la cuenta de un cliente existente y ese cliente entra.
- [ ] `#empresa` guarda cambios y se ven en el pie y en la página pública.
- [ ] `#employees` alta, edición y baja lógica funcionan.

### Fase 7 — Permisos (negativas)

- [ ] Cliente que escribe `#users` en la URL es redirigido a `#home` con aviso.
- [ ] Cliente que escribe `#reportes` es redirigido a `#home` con aviso.
- [ ] Empleado que escribe `#empresa` o `#users` es redirigido a `#admin`.
- [ ] Sin sesión, llamar `/api/orders` responde **401**.
- [ ] `POST` sin `X-CSRF-TOKEN` responde **400** (token inválido) y el cambio no se aplica.
- [ ] Cliente que llama `/api/reportes/ventas`, `/api/reportes/top-clientes`, `/api/reportes/rendimiento-pedidos` o `/api/reportes/inventario` recibe **403**.
- [ ] Empleado que llama `/api/empresa` recibe **403**; la información pública sale por `/api/public/empresa`.

### Fase 8 — Reportes en la web

- [ ] `#reportes` carga con los 4 botones y los filtros de fecha/Top N/Umbral.
- [ ] **Ventas por servicio** — barras + tabla: **8 servicios** (4 con ingresos).
- [ ] **Top clientes** — barras + tabla: **4 clientes**.
- [ ] **Rendimiento** — dona con **4 estados**, **8 pedidos**, **₡33.850**.
- [ ] **Inventario** — barras con mínimos: **7 insumos** (3 en alerta, 4 óptimos).
- [ ] El botón activo queda resaltado y se puede cambiar de reporte sin recargar.
- [ ] Cada reporte descarga `LavaFacil_<reporte>_<desde>_<hasta>.csv`.
- [ ] El CSV abre en Excel con acentos correctos (BOM UTF-8), una fila por registro y valores con coma decimal intactos.
- [ ] Filtro de fechas sin resultados muestra "Sin datos…" en vez de una tabla vacía.

### Fase 9 — Reportes en Power BI

- [ ] `04_Reportes/LavaFacil.pbix` abre con 4 páginas y 17 visuales.
- [ ] Se cambia `pServidor` a `madrenzo.tail8f3798.ts.net,1433` (ver `ACTUALIZAR_CONEXION_POWERBI.txt`).
- [ ] "Actualizar" no muestra errores de credenciales ni de origen.
- [ ] Los números coinciden con la Fase 8.
- [ ] Los segmentadores de fecha y Top N filtran.

### Fase 10 — Cierre

- [ ] `dotnet build -c Release` → 0 errores.
- [ ] `dotnet run --project Tests/ComprobantePdf.Pruebas -c Release` → **16 PASS / 0 FAIL**.
- [ ] Cerrar sesión vuelve a `#inicio` y `#orders` deja de ser accesible.
- [ ] Recargar con F5 mantiene la sesión; cerrar el navegador la invalida según la cookie.

---

## 5. Datos de referencia (base oficial)

| Dato | Valor esperado |
|---|---|
| Tablas / procedimientos / índices | 14 / 110 / 38 |
| Pedidos | 8 |
| Ingresos totales | ₡33.850 |
| Clientes | 7 |
| Servicios | 8 |
| Insumos | 7 (3 en alerta, 4 óptimos) |
| Estados con pedidos | Recibido 5, En proceso 1, Pendiente 1, Cancelado 1 |
| Clave de usuarios del script | `LavaFacil2026!` |

---

## 6. Registro de la ejecución

| Fecha | Equipo | Fase | Resultado | Evidencia (captura/observación) |
|---|---|---|---|---|
| | | 0 | | |
| | | 1 | | |
| | | 2 | | |
| | | 3 | | |
| | | 4 | | |
| | | 5 | | |
| | | 6 | | |
| 2026-12-07 | DT-RAMSES | 7 | PASS | 16/16 en matriz de permisos + 43/43 API |
| 2026-12-08 | DT-RAMSES | 3 | PASS | Acceso directo **Cambiar clave** desde `#home` con foco en el formulario |
| 2026-12-08 | DT-RAMSES | 5 | PASS | Historial por cliente: pedidos, pagos y recolecciones |
| | | 8 | | |
| | | 9 | | |
| 2026-12-07 | DT-RAMSES | 10 | PASS | Build 0 errores; 16/16 pruebas PDF |

### 6.1 Corrida automática del 7 de diciembre de 2026

Dos scripts PowerShell contra `http://127.0.0.1:5088` con cuentas temporales
(`qa_admin_tmp`, `qa_emp_tmp`, `qa_cliente_tmp`, eliminadas al terminar):

| Bloque | Casos | Resultado |
|---|---|---|
| API completa (bootstrap, CSRF, 4 reportes, alta/pago/estado/baja de pedido, inventario, permisos de cliente, estáticos) | 43 | **43 PASS / 0 FAIL** |
| Matriz de permisos (cliente / empleado / administrador) | 16 | **16 PASS / 0 FAIL** |
| `dotnet build -c Release` | — | 0 errores |
| `Tests/ComprobantePdf.Pruebas` | 16 | 16 PASS / 0 FAIL |

Al finalizar se restauró la base oficial: 8 pedidos, ₡33.850, 7 insumos,
7 usuarios, sin cuentas `qa_*` ni pedidos de prueba.

### 6.2 Corrida automática del 8 de diciembre de 2026

Se agregaron el acceso directo **Cambiar clave** en `#home` y la pantalla
`#client-history`. Se validaron contra `http://127.0.0.1:5088` con las mismas
cuentas temporales (eliminadas al terminar):

| Bloque | Casos | Resultado |
|---|---|---|
| Historial por cliente + accesos directos (estáticos y asociación por `IdPedido`) | 15 | **15 PASS / 0 FAIL** |
| Regresión (bootstrap, cabeceras, 401, CSRF, 4 reportes, empresa, lecturas y reglas de pago) | 35 | **35 PASS / 0 FAIL** |
| `dotnet build -c Release` | — | 0 errores |

También se corrigió el arranque: los logs se escriben solo en consola porque el
proveedor de EventLog de Windows devolvía 500 en `/api/bootstrap` cuando el
usuario no podía escribir en el origen `.NET Runtime`.

Base restaurada: 8 pedidos, ₡33.850, 5 pagos, 7 usuarios, sin cuentas `qa_*`.

### 6.3 Carga masiva realista del 8 de diciembre de 2026

Para la demostración se agregó volumen con datos realistas de Costa Rica
(Turrialba y Cartago) usando `05_Carga_Masiva/10_CargaMasiva_DatosReales.sql`.
No reemplaza los datos oficiales: los suma.

| Tabla | Antes | Después |
|---|---|---|
| Clientes | 7 | 2.507 |
| Pedidos | 8 | 10.008 |
| DetallePedido | 4 | ~24.800 |
| Pagos | 5 | ~8.900 |
| Recolecciones | 7 | ~4.000 |
| Inventario | 7 | 24 |
| Promociones | 5 | 11 |
| Ingresos registrados | ₡33.850 | ₡282.228.050 |

Verificado: 0 pedidos con pagos por encima del total, 0 diferencias entre
`Pedidos.Total` y la suma de `DetallePedido`, 0 huérfanos, fechas del
2026-01-12 al 2026-12-07 y los 4 reportes devuelven datos con volumen.

La reversa (`11_Reversa_CargaMasiva.sql`) se probó de punta a punta: devuelve la
base a 7 clientes, 8 pedidos y ₡33.850 sin tocar nada más. Los conteos exactos de
detalle, pagos y recolecciones varían en cada ejecución porque las cantidades se
generan con semillas aleatorias.

### 6.4 Recorrido manual del 8 de diciembre de 2026

Se ejecutó el recorrido completo contra la app real (`http://127.0.0.1:5088`) con
datos cargados y cuentas temporales (`qa_*`, eliminadas al terminar):
**59 PASS / 0 FAIL**. Cubre público, seguridad, panel, catálogo, clientes,
historial, pedidos, transiciones, pagos, recolecciones, comprobante PDF,
mantenimientos, reportes, cambio de clave y los roles cliente y empleado.
El guion y el detalle están en `DOCS/GUION_DEMOSTRACION_PROYECTO3.md`.

Durante el recorrido se encontró y corrigió un defecto: `app_GuardarPago`
insertaba el pago antes de validarlo, así que un pago rechazado por exceder el
total devolvía error pero dejaba una fila *Pendiente*. Ahora el alta corre dentro
de una transacción con `TRY/CATCH` y el rechazo no deja registro. Se actualizaron
`SQL/06_Mantenimientos.sql` y `01_Script_Base_Datos/LavaFacil_Final.sql`, y se
regeneró `02_Backup/LavaFacil.bak` con la corrección aplicada.

### 6.5 Reportes analíticos (quinto reporte)

Se agregaron tres procedimientos de solo lectura para el botón **Análisis de
Crecimiento** de la pantalla Reportes (`SQL/12_Reportes_Avanzados.sql`):

| SP | Pregunta de negocio | Técnica |
|---|---|---|
| `SP_Reporte_CrecimientoMensual` | ¿Cuánto crecimos contra el mes anterior? | `LAG()` + `SUM() OVER` para el acumulado |
| `SP_Reporte_ParticipacionServicios` | ¿Qué servicio sostiene el ingreso? | `RANK()` + % acumulado (Pareto) |
| `SP_Reporte_ReincidenciaClientes` | ¿Cuántos clientes vuelven? | `CASE` por frecuencia + ventana sobre `COUNT(*)` |

Con el volumen actual el Pareto muestra que 4 servicios concentran el 80,58 %
del ingreso y la reincidencia da 54,64 % Recurrente, 35,71 % Ocasional, 7,50 %
Una sola compra y 2,15 % VIP. Los tres endpoints (`/api/reportes/crecimiento-
mensual`, `/participacion-servicios`, `/reincidencia-clientes`) exigen rol
Empleado o Administrador y devuelven 401 sin sesión.

### 6.6 Estacionalidad y proyección (sexto reporte)

Se agregaron tres procedimientos de solo lectura para el botón **Estacionalidad
y proyección** de la pantalla Reportes (`SQL/14_Estacionalidad_Proyeccion.sql`):

| SP | Pregunta de negocio | Técnica |
|---|---|---|
| `SP_Reporte_EstacionalidadMensual` | ¿Qué meses son pico y cómo vamos contra el año anterior? | CTE recursiva como calendario + `AVG() OVER (ROWS BETWEEN 2 PRECEDING …)` + `LAG(…, 12)` + `PERCENT_RANK()` |
| `SP_Reporte_ProyeccionTendencia` | ¿Cuánto deberíamos facturar el próximo trimestre? | Regresión lineal por mínimos cuadrados en SQL (`SUM() OVER ()`) + R² + `UNION ALL` de meses reales y proyectados |
| `SP_Reporte_DistribucionSemanaHorario` | ¿Qué días y franjas concentran el trabajo? | Pivote con agregación condicional (`SUM(CASE…)`) normalizado con `@@DATEFIRST` + `DENSE_RANK()` + `NTILE(4)` |

Los tres endpoints (`/api/reportes/estacionalidad`, `/proyeccion`,
`/distribucion-semanal`) exigen rol Empleado o Administrador y devuelven 401
sin sesión. El SP de proyección acepta `meses` (1–12, por defecto 3) y los
tres respetan el filtro `desde`/`hasta` de la pantalla. Antes de usar el botón,
aplicar el script a la base (es `CREATE OR ALTER`, no borra datos; se puede
con `powershell -File Tools\Aplicar-Sql.ps1 -Archivo SQL\14_Estacionalidad_Proyeccion.sql`).

---

## 7. Notas

- Si falta un script, la app avisa qué ejecutar (`04_Mejoras_Aplicativo.sql`,
  `06_Mantenimientos.sql`) en lugar de fallar en silencio.
- La verificación por correo requiere `correo.dpapi` configurado en el equipo;
  en otra máquina hay que volver a escribir la clave SMTP desde la app.
- El `.bak` y las claves reales no se versionan en el repositorio público.
