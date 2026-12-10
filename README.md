# SuperAndino MySQL

[![MySQL 8.4 LTS](https://img.shields.io/badge/MySQL-8.4%20LTS-4479A1?logo=mysql&logoColor=white)](sql/01_esquema.sql)
[![Lenguaje SQL](https://img.shields.io/badge/Lenguaje-SQL-336791)](sql/)
[![Pruebas con GitHub Actions](https://img.shields.io/badge/Pruebas-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white)](.github/workflows/mysql.yml)

Base de datos relacional para **SuperAndino**, una cadena ficticia de supermercados con cuatro sucursales. Centraliza las ventas en caja, el inventario por tienda, las compras a proveedores y los puntos de fidelización. El repositorio contiene el modelo SQL, los datos sintéticos y las pruebas de la demostración académica.

## Qué puedes hacer

- Registrar boletas y facturas. Cada línea conserva su precio de venta histórico y aplica el descuento de esa operación.
- Controlar el stock por sucursal. Una venta descuenta existencias y una compra las repone cuando se recibe.
- Seguir la acumulación, el canje y la reversión de puntos en un historial.
- Consultar ventas diarias, productos más vendidos, compras pendientes y alertas de reposición.
- Asignar permisos a seis roles de demostración para administración, gerencia, caja, almacén, compras y análisis.

## Instalación

**Requisitos**. MySQL Community Server 8.4 LTS, el cliente `mysql` y una cuenta autorizada para crear esquemas y roles. Los comandos se ejecutan desde la raíz del repositorio. Sustituye `root` por la cuenta administradora de tu instancia si corresponde.

```sh
mysql --default-character-set=utf8mb4 -u root -p -e "source instalar_demo.sql"
mysql --default-character-set=utf8mb4 -u root -p -e "source sql/consultas_ejemplo.sql"
```

La demostración carga 35 productos y 56 ventas. La consulta de ventas de noviembre de 2026 devuelve cuatro sucursales y un total de S/ 12 376,39.

La instalación crea el esquema `superandino`. Si ya existe, el primer script devuelve un error. El script manual de [reinicio](docs/reiniciar_demo.sql) elimina todo el esquema. Úsalo solo con una base de demostración que puedas volver a cargar.

En MySQL Workbench, abre y ejecuta por separado los scripts de [`sql/`](sql/) numerados del `01` al `05`. El [script de cuentas locales](sql/06_usuarios_demo.sql) es opcional y muestra las contraseñas aleatorias una vez al crearlas.

## Modelo de datos

Las 16 tablas cubren sucursales, personas, catálogo, inventario, ventas y compras. El inventario registra un saldo por cada producto que maneja una sucursal. Las cabeceras de venta y compra guardan el total calculado a partir de sus líneas. El siguiente diagrama muestra las relaciones principales.

```mermaid
erDiagram
    SUCURSALES ||--o{ EMPLEADOS : asigna
    SUCURSALES ||--o{ INVENTARIO_SUCURSAL : almacena
    PRODUCTOS ||--o{ INVENTARIO_SUCURSAL : tiene
    SUCURSALES ||--o{ VENTAS : registra
    CLIENTES o|--o{ VENTAS : realiza
    VENTAS ||--o{ DETALLE_VENTAS : incluye
    PRODUCTOS ||--o{ DETALLE_VENTAS : se_vende
    CLIENTES ||--o{ MOVIMIENTOS_PUNTOS : acumula
    PROVEEDORES ||--o{ COMPRAS_PROVEEDORES : abastece
    SUCURSALES ||--o{ COMPRAS_PROVEEDORES : recibe
    COMPRAS_PROVEEDORES ||--o{ DETALLE_COMPRAS : incluye
    PRODUCTOS ||--o{ DETALLE_COMPRAS : se_compra
```

## Flujos de operación

**Venta.** Registra la cabecera y las líneas en una misma transacción. Tras insertar la cabecera, usa `LAST_INSERT_ID()` en la misma conexión para obtener el identificador que necesitan las líneas. Confirma con `COMMIT` cuando todas se hayan registrado. Si una falla, ejecuta `ROLLBACK`. El descuento de stock exige existencias suficientes en esa sucursal. Cuando hay un cliente identificado, la venta acredita un punto por cada S/ 10 del total neto.

**Anulación.** Un administrador puede cambiar el estado de una venta a `ANULADA`. La operación devuelve las unidades al inventario, conserva el comprobante y revierte los puntos ganados. Si el cliente ya canjeó puntos y su saldo es insuficiente para revertirlos, el sistema rechaza la anulación.

**Compra.** Registra una cabecera pendiente y sus líneas. Consulta `vw_compras` para localizar el ID y ejecuta `CALL recibir_compra(id_de_compra);`. Recibir la compra incrementa las existencias y crea el registro del producto en esa sucursal si hace falta. Una segunda recepción se rechaza.

## Pruebas

```sh
mysql --default-character-set=utf8mb4 -u root -p -e "source tests/integracion.sql"
```

Las pruebas verifican el cálculo de importes, la anulación de una venta, el rechazo y la reversión de una inserción con stock insuficiente, las facturas sin cliente, los canjes sin saldo y la recepción de compras. Se ejecutan sobre los datos de demostración y revierten sus cambios al terminar. El flujo incluido para GitHub Actions ejecuta la instalación y las pruebas en una instancia temporal de MySQL 8.4.13.

## Estructura del repositorio

| Ruta | Contenido |
| --- | --- |
| [`instalar_demo.sql`](instalar_demo.sql) | Instalación completa desde el cliente `mysql` |
| [`sql/`](sql/) | Esquema, reglas, datos de demostración, vistas, roles y consultas |
| [`tests/`](tests/) | Pruebas de integración con validaciones de datos y transacciones |
| [`docs/`](docs/) | Script de reinicio manual de la demostración |
| [`.github/workflows/`](.github/workflows/) | Verificación en GitHub Actions |

El alcance es la base de datos. La interfaz de caja y la emisión electrónica de comprobantes quedan fuera de esta demostración.
