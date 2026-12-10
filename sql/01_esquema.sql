-- Instalación inicial. CREATE DATABASE detiene una segunda ejecución antes de tocar los datos.
CREATE DATABASE superandino CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE superandino;

CREATE TABLE sucursales (
    id_sucursal     INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(60)  NOT NULL,
    direccion       VARCHAR(120) NOT NULL,
    distrito        VARCHAR(50)  NOT NULL,
    ciudad          VARCHAR(40)  NOT NULL DEFAULT 'Lima',
    telefono        VARCHAR(15),
    fecha_apertura  DATE         NOT NULL,
    activa          BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_sucursal_nombre UNIQUE (nombre)
) ENGINE = InnoDB;

CREATE TABLE cargos (
    id_cargo     INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(40)  NOT NULL,
    sueldo_base  DECIMAL(8,2) NOT NULL,
    CONSTRAINT uq_cargo_nombre UNIQUE (nombre),
    CONSTRAINT chk_cargo_sueldo CHECK (sueldo_base > 0)
) ENGINE = InnoDB;

CREATE TABLE turnos (
    id_turno     INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(20) NOT NULL,
    hora_inicio  TIME        NOT NULL,
    hora_fin     TIME        NOT NULL,
    CONSTRAINT uq_turno_nombre UNIQUE (nombre)
) ENGINE = InnoDB;

CREATE TABLE empleados (
    id_empleado    INT AUTO_INCREMENT PRIMARY KEY,
    dni            CHAR(8)     NOT NULL,
    nombres        VARCHAR(50) NOT NULL,
    apellidos      VARCHAR(60) NOT NULL,
    telefono       VARCHAR(15),
    correo         VARCHAR(80),
    fecha_ingreso  DATE        NOT NULL,
    id_cargo       INT         NOT NULL,
    id_sucursal    INT         NOT NULL,
    id_turno       INT         NOT NULL,
    activo         BOOLEAN     NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_empleado_dni    UNIQUE (dni),
    CONSTRAINT uq_empleado_correo UNIQUE (correo),
    CONSTRAINT chk_empleado_dni   CHECK (dni REGEXP '^[0-9]{8}$'),
    CONSTRAINT fk_empleado_cargo    FOREIGN KEY (id_cargo)    REFERENCES cargos (id_cargo),
    CONSTRAINT fk_empleado_sucursal FOREIGN KEY (id_sucursal) REFERENCES sucursales (id_sucursal),
    CONSTRAINT fk_empleado_turno    FOREIGN KEY (id_turno)    REFERENCES turnos (id_turno)
) ENGINE = InnoDB;


CREATE TABLE categorias (
    id_categoria  INT AUTO_INCREMENT PRIMARY KEY,
    nombre        VARCHAR(40)  NOT NULL,
    descripcion   VARCHAR(150),
    CONSTRAINT uq_categoria_nombre UNIQUE (nombre)
) ENGINE = InnoDB;

CREATE TABLE marcas (
    id_marca  INT AUTO_INCREMENT PRIMARY KEY,
    nombre    VARCHAR(40) NOT NULL,
    CONSTRAINT uq_marca_nombre UNIQUE (nombre)
) ENGINE = InnoDB;

CREATE TABLE proveedores (
    id_proveedor   INT AUTO_INCREMENT PRIMARY KEY,
    ruc            CHAR(11)     NOT NULL,
    razon_social   VARCHAR(100) NOT NULL,
    contacto       VARCHAR(80),
    telefono       VARCHAR(15),
    correo         VARCHAR(80),
    activo         BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_proveedor_ruc UNIQUE (ruc),
    CONSTRAINT chk_proveedor_ruc CHECK (ruc REGEXP '^(10|20)[0-9]{9}$')
) ENGINE = InnoDB;

