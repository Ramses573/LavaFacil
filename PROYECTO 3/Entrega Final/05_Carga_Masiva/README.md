# Carga Masiva LavaFacil

Dos mecanismos independientes para poblar la base `LavaFacil`:

1. **Carga masiva realista** (recomendada para la demo): agrega volumen de datos
   coherentes sin borrar lo existente. Scripts `10_` y `11_`.
2. **Carga BCP de los datos oficiales**: los CSV + `cargar_datos.bat` originales
   (6 filas por tabla), útiles para reconstruir la base mínima.

---

## 1. Carga masiva realista (demostración)

Agrega datos con nombres, apellidos, cédulas, teléfonos, correos y direcciones
reales de Costa Rica (Turrialba, Cartago y alrededores) y montos coherentes con
las tarifas del negocio. **No reemplaza ni borra** los datos ya existentes.

### Volumen que agrega

| Tabla | Filas nuevas |
|---|---|
| Clientes | 2.500 |
| Pedidos | 10.000 |
| DetallePedido | ~24.800 (1 a 4 líneas por pedido) |
| Pagos | ~8.900 |
| Recolecciones | ~4.000 (40 % de los pedidos) |
| Inventario | 18 insumos |
| Promociones | 6 |

Fechas de pedidos entre **2026-01-12 y 2026-12-07**, estados coherentes con la
antigüedad de cada pedido (los antiguos entregados/cancelados, los recientes en
proceso) y pagos que nunca superan el total del pedido (respetan
`trg_Pagos_ValidarMonto`).

### Cómo cargarla

```cmd
cd "PROYECTO 3\Entrega Final\05_Carga_Masiva"
Cargar_DatosReales.cmd
```

El `.cmd` usa por defecto `127.0.0.1,1433` con autenticación de Windows.
**En la laptop** editar la primera línea de configuración:

```bat
set SERVIDOR=LAPTOP-D0TECCJR\LAVAFACIL2022
set AUTH=-E -C -I
```

Y si la instancia usa login SQL:

```bat
set AUTH=-U ramses_proyecto -P TU_CLAVE
```

También se puede ejecutar a mano (el `-f 65001` es **obligatorio**, el script
está en UTF-8 y usa tildes y ñ):

```cmd
sqlcmd -S 127.0.0.1,1433 -E -C -I -f 65001 -d LavaFacil -b -i "10_CargaMasiva_DatosReales.sql"
```

### Garantías del script

- Todo corre dentro de **una transacción** con `XACT_ABORT ON`: si algo falla,
  no queda nada a medias.
- Valida que haya insertado exactamente 2.500 clientes y 10.000 pedidos; si no,
  lanza error y revierte.
- Solo se puede aplicar **una vez**. Si ya hay una carga, aborta y pide revertir.
- Guarda los rangos de ID insertados en la propiedad extendida
  `CargaMasivaManifiesto` (no crea tablas nuevas).
- Es idempotente en inventario y promociones: no duplica insumos existentes.

### Cómo revertirla

```cmd
Revertir_DatosReales.cmd
```

o

```cmd
sqlcmd -S 127.0.0.1,1433 -E -C -I -f 65001 -d LavaFacil -b -i "11_Reversa_CargaMasiva.sql"
```

Borra exactamente las filas de los rangos registrados en el manifiesto y elimina
la propiedad extendida. Los datos oficiales y los creados desde la web quedan
intactos. Verificado: tras revertir la base vuelve a 7 clientes, 8 pedidos y
₡33.850.

### Respaldo recomendado antes de cargar

```cmd
sqlcmd -S 127.0.0.1,1433 -E -C -I -d master -Q "BACKUP DATABASE LavaFacil TO DISK='C:\ruta\LavaFacil_antes_carga.bak' WITH COMPRESSION, CHECKSUM"
```

---

## 2. Carga BCP de los datos oficiales

- `dbo_*.csv` — 10 tablas dbo, 6 filas cada una (datos oficiales del backup)
- `carga_masiva.fmt` — Formato BCP 14.0 con mapeo exacto de columnas
- `cargar_datos.bat` — ejecuta `bcp` en orden correcto (respeta FK)

```cmd
cd "PROYECTO 3\Entrega Final\05_Carga_Masiva"
.\cargar_datos.bat
```

Las rutas del `.bat` son relativas a la carpeta del script (`%~dp0`).

### Orden de dependencias
1. Servicios · 2. Clientes · 3. Empleados · 4. Inventario · 5. Promociones
6. Pedidos · 7. DetallePedido · 8. Pagos · 9. Recolecciones · 10. Usuarios

### Requisitos
- `bcp.exe` y `sqlcmd.exe` en PATH (SQL Server Client Tools / SSMS)
- Base `LavaFacil` creada desde `01_Script_Base_Datos/LavaFacil_Final.sql`

Los CSV usan UTF-8 con BOM (codepage 65001). Fechas `yyyy-MM-dd HH:mm:ss.fff`,
booleanos como 1/0.
