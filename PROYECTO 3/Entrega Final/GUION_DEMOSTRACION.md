# Guion de demostración — LavaFácil (Proyecto 3)

Documento de trabajo para el recorrido manual y la presentación del
**miércoles 9 de diciembre de 2026**. Dos partes: primero el recorrido completo
para ensayar, después el guion corto para la profesora.

> **Regla de oro:** la demo se hace con **datos reales cargados** (2.507 clientes,
> 10.008 pedidos, ₡285 millones). No se inventan cifras en vivo: todo sale de la
> base, de la app o de Power BI.

---

## 0. Preparación (15 minutos antes)

| # | Qué revisar | Cómo | Resultado esperado |
|---|---|---|---|
| 1 | SQL Server encendido | `sqlcmd -S 127.0.0.1,1433 -E -C -Q "SELECT @@VERSION"` | SQL Server 2022 |
| 2 | Datos cargados | `sqlcmd -S 127.0.0.1,1433 -E -C -d LavaFacil -Q "SELECT (SELECT COUNT(*) FROM Clientes), (SELECT COUNT(*) FROM Pedidos)"` | ~2507 y ~10008 |
| 3 | App compilada | `dotnet build -c Release` | 0 errores |
| 4 | App corriendo | `dotnet run --project LavaFacil.Web -c Release --no-build` | `Now listening on: http://127.0.0.1:5088` |
| 5 | Navegador | Abrir `http://127.0.0.1:5088`, zoom 100 %, ventana maximizada | Portada pública |
| 6 | Sesión de administrador | Iniciar sesión con tu cuenta | Panel de inicio |
| 7 | Cuenta de cliente de prueba | Si no existe: **Clientes → Crear cuenta de cliente** y anotar usuario/clave | Se puede entrar como cliente |
| 8 | Power BI | Abrir `04_Reportes/LavaFacil.pbix`, actualizar origen a `127.0.0.1,1433` y `pServidor`, **Actualizar** | 4 páginas con datos |
| 9 | Comprobante PDF | Descargar uno desde la app | Abre en el visor |
| 10 | Respaldo | `LavaFacil_antes_carga_masiva.bak` en el escritorio | Existe |

**Pestañas listas, en este orden:**
1. App en `#home`.
2. App en `#reportes`.
3. Power BI (4 páginas).
4. Carpeta `05_Carga_Masiva` (por si preguntan por los scripts).
5. El PDF del comprobante.

**Plan B si algo falla:** los 4 reportes de Power BI siguen disponibles en el
`.pbix` (el análisis de crecimiento y la estacionalidad, que usan funciones
analíticas, se muestran solo en la app); la base se puede restaurar del `.bak`;
los datos se vuelven a
cargar con `Cargar_DatosReales.cmd` en menos de un minuto.

---

## 1. Recorrido manual completo (para ensayar)

Cada fila es un clic real. Si algo no coincide con "debe verse", no seguir:
revisar conexión o volver a cargar los datos.

### 1.1 Público, sin sesión

| # | Dónde | Acción | Debe verse |
|---|---|---|---|
| 1 | `http://127.0.0.1:5088` | Abrir sin sesión | Portada pública: "Tu ropa limpia, sin complicaciones", servicios y datos de la empresa |
| 2 | Portada | Clic en **Servicios** | Catálogo público con tarifas, sin necesidad de cuenta |
| 3 | Portada | Clic en **Contacto** | Teléfono, correo, horario y redes |
| 4 | Barra superior | **Crear cuenta** → `#registro` | Formulario de registro con validación (cédula, teléfono, correo) |
| 5 | Registro | Enviar con un correo mal escrito | Mensaje de error claro, sin recargar la página |

### 1.2 Administrador: panel y catálogo

| # | Dónde | Acción | Debe verse |
|---|---|---|---|
| 6 | `#login` | Entrar con la cuenta de administrador | `#home` con métricas: servicios disponibles, **clientes registrados ~2507**, conexión disponible |
| 7 | `#home` | Clic en **Consultar servicios** | 8 servicios con tipo de cobro, precio base, cantidad incluida y estado |
| 8 | `#home` | Clic en **Cambiar clave** | Salta a **Mi perfil** y deja el foco en "Cambiar contraseña" |
| 9 | Mi perfil | Bajar | Datos personales, personalización (avatar, tema) y formulario de contraseña |

### 1.3 Clientes e historial (el volumen real)