CREATE TABLE productos (
    id_producto    INT AUTO_INCREMENT PRIMARY KEY,
    codigo_barras  VARCHAR(13)   NOT NULL,
    nombre         VARCHAR(80)   NOT NULL,
    presentacion   VARCHAR(30)   NOT NULL,
    id_categoria   INT           NOT NULL,
    id_marca       INT           NOT NULL,
    precio_venta   DECIMAL(10,2) NOT NULL,
    activo         BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_producto_codigo  UNIQUE (codigo_barras),
    CONSTRAINT chk_producto_codigo CHECK (codigo_barras REGEXP '^[0-9]{8,13}$'),
    CONSTRAINT chk_producto_precio CHECK (precio_venta > 0),
    CONSTRAINT fk_producto_categoria FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria),
    CONSTRAINT fk_producto_marca     FOREIGN KEY (id_marca)     REFERENCES marcas (id_marca)
) ENGINE = InnoDB;

CREATE INDEX idx_productos_nombre ON productos (nombre);

CREATE TABLE inventario_sucursal (
    id_sucursal           INT       NOT NULL,
    id_producto           INT       NOT NULL,
    stock_actual          INT       NOT NULL DEFAULT 0,
    stock_minimo          INT       NOT NULL DEFAULT 5,
    ultima_actualizacion  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                    ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_sucursal, id_producto),
    CONSTRAINT chk_inv_stock  CHECK (stock_actual >= 0),
    CONSTRAINT chk_inv_minimo CHECK (stock_minimo >= 0),
    CONSTRAINT fk_inv_sucursal FOREIGN KEY (id_sucursal) REFERENCES sucursales (id_sucursal),
    CONSTRAINT fk_inv_producto FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
) ENGINE = InnoDB;

CREATE TABLE clientes (
    id_cliente      INT AUTO_INCREMENT PRIMARY KEY,
    tipo_documento  ENUM('DNI','RUC','CE') NOT NULL DEFAULT 'DNI',
    nro_documento   VARCHAR(12)  NOT NULL,
    nombres         VARCHAR(100) NOT NULL,
    apellidos       VARCHAR(60),
    correo          VARCHAR(80),
    telefono        VARCHAR(15),
    puntos          INT          NOT NULL DEFAULT 0,
    fecha_registro  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_cliente_documento UNIQUE (nro_documento),
    CONSTRAINT uq_cliente_correo    UNIQUE (correo),
    CONSTRAINT chk_cliente_puntos   CHECK (puntos >= 0),
    CONSTRAINT chk_cliente_documento CHECK (
        (tipo_documento = 'DNI' AND nro_documento REGEXP '^[0-9]{8}$')  OR
        (tipo_documento = 'RUC' AND nro_documento REGEXP '^[0-9]{11}$') OR
        (tipo_documento = 'CE'  AND CHAR_LENGTH(nro_documento) BETWEEN 9 AND 12)
    )
) ENGINE = InnoDB;

CREATE TABLE metodos_pago (
    id_metodo_pago  INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(30) NOT NULL,
    activo          BOOLEAN     NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_metodo_nombre UNIQUE (nombre)
) ENGINE = InnoDB;

CREATE TABLE ventas (
    id_venta          INT AUTO_INCREMENT PRIMARY KEY,
    tipo_comprobante  ENUM('BOLETA','FACTURA') NOT NULL DEFAULT 'BOLETA',
    serie             CHAR(4)        NOT NULL,
    numero            INT            NOT NULL,
    fecha_venta       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_sucursal       INT            NOT NULL,
    id_empleado       INT            NOT NULL,
    id_cliente        INT            NULL,
    id_metodo_pago    INT            NOT NULL,
    total             DECIMAL(10,2)  NOT NULL DEFAULT 0,
    estado            ENUM('EMITIDA','ANULADA') NOT NULL DEFAULT 'EMITIDA',
    CONSTRAINT uq_venta_comprobante UNIQUE (serie, numero),
    CONSTRAINT chk_venta_numero     CHECK (numero > 0),
    CONSTRAINT chk_venta_total      CHECK (total >= 0),
    CONSTRAINT chk_venta_serie CHECK (
        (tipo_comprobante = 'BOLETA'  AND serie LIKE 'B%') OR
        (tipo_comprobante = 'FACTURA' AND serie LIKE 'F%')
    ),
    CONSTRAINT chk_venta_factura_cliente CHECK (
        tipo_comprobante = 'BOLETA' OR id_cliente IS NOT NULL
    ),
    CONSTRAINT fk_venta_sucursal FOREIGN KEY (id_sucursal)    REFERENCES sucursales (id_sucursal),
    CONSTRAINT fk_venta_empleado FOREIGN KEY (id_empleado)    REFERENCES empleados (id_empleado),
    CONSTRAINT fk_venta_cliente  FOREIGN KEY (id_cliente)     REFERENCES clientes (id_cliente),
    CONSTRAINT fk_venta_metodo   FOREIGN KEY (id_metodo_pago) REFERENCES metodos_pago (id_metodo_pago)
) ENGINE = InnoDB;