| # | Dónde | Acción | Debe verse |
|---|---|---|---|
| 10 | Menú **Clientes** | Abrir | Tabla con ~2507 clientes reales (nombres, cédulas `#-####-####`, teléfonos `8###-####`, correos, dirección de Cartago) |
| 11 | Clientes | Escribir `María` en el buscador | Filtra al instante por nombre, cédula o correo |
| 12 | Clientes | Buscar `1-0348-4360` | Aparece un cliente concreto |
| 13 | Clientes | Clic en **Historial** | `#client-history`: pedidos del cliente, pagos y recolecciones, con montos y estados |
| 14 | Clientes | Clic en **Editar** | Editor con los datos precargados; **Cancelar** cierra |
| 15 | Clientes | Botón **Crear cuenta de cliente** (solo admin) | Formulario para vincular una cuenta de acceso a un cliente |

### 1.4 Pedidos: alta, detalle y estados

| # | Dónde | Acción | Debe verse |
|---|---|---|---|
| 16 | Menú **Pedidos** | Abrir | Lista de pedidos (máx. 500 por consulta) con total y número de servicios |
| 17 | Pedidos | Filtrar por estado **Entregado** | Solo entregados; el contador indica cuántos se muestran |
| 18 | Pedidos | Filtrar por fecha `2026-06-01` a `2026-06-30` | Pedidos del mes, ordenados por fecha |
| 19 | Pedidos | Clic en un pedido | Detalle con líneas, cantidades, subtotales, pagos y observaciones |
| 20 | Pedidos | **+ Nuevo pedido** | Formulario: cliente, servicios con cantidad y observaciones |
| 21 | Nuevo pedido | Cliente + "Lavado de edredón" (1) + "Lavado, secado y doblado" (2) | Total **₡8.750** (6.500 + 1.500 + 750 de excedente) |
| 22 | Detalle del pedido | Cambiar estado **Recibido → En proceso → Listo** | Se acepta cada paso; los botones reflejan la transición |
| 23 | Detalle del pedido | Intentar volver de **Listo** a **Pendiente** | Se rechaza: "La transición de estado del pedido no es válida" |

### 1.5 Pagos: abonos y regla del total

| # | Dónde | Acción | Debe verse |
|---|---|---|---|
| 24 | Administración → **Pagos** | Abrir | ~8.981 pagos con pedido, cliente, monto, método y estado |
| 25 | Pagos | **+ Registrar pago** → pedido de ₡8.750, monto **3000**, SINPE Movil, Pagado | Se guarda el abono; el pedido sigue con saldo |
| 26 | Pagos | Registrar **7000** al mismo pedido | Se rechaza: el saldo es ₡5.750; **no aparece ningún registro nuevo** |
| 27 | Pagos | Registrar **5750** | Se completa el pago; total pagado = ₡8.750 |
| 28 | Pagos | Estado **Pendiente** en el filtro | Se ven los pagos por confirmar |

### 1.6 Recolecciones, inventario, promociones y personal

| # | Dónde | Acción | Debe verse |
|---|---|---|---|
| 29 | Administración → **Recolecciones** | Abrir | ~3.945 recolecciones con cliente, dirección, fecha y estado |
| 30 | Recolecciones | Filtrar estado **Programada** | Pendientes de retirar |
| 31 | Administración → **Inventario** | Abrir | 24 insumos con cantidad y mínimo; **Blanqueador con oxígeno** y **Quitamanchas** aparecen bajo el mínimo |
| 32 | Inventario | **+ Agregar insumo** → cantidad 10, mínimo 2 | Se crea y aparece en la tabla |
| 33 | Administración → **Promociones** | Abrir | 11 promociones con porcentaje y vigencia |
| 34 | Promociones | **+ Agregar promoción** | Se crea; el nombre no se repite con las existentes |
| 35 | Administración → **Empleados** | Abrir | Personal con cédula, correo, cargo (**Administrador** o **Empleado**) y estado |
| 36 | Administración → **Usuarios y roles** | Abrir | 7 cuentas reales con rol y estado |
| 37 | Administración → **Empresa** | Abrir | Datos que ve el público; guardar un cambio y verlo en la portada |

### 1.7 Reportes dentro de la app

| # | Dónde | Acción | Debe verse |
|---|---|---|---|
| 38 | Menú **Reportes** | Abrir | Filtros de fecha, botón **Ventas por Servicio** activo |
| 39 | Reportes | Rango `2026-01-01` a `2026-12-31`, **Consultar** | Gráfico + tabla: los 6 servicios reales con cantidades e ingresos (edredón ~₡70 M) |
| 40 | Reportes | **Top Clientes** | 10 clientes con más gasto, cédula y último pedido |
| 41 | Reportes | **Rendimiento Pedidos** | Totales por estado con valor monetario |
| 42 | Reportes | **Inventario / Stock** con umbral 10 | Insumos en alerta y óptimos |
| 43 | Cualquier reporte | **Descargar CSV** | Archivo con el rango de fechas aplicado |
| 43b | Reportes | **Análisis de Crecimiento** | Gráfico mensual con la variación % mes a mes, la tabla de participación por servicio (Pareto, ~80 % con 4 servicios) y la tabla de reincidencia (Recurrente 54,6 %, Ocasional 35,7 %, Una sola compra 7,5 %, VIP 2,2 %) |
| 43c | Reportes | **Estacionalidad y proyección** | Serie mensual continua con promedio móvil y clasificación PICO/ALTO/MEDIO/BAJO, la proyección de los próximos 3 meses con la recta de mínimos cuadrados (pendiente y R²) y la matriz día × franja horaria con cuartiles de carga |

### 1.8 Rol cliente (sesión aparte)

| # | Dónde | Acción | Debe verse |
|---|---|---|---|
| 44 | Cerrar sesión | **Cerrar sesión** | Vuelve a la portada pública |
| 45 | Login | Entrar con la cuenta de cliente | `#home` sin accesos de personal |
| 46 | Menú | Abrir **Pedidos** | **Solo sus pedidos** (ninguno ajeno) |
| 47 | URL directa | Escribir `#clients` o `#reportes` | Redirige: "Esta función está disponible para empleados y administradores" |
| 48 | URL directa | `#admin` | Redirige al panel: no tiene permisos |

### 1.9 Power BI (manual)

| # | Página | Qué mostrar |
|---|---|---|
| 49 | **Ventas por servicio** | Barras por servicio y total; coherencia con el reporte de la app |
| 50 | **Top clientes** | Ranking y dispersión de gasto |
| 51 | **Rendimiento de pedidos** | Estados y valor; comparación con el rango de fechas |
| 52 | **Inventario** | Semáforo de stock y alertas |

Cerrar con la idea: *"La app y Power BI leen los mismos procedimientos, por eso
las cifras coinciden."*

---

## 2. Guion para la profesora (12–15 minutos)

### Minuto 0–2 · Contexto y problema
> "LavaFácil es una lavandería en Turrialba que trabaja con pedidos, recolecciones
> y pagos. El problema era que todo se llevaba en papel: se perdían los pedidos, no
> había control de abonos y no se sabía qué servicio era rentable. La solución es
> un sistema web con base de datos, API y reportes para decidir."

Mostrar la portada pública (30 s): servicios con precios reales y datos de contacto.

### Minuto 2–4 · Arquitectura en una frase
> "Es una SPA en HTML/CSS/JavaScript que solo consume `/api/*`. La API es minimal
> API en .NET y **toda la lógica de negocio vive en SQL Server**: procedimientos
> `app_*` que autorizan, validan y calculan. El C# es pasarela delgada. Así la
> seguridad no depende del navegador y las reglas están en un solo lugar."

Señalar: sin controllers/services/repositorios, un procedimiento por operación,
autorización dentro del SP (`app_Autorizar`, `app_ExigirAdministrador`).

### Minuto 4–7 · Recorrido funcional (lo que evalúa la rúbrica)
1. Login → panel con **2.507 clientes**.
2. **Clientes**: buscar por cédula y abrir **Historial** (pedidos + pagos +
   recolecciones del cliente).
3. **Pedidos**: filtro por estado y fecha; abrir un pedido; mostrar el detalle.
4. **Nuevo pedido** con dos servicios → total ₡8.750 calculado por trigger.
5. **Pagos**: abono de 3.000, intento de 7.000 **rechazado**, cierre con 5.750.
6. **Cambiar clave** desde Inicio → foco directo en el formulario.

Frase clave: *"El sistema no deja pagar más que el total ni saltarse estados; no
es una validación de pantalla, está en la base."*

### Minuto 7–10 · Reportes
> "Los reportes no se calculan en el navegador: diez procedimientos
> `SP_Reporte_*` agregan la información y la app solo la dibuja. Los cuatro
> primeros son descriptivos; los tres del análisis de crecimiento usan `LAG`,
> `RANK` y `SUM() OVER`; y los tres de estacionalidad suman un calendario con
> CTE recursiva, promedio móvil, regresión lineal en SQL puro y un pivote
> condicional por franja horaria."

Mostrar los 6 botones en la app (30 s cada uno) y descargar un CSV. Cerrar con
**Estacionalidad y proyección** (es el que mira al futuro: meses pico, cuánto
debería facturar el próximo trimestre y qué días concentran el trabajo). Abrir
Power BI y mostrar las 4 páginas del `.pbix`,
con el mismo rango de fechas. Cerrar:
*"Power BI se conecta directo a SQL Server, sin parámetro de usuario, para que el
reporte sea reutilizable por cualquier rol autorizado."*