CREATE INDEX idx_ventas_fecha ON ventas (fecha_venta);

CREATE TABLE detalle_ventas (
    id_venta         INT           NOT NULL,
    id_producto      INT           NOT NULL,
    cantidad         INT           NOT NULL,
    precio_unitario  DECIMAL(10,2) NOT NULL,
    descuento        DECIMAL(10,2) NOT NULL DEFAULT 0,
    subtotal         DECIMAL(10,2) AS (cantidad * precio_unitario - descuento) STORED,
    PRIMARY KEY (id_venta, id_producto),
    CONSTRAINT chk_dv_cantidad  CHECK (cantidad > 0),
    CONSTRAINT chk_dv_precio    CHECK (precio_unitario > 0),
    CONSTRAINT chk_dv_descuento CHECK (descuento >= 0 AND descuento <= cantidad * precio_unitario),
    CONSTRAINT fk_dv_venta    FOREIGN KEY (id_venta)    REFERENCES ventas (id_venta),
    CONSTRAINT fk_dv_producto FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
) ENGINE = InnoDB;

CREATE TABLE movimientos_puntos (
    id_movimiento  INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente     INT      NOT NULL,
    id_venta       INT      NULL,
    tipo           ENUM('ACUMULA','CANJE','AJUSTE','ANULACION') NOT NULL,
    puntos         INT      NOT NULL,
    fecha          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    detalle        VARCHAR(100),
    CONSTRAINT chk_mov_puntos CHECK (puntos > 0),
    CONSTRAINT fk_mov_cliente FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente),
    CONSTRAINT fk_mov_venta   FOREIGN KEY (id_venta)   REFERENCES ventas (id_venta)
) ENGINE = InnoDB;

CREATE TABLE compras_proveedores (
    id_compra       INT AUTO_INCREMENT PRIMARY KEY,
    id_proveedor    INT           NOT NULL,
    id_sucursal     INT           NOT NULL,
    id_empleado     INT           NOT NULL,
    nro_documento   VARCHAR(20)   NOT NULL,
    fecha_compra    DATE          NOT NULL,
    total           DECIMAL(10,2) NOT NULL DEFAULT 0,
    estado          ENUM('PENDIENTE','RECIBIDA','ANULADA') NOT NULL DEFAULT 'PENDIENTE',
    CONSTRAINT uq_compra_documento UNIQUE (id_proveedor, nro_documento),
    CONSTRAINT chk_compra_total    CHECK (total >= 0),
    CONSTRAINT fk_compra_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedores (id_proveedor),
    CONSTRAINT fk_compra_sucursal  FOREIGN KEY (id_sucursal)  REFERENCES sucursales (id_sucursal),
    CONSTRAINT fk_compra_empleado  FOREIGN KEY (id_empleado)  REFERENCES empleados (id_empleado)
) ENGINE = InnoDB;

CREATE TABLE detalle_compras (
    id_compra       INT           NOT NULL,
    id_producto     INT           NOT NULL,
    cantidad        INT           NOT NULL,
    costo_unitario  DECIMAL(10,2) NOT NULL,
    subtotal        DECIMAL(10,2) AS (cantidad * costo_unitario) STORED,
    PRIMARY KEY (id_compra, id_producto),
    CONSTRAINT chk_dc_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_dc_costo    CHECK (costo_unitario > 0),
    CONSTRAINT fk_dc_compra    FOREIGN KEY (id_compra)   REFERENCES compras_proveedores (id_compra),
    CONSTRAINT fk_dc_producto  FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
) ENGINE = InnoDB;