### Minuto 10–13 · Seguridad y calidad
> "Cuatro capas: contraseñas con PBKDF2-SHA256 (210.000 iteraciones), sesión con
> cookie y CSRF por token, autorización por rol dentro de los procedimientos, y
> conexión cifrada guardada con DPAPI por usuario de Windows. La base no se
> expone al frontend."

Mencionar: validación de entrada, límite de intentos de login, correos con cola,
CSP/`nosniff`/`no-store`, y que el repo no contiene claves ni hashes reales.

### Minuto 13–15 · Cierre y evidencia
> "La base tiene 14 tablas, 110 procedimientos, 38 índices y 2 triggers. Se probó
> con datos reales de Costa Rica: 2.500 clientes y 10.000 pedidos. La batería de
> recorrido manual pasó **59 de 59 casos**, y la carga masiva se puede revertir
> completa con un script."

Cerrar con la pregunta que abre: *"¿Quiere ver cómo se revierte la carga o cómo se
crea un pedido desde cero?"*

---

## 3. Preguntas probables (respuestas cortas)

| Pregunta | Respuesta |
|---|---|
| ¿Por qué no hay capa de servicios en C#? | La lógica y la autorización viven en SQL Server; el C# solo transporta. Menos duplicación y las reglas aplican a cualquier cliente (app, Power BI, GraphQL). |
| ¿Cómo evitan pagos de más? | `trg_Pagos_ValidarMonto` bloquea si la suma de pagos **Pagado** supera el total, y la transición de estados se valida en el procedimiento. |
| ¿Y si dos cajeros pagan a la vez? | El trigger bloquea el pedido con `UPDLOCK, HOLDLOCK` durante la transacción. |
| ¿Dónde está la contraseña? | Hash PBKDF2-SHA256 con sal e iteraciones; nunca se guarda ni se devuelve la clave. |
| ¿Cómo protegen la conexión? | Cadena cifrada con DPAPI del usuario de Windows; el frontend nunca ve credenciales. |
| ¿Por qué los reportes no reciben usuario? | Para que Power BI los consuma sin depender de una sesión; la app exige rol antes de llamarlos. |
| ¿Los datos son inventados? | Nombres, cédulas, teléfonos y direcciones son realistas de Turrialba/Cartago; los montos salen de las tarifas reales del negocio. |
| ¿Se puede deshacer la carga? | Sí: `11_Reversa_CargaMasiva.sql` borra exactamente los rangos cargados y deja la base como estaba. |
| ¿Cuántos usuarios soporta? | Índices en cédula, correo, fechas y estados; las consultas de pedidos están topadas a 500 filas y los reportes agregan en SQL. |

---

## 4. Evidencia ya verificada (8 de diciembre de 2026)

Recorrido automático contra la app real (`http://127.0.0.1:5088`) con cuentas
temporales eliminadas al final: **59 PASS / 0 FAIL**.

| Bloque | Casos |
|---|---|
| Sitio público, cabeceras y SPA | 9 |
| Seguridad (401 sin sesión, 400 sin CSRF) | 2 |
| Admin: panel, catálogo, clientes, alta de cliente y pedido | 10 |
| Pedido: total por trigger, transiciones válidas e inválidas | 3 |
| Pagos: abono, rechazo sin fila suelta y cierre | 5 |
| Recolección y comprobante PDF | 2 |
| Mantenimientos: insumo, promoción, empleado, usuario, cuenta de cliente | 5 |
| Reportes (4) y búsqueda por cédula | 5 |
| Cambio de clave y reingreso | 3 |
| Rol cliente: solo sus pedidos y 403 en lo demás | 4 |
| Rol empleado: permitidos y 403 en empresa/usuarios | 5 |
| Reglas de borrado (cliente con historial, pedido con pagos) | 2 |
| Limpieza y conteos finales | 4 |

**Estado final de la base:** 2.507 clientes · 10.008 pedidos · 8.981 pagos ·
3.945 recolecciones · 24 insumos · 11 promociones · 7 usuarios · ₡285.468.750.

**Corrección aplicada durante el recorrido:** un pago rechazado dejaba una fila
suelta en estado *Pendiente* porque el alta se hacía fuera de la transacción del
procedimiento seguro. `app_GuardarPago` ahora envuelve el alta en una transacción
con `TRY/CATCH`; verificado: el pago de más devuelve error y **no deja registro**.
El cambio quedó en `SQL/06_Mantenimientos.sql` y en el script completo
`01_Script_Base_Datos/LavaFacil_Final.sql`.
