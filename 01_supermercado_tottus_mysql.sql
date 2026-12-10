DROP DATABASE IF EXISTS supermercado_tottus_mysql;
CREATE DATABASE supermercado_tottus_mysql
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE supermercado_tottus_mysql;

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
);

CREATE TABLE cargos (
    id_cargo     INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(40)  NOT NULL,
    sueldo_base  DECIMAL(8,2) NOT NULL,
    CONSTRAINT uq_cargo_nombre UNIQUE (nombre),
    CONSTRAINT chk_cargo_sueldo CHECK (sueldo_base > 0)
);

CREATE TABLE turnos (
    id_turno     INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(20) NOT NULL,
    hora_inicio  TIME        NOT NULL,
    hora_fin     TIME        NOT NULL,
    CONSTRAINT uq_turno_nombre UNIQUE (nombre)
);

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
);


CREATE TABLE categorias (
    id_categoria  INT AUTO_INCREMENT PRIMARY KEY,
    nombre        VARCHAR(40)  NOT NULL,
    descripcion   VARCHAR(150),
    CONSTRAINT uq_categoria_nombre UNIQUE (nombre)
);

CREATE TABLE marcas (
    id_marca  INT AUTO_INCREMENT PRIMARY KEY,
    nombre    VARCHAR(40) NOT NULL,
    CONSTRAINT uq_marca_nombre UNIQUE (nombre)
);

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
);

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
);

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
);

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
);

CREATE TABLE metodos_pago (
    id_metodo_pago  INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(30) NOT NULL,
    activo          BOOLEAN     NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_metodo_nombre UNIQUE (nombre)
);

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
);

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
);

CREATE TABLE movimientos_puntos (
    id_movimiento  INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente     INT      NOT NULL,
    id_venta       INT      NULL,
    tipo           ENUM('ACUMULA','CANJE','AJUSTE') NOT NULL,
    puntos         INT      NOT NULL,
    fecha          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    detalle        VARCHAR(100),
    CONSTRAINT chk_mov_puntos CHECK (puntos > 0),
    CONSTRAINT fk_mov_cliente FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente),
    CONSTRAINT fk_mov_venta   FOREIGN KEY (id_venta)   REFERENCES ventas (id_venta)
);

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
);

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
);

DELIMITER $$

CREATE TRIGGER trg_detalle_venta_ai
AFTER INSERT ON detalle_ventas
FOR EACH ROW
BEGIN
    UPDATE inventario_sucursal i
    JOIN ventas v ON v.id_sucursal = i.id_sucursal
    SET i.stock_actual = i.stock_actual - NEW.cantidad
    WHERE v.id_venta = NEW.id_venta
      AND i.id_producto = NEW.id_producto;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El producto no figura en el inventario de esta sucursal';
    END IF;

    UPDATE ventas
    SET total = total + NEW.subtotal
    WHERE id_venta = NEW.id_venta;
END$$


CREATE TRIGGER trg_detalle_compra_ai
AFTER INSERT ON detalle_compras
FOR EACH ROW
BEGIN
    UPDATE compras_proveedores
    SET total = total + NEW.subtotal
    WHERE id_compra = NEW.id_compra;

    INSERT INTO inventario_sucursal (id_sucursal, id_producto, stock_actual)
    SELECT c.id_sucursal, NEW.id_producto, NEW.cantidad
    FROM compras_proveedores c
    WHERE c.id_compra = NEW.id_compra
      AND c.estado = 'RECIBIDA'
    ON DUPLICATE KEY UPDATE
        stock_actual = inventario_sucursal.stock_actual + NEW.cantidad;
END$$

DELIMITER ;


INSERT INTO sucursales (nombre, direccion, distrito, ciudad, telefono, fecha_apertura) VALUES
('Tienda Javier Prado', 'Av. Javier Prado Este 4200', 'Santiago de Surco', 'Lima', '01-4371200', '2015-03-12'),
('Tienda Los Olivos', 'Av. Carlos Izaguirre 1050', 'Los Olivos', 'Lima', '01-5214480', '2017-08-24'),
('Tienda Chorrillos', 'Av. Defensores del Morro 1520', 'Chorrillos', 'Lima', '01-2519033', '2019-11-05'),
('Tienda Arequipa Cayma', 'Av. Ejército 793', 'Cayma', 'Arequipa', '054-271145', '2021-04-16');

INSERT INTO cargos (nombre, sueldo_base) VALUES
('Administrador de tienda', 4800.00),
('Jefe de caja',            2600.00),
('Cajero',                  1350.00),
('Reponedor',               1250.00),
('Encargado de almacén',    1700.00);

INSERT INTO turnos (nombre, hora_inicio, hora_fin) VALUES
('Mañana', '07:00:00', '15:00:00'),
('Tarde',  '14:00:00', '22:00:00'),
('Noche',  '22:00:00', '06:00:00');

INSERT INTO empleados (dni, nombres, apellidos, telefono, correo, fecha_ingreso, id_cargo, id_sucursal, id_turno) VALUES
('41852367', 'Rosa María', 'Quispe Huamán', '987452136', 'rquispe@super.pe', '2015-03-01', 1, 1, 1),
('44128795', 'Luis Alberto', 'Mendoza Rojas', '976124589', 'lmendoza@super.pe', '2016-06-15', 2, 1, 1),
('72345618', 'Katherine', 'Flores Paredes', '945712368', 'kflores@super.pe', '2023-02-10', 3, 1, 1),
('73659821', 'Jhonatan', 'Ccahuana Vilca', '956321478', 'jccahuana@super.pe', '2024-01-08', 3, 1, 2),
('74859632', 'Sheyla Antonella', 'Rojas Espinoza', '962478135', 'srojas@super.pe', '2025-04-21', 3, 1, 2),
('46987123', 'Pedro', 'Ramírez Castillo', '912456783', 'pramirez@super.pe', '2018-09-03', 5, 1, 3),
('43215678', 'Milagros', 'Torres Salazar', '998745632', 'mtorres@super.pe', '2017-08-01', 1, 2, 1),
('74581236', 'Diego', 'Huamán Cárdenas', '934785126', 'dhuaman@super.pe', '2022-05-16', 3, 2, 1),
('75896324', 'Lucía', 'Vargas Chávez', '965874123', 'lvargas@super.pe', '2023-07-20', 3, 2, 2),
('70985214', 'Brayan', 'Quispe Chuquimango', '947852361', 'bquispe@super.pe', '2025-08-11', 3, 2, 2),
('70123498', 'Carlos', 'Gutiérrez León', '921478536', 'cgutierrez@super.pe', '2021-03-11', 4, 2, 3),
('45678912', 'Ana Lucía', 'Paredes Soto', '987123654', 'aparedes@super.pe', '2019-10-21', 1, 3, 1),
('76542318', 'Kevin', 'Alarcón Ríos', '943258716', 'kalarcon@super.pe', '2024-03-04', 3, 3, 1),
('77412589', 'Nicole', 'Zevallos Tapia', '951236874', 'nzevallos@super.pe', '2025-01-13', 3, 3, 2),
('71234985', 'Fiorella', 'Benites Morales', '958741236', 'fbenites@super.pe', '2022-11-14', 4, 3, 2),
('42589631', 'Edwin', 'Calderón Arce', '954123698', 'ecalderon@super.pe', '2021-03-22', 1, 4, 1),
('72896541', 'Yesenia', 'Mamani Condori', '959632147', 'ymamani@super.pe', '2021-04-05', 3, 4, 1),
('73125486', 'Rodrigo', 'Huarca Ticona', '952147863', 'rhuarca@super.pe', '2024-09-02', 3, 4, 2),
('47521369', 'Jorge Luis', 'Apaza Choque', '951478236', 'japaza@super.pe', '2021-04-05', 5, 4, 1);

INSERT INTO categorias (nombre, descripcion) VALUES
('Abarrotes', 'Arroz, azúcar, aceite, fideos, menestras y conservas'),
('Lácteos y huevos', 'Leche, yogurt, quesos, mantequilla y huevos'),
('Bebidas', 'Gaseosas, aguas, néctares y jugos'),
('Limpieza del hogar', 'Detergentes, lejía, lavavajillas y papel higiénico'),
('Panadería', 'Pan envasado'),
('Snacks y golosinas', 'Galletas, chocolates y piqueos'),
('Cuidado personal', 'Higiene bucal, shampoo y jabones'),
('Embutidos', 'Hot dog, jamonada y similares');

INSERT INTO marcas (nombre) VALUES
('Gloria'), ('Costeño'), ('Primor'), ('Dulfina'), ('Don Vittorio'), ('Florida'),
('Inca Kola'), ('San Luis'), ('Bolívar'), ('Elite'), ('Bimbo'), ('La Calera'),
('Laive'), ('Field'), ('Coca-Cola'), ('Nescafé'), ('Clorox'), ('Sapolio'),
('Colgate'), ('Head & Shoulders'), ('Dove'), ('San Fernando'), ('Otto Kunz'), ('Lay''s'),
('Sublime'), ('Ariel'), ('Blanca Flor'), ('Cielo'), ('Frugos'), ('3 Ositos');

INSERT INTO proveedores (ruc, razon_social, contacto, telefono, correo) VALUES
('20512345671', 'Distribuidora Andina del Pacífico S.A.C.', 'Martín Salas', '01-3256987', 'ventas@andinapacifico.pe'),
('20487651239', 'Comercial Lácteos del Norte S.A.', 'Patricia Aguilar', '01-4785412', 'pedidos@lacteosnorte.pe'),
('20601234567', 'Importaciones y Abarrotes Santa Rosa E.I.R.L.', 'Hugo Zapata', '01-6523147', 'contacto@santarosa.pe'),
('20556677881', 'Bebidas y Snacks Lima Sur S.A.C.', 'Gabriela Núñez', '01-2581473', 'comercial@limasur.pe'),
('20614785236', 'Higiene y Limpieza Perú S.A.C.', 'Ricardo Vela', '01-7123654', 'pedidos@hlperu.pe'),
('10456789012', 'Rivas Pacheco Juan Carlos', 'Juan Carlos Rivas', '987654321', 'granjarivas@gmail.com');

INSERT INTO productos (codigo_barras, nombre, presentacion, id_categoria, id_marca, precio_venta) VALUES
('7751271001014', 'Leche evaporada entera', '400 g', 2, 1, 4.20),
('7750243051207', 'Arroz extra', '5 kg', 1, 2, 23.90),
('7751271120098', 'Aceite vegetal', '900 ml', 1, 3, 10.50),
('7754487000312', 'Azúcar rubia', '1 kg', 1, 4, 4.60),
('7750885012453', 'Fideo spaghetti', '500 g', 1, 5, 3.80),
('7750670012875', 'Filete de atún en aceite', '140 g', 1, 6, 6.90),
('7750182002304', 'Gaseosa', '1.5 L', 3, 7, 7.50),
('7750182006517', 'Agua de mesa sin gas', '2.5 L', 3, 8, 3.90),
('7750243262108', 'Detergente en polvo', '2.6 kg', 4, 9, 32.90),
('7751851004521', 'Papel higiénico doble hoja', '12 rollos', 4, 10, 19.90),
('7750319001128', 'Pan de molde blanco', '600 g', 5, 11, 9.40),
('7759874001236', 'Huevos pardos', 'x15 unid.', 2, 12, 12.90),
('7751020003459', 'Mantequilla con sal', '200 g', 2, 13, 9.90),
('7750168001289', 'Galletas soda', 'x6 paq.', 6, 14, 3.50),
('7751271004565', 'Yogurt bebible sabor fresa', '1 L', 2, 1, 7.20),
('7750182220715', 'Gaseosa', '3 L', 3, 15, 12.50),
('7613036548712', 'Café instantáneo', '180 g', 1, 16, 22.90),
('7751318002147', 'Lejía tradicional', '2 L', 4, 17, 7.90),
('7750243318546', 'Lavavajilla en pasta limón', '1 kg', 4, 18, 8.50),
('7509546052410', 'Pasta dental triple acción', 'pack x3 75 ml', 7, 19, 15.90),
('7500435141239', 'Shampoo control caspa', '375 ml', 7, 20, 21.90),
('7891150036587', 'Jabón de tocador', 'pack x3 90 g', 7, 21, 11.50),
('7751826004782', 'Hot dog de pollo', 'x10 unid.', 8, 22, 9.90),
('7751493001254', 'Jamonada especial', '250 g', 8, 23, 8.90),
('7750885061239', 'Papas fritas clásicas', '150 g', 6, 24, 7.90),
('7750168502147', 'Chocolate con leche', 'x6 unid.', 6, 25, 9.50),
('7500435158763', 'Detergente líquido', '1.9 L', 4, 26, 36.50),
('7750243089563', 'Harina preparada', '1 kg', 1, 27, 6.90),
('7750182012587', 'Agua de mesa sin gas', '625 ml', 3, 28, 1.50),
('7750182035219', 'Néctar de durazno', '1 L', 3, 29, 5.90),
('7750243074521', 'Lentejas', '500 g', 1, 2, 6.40),
('7751020015896', 'Queso edam en tajadas', '180 g', 2, 13, 11.90),
('7750319004587', 'Pan de molde integral', '600 g', 5, 11, 10.90),
('7751271008549', 'Leche entera UHT', '1 L', 2, 1, 5.60),
('7750243096325', 'Avena tradicional', '900 g', 1, 30, 8.40);

INSERT INTO inventario_sucursal (id_sucursal, id_producto, stock_actual, stock_minimo) VALUES
(1,  1,  26, 20), (1,  2,  56, 25), (1,  3,   9, 15), (1,  4,  25,  8), (1,  5,  52,  6),
(1,  6,  25, 10), (1,  7, 112, 25), (1,  8,  70,  6), (1,  9,  69, 20), (1, 10,   6,  8),
(1, 11,  56,  5), (1, 12,  35, 25), (1, 13,  27,  6), (1, 14,  68, 25), (1, 15,  42, 25),
(1, 16,  68, 15), (1, 17,  15,  6), (1, 18,  55, 20), (1, 19,  52, 20), (1, 20,  21,  6),
(1, 21,  51, 10), (1, 22,  56,  6), (1, 23,  16,  8), (1, 24,  52,  8), (1, 25,  38, 12),
(1, 26,  95, 20), (1, 27,  47,  6), (1, 28,  73, 10), (1, 29,  38,  6), (1, 30,  71,  6),
(1, 31,  56, 12), (1, 32,  80, 20), (1, 33,  56, 12), (1, 34,  37,  8), (1, 35,  44, 20),
(2,  1,  49,  5), (2,  2,  36, 12), (2,  3,  67, 25), (2,  4,  33, 20), (2,  5,  31, 12),
(2,  6,  23, 25), (2,  7,  53, 15), (2,  8,   2, 12), (2,  9,  64,  6), (2, 10,  32, 10),
(2, 11,  54, 10), (2, 12,   9, 10), (2, 13,  71, 15), (2, 14,  40, 15), (2, 15,  60,  6),
(2, 16,  22, 15), (2, 17,  71, 20), (2, 18,  79, 25), (2, 19,  69, 20), (2, 20,  55,  6),
(2, 21,   5,  5), (2, 22,  78, 20), (2, 23,  71, 25), (2, 24,  64, 15), (2, 25,  31, 20),
(2, 26,  63,  5), (2, 27,  58, 15), (2, 28,  57, 15), (2, 29,  68, 12), (2, 30,  31, 25),
(2, 31,  56, 15), (2, 32,  72, 25), (2, 33,  59,  5), (2, 34,  68, 12), (2, 35,  48,  5),
(3,  1,  78, 15), (3,  2,  27, 12), (3,  3,  67, 12), (3,  4,  34, 12), (3,  5,  17,  6),
(3,  6,  42, 10), (3,  7,  15,  5), (3,  8,  69, 10), (3, 11,  59,  5), (3, 12,  64, 15),
(3, 13,  47, 25), (3, 14,  57,  5), (3, 16,  29,  8), (3, 18,   8,  8), (3, 19,  47, 20),
(3, 20,  73,  6), (3, 23,   1,  6), (3, 25,  64,  6), (3, 26,  32, 20), (3, 29,  53,  8),
(3, 30,  59,  5), (3, 31,  33, 12), (3, 34,  92, 15),
(4,  1,  94, 25), (4,  2,  17,  5), (4,  3,  23, 12), (4,  4,  61, 12), (4,  6,  70,  8),
(4,  7,  83, 20), (4,  8,  41,  5), (4, 10,  91, 25), (4, 12,  92, 20), (4, 13,  66, 25),
(4, 15,   6,  6), (4, 16,  65,  8), (4, 17,  28,  5), (4, 22,  66,  6), (4, 24,  63,  8),
(4, 27,  44, 10), (4, 28,  73, 25), (4, 30,  51,  8), (4, 32,  34, 15), (4, 34,  21, 12),
(4, 35,   6,  6);

INSERT INTO metodos_pago (nombre) VALUES
('Efectivo'), ('Tarjeta'), ('Yape');

INSERT INTO clientes (tipo_documento, nro_documento, nombres, apellidos, correo, telefono, fecha_registro) VALUES
('DNI', '45781236', 'Carmen Rosa', 'Salazar Vega', 'carmen.salazar@gmail.com', '987321654', '2024-02-14 10:30:00'),
('DNI', '70214589', 'José Antonio', 'Pérez Lozano', 'japerez.lozano@hotmail.com', '945123987', '2024-06-03 18:12:00'),
('DNI', '46325897', 'María Fernanda', 'Ríos Delgado', 'mafe.rios@gmail.com', '912345678', '2025-01-20 12:45:00'),
('DNI', '72589634', 'Renzo Gabriel', 'Cáceres Núñez', 'renzo.caceres@outlook.com', '978456123', '2025-03-11 09:05:00'),
('RUC', '20605874123', 'Bodega Don Lucho E.I.R.L.', NULL, 'bodegadonlucho@gmail.com', '01-5478963', '2025-05-02 16:20:00'),
('DNI', '41236589', 'Gladys', 'Huanca Pari', 'gladys.huanca@gmail.com', '959874123', '2025-07-19 11:00:00'),
('CE', '001234567', 'Andrés Eduardo', 'Márquez Pinto', 'andres.marquez@gmail.com', '936587412', '2025-09-08 19:40:00'),
('RUC', '20548796321', 'Restaurante El Buen Sabor S.A.C.', NULL, 'compras@elbuensabor.pe', '01-2654789', '2025-10-27 08:15:00'),
('DNI', '76451238', 'Valeria Sofía', 'Cruz Medina', 'vale.cruzm@gmail.com', '987456321', '2026-02-02 17:25:00'),
('DNI', '43698521', 'Wilfredo', 'Ccori Mamani', NULL, '958123476', '2026-06-30 13:10:00'),
('DNI', '08452169', 'Teresa', 'Villanueva Campos', 'tere.villanueva@yahoo.com', '994512367', '2023-11-18 10:05:00'),
('DNI', '71589632', 'Luis Fernando', 'Chávez Arana', 'lfchavez@gmail.com', '923654178', '2024-04-09 20:30:00'),
('DNI', '47852136', 'Rocío del Pilar', 'Gamarra Silva', 'rocio.gamarra@gmail.com', '981236547', '2024-08-22 15:40:00'),
('DNI', '74123658', 'Jean Pierre', 'Sánchez Olivares', 'jp.sanchez@outlook.com', '965412378', '2024-12-01 11:25:00'),
('DNI', '10254789', 'Hilda Esperanza', 'Rosales Tello', NULL, '014587236', '2025-02-17 09:50:00'),
('DNI', '72365418', 'Alexandra', 'Meza Fuentes', 'alexandra.meza@gmail.com', '947123658', '2025-04-30 18:05:00'),
('DNI', '45123698', 'Óscar Martín', 'Llerena Bustamante', 'oscar.llerena@gmail.com', '956321784', '2025-06-14 12:20:00'),
('DNI', '29654781', 'Eulogia', 'Condori Huamaní', NULL, '054231478', '2025-07-25 08:40:00'),
('DNI', '70854123', 'Piero Alessandro', 'Ugarte Valdivia', 'piero.ugarte@gmail.com', '958741023', '2025-08-03 16:55:00'),
('DNI', '48521367', 'Karina Lizbeth', 'Torres Coaguila', 'karina.torresc@hotmail.com', '959123478', '2025-09-19 19:10:00'),
('DNI', '75214896', 'Mathías', 'Linares Begazo', 'mathias.linares@gmail.com', '973214568', '2026-01-11 10:35:00'),
('DNI', '06325874', 'Augusto', 'Bermúdez Prado', 'augusto.bermudez@gmail.com', '999874521', '2026-03-08 13:45:00'),
('DNI', '73698524', 'Camila Andrea', 'Espinoza Reátegui', 'cami.espinoza@gmail.com', '936985214', '2026-05-21 17:00:00'),
('CE', '002587413', 'María Gabriela', 'Rondón Pérez', 'mg.rondon@gmail.com', '912478563', '2026-04-02 12:15:00'),
('RUC', '10427896531', 'Huamán Rojas Elvira', NULL, 'minimarket.elvira@gmail.com', '945632178', '2025-03-26 09:30:00'),
('RUC', '20601478523', 'Inversiones La Despensa S.A.C.', NULL, 'logistica@ladespensa.pe', '01-4523698', '2025-11-10 10:00:00'),
('RUC', '20498563217', 'Colegio Santa Ana del Sur S.A.C.', NULL, 'administracion@santaana.edu.pe', '054-258963', '2026-02-20 08:30:00'),
('RUC', '20512369874', 'Chifa Hong Kong Express S.A.C.', NULL, 'compras@hkexpress.pe', '01-3654128', '2026-07-14 11:45:00');

INSERT INTO compras_proveedores (id_proveedor, id_sucursal, id_empleado, nro_documento, fecha_compra, estado) VALUES
(2, 1,  6, 'F001-004512', '2026-10-30', 'RECIBIDA'),
(4, 2,  7, 'F002-001208', '2026-11-03', 'RECIBIDA'),
(1, 4, 19, 'F001-009870', '2026-11-06', 'RECIBIDA'),
(5, 1,  6, 'F003-000874', '2026-11-09', 'RECIBIDA'),
(3, 3, 12, 'F001-002236', '2026-11-12', 'RECIBIDA'),
(1, 2,  7, 'F001-009915', '2026-11-15', 'RECIBIDA'),
(6, 2,  7, 'E001-000321', '2026-11-24', 'PENDIENTE'),
(5, 4, 19, 'F003-000901', '2026-11-25', 'PENDIENTE');

INSERT INTO detalle_compras (id_compra, id_producto, cantidad, costo_unitario) VALUES
(1, 12, 30, 9.10), (1, 15, 24, 5.40), (1, 13, 20, 7.10), (1, 32, 18, 8.60), (1, 34, 36, 4.10),
(2,  7, 36, 5.20), (2,  8, 40, 2.40), (2, 14, 30, 2.30), (2, 16, 24, 9.00), (2, 25, 30, 5.30),
(3,  2, 20, 17.50), (3,  3, 24, 7.60), (3,  4, 30, 3.20), (3, 17, 12, 16.80), (3, 35, 20, 5.90),
(4,  9, 12, 24.50), (4, 10, 20, 14.20), (4, 19, 24, 5.90), (4, 20, 18, 11.20), (4, 27, 10, 27.40),
(5,  2, 15, 17.50), (5,  7, 24, 5.20), (5, 23, 20, 6.90), (5, 31, 30, 4.50),
(6,  2, 25, 17.50), (6,  4, 40, 3.20), (6,  6, 48, 4.80), (6, 28, 20, 4.80),
(7, 12, 30, 9.10),
(8, 15, 24, 5.40), (8, 22, 18, 8.10);

INSERT INTO ventas (tipo_comprobante, serie, numero, fecha_venta, id_sucursal, id_empleado, id_cliente, id_metodo_pago) VALUES
('BOLETA' , 'B001',  1, '2026-11-03 19:25:00', 1,  4,    3, 3),
('BOLETA' , 'B001',  2, '2026-11-04 13:40:00', 1,  5, NULL, 2),
('FACTURA', 'F001',  1, '2026-11-07 14:20:00', 1,  5,   28, 1),
('BOLETA' , 'B001',  3, '2026-11-08 17:45:00', 1,  5,   22, 3),
('BOLETA' , 'B001',  4, '2026-11-10 21:05:00', 1,  3,   12, 2),
('BOLETA' , 'B001',  5, '2026-11-12 13:30:00', 1,  4, NULL, 1),
('FACTURA', 'F001',  2, '2026-11-15 08:50:00', 1,  4,   26, 2),
('BOLETA' , 'B001',  6, '2026-11-15 11:00:00', 1,  4,   19, 2),
('BOLETA' , 'B001',  7, '2026-11-16 18:25:00', 1,  5,   23, 1),
('BOLETA' , 'B001',  8, '2026-11-17 18:05:00', 1,  5,    1, 1),
('FACTURA', 'F001',  3, '2026-11-18 14:45:00', 1,  4,    8, 1),
('BOLETA' , 'B001',  9, '2026-11-18 21:55:00', 1,  3, NULL, 3),
('BOLETA' , 'B001', 10, '2026-11-20 09:05:00', 1,  4,    4, 3),
('BOLETA' , 'B001', 11, '2026-11-24 16:50:00', 1,  3,    2, 1),
('FACTURA', 'F001',  4, '2026-11-25 20:35:00', 1,  4,   26, 2),
('BOLETA' , 'B001', 12, '2026-11-25 20:45:00', 1,  3,   17, 2),
('BOLETA' , 'B002',  1, '2026-11-01 12:40:00', 2, 10,    2, 1),
('BOLETA' , 'B002',  2, '2026-11-02 18:00:00', 2, 10,    1, 2),
('FACTURA', 'F002',  1, '2026-11-05 11:00:00', 2, 10,   26, 3),
('BOLETA' , 'B002',  3, '2026-11-11 10:50:00', 2,  8,   15, 1),
('BOLETA' , 'B002',  4, '2026-11-11 18:40:00', 2,  8,    1, 3),
('BOLETA' , 'B002',  5, '2026-11-14 18:15:00', 2, 10,    3, 2),
('FACTURA', 'F002',  2, '2026-11-16 14:20:00', 2,  8,   26, 1),
('BOLETA' , 'B002',  6, '2026-11-17 21:20:00', 2,  9,   14, 3),
('BOLETA' , 'B002',  7, '2026-11-18 08:50:00', 2,  9,   14, 3),
('BOLETA' , 'B002',  8, '2026-11-18 08:50:00', 2,  8,   24, 3),
('FACTURA', 'F002',  3, '2026-11-18 14:20:00', 2, 10,   26, 1),
('BOLETA' , 'B002',  9, '2026-11-19 09:10:00', 2, 10,    1, 2),
('BOLETA' , 'B002', 10, '2026-11-21 11:35:00', 2, 10,   23, 2),
('BOLETA' , 'B002', 11, '2026-11-23 16:50:00', 2, 10,   23, 3),
('FACTURA', 'F002',  4, '2026-11-25 10:10:00', 2,  9,   25, 3),
('BOLETA' , 'B002', 12, '2026-11-25 19:25:00', 2, 10,    3, 3),
('BOLETA' , 'B003',  1, '2026-11-05 19:10:00', 3, 13, NULL, 1),
('BOLETA' , 'B003',  2, '2026-11-05 20:50:00', 3, 13,   23, 2),
('FACTURA', 'F003',  1, '2026-11-07 14:40:00', 3, 13,    5, 3),
('BOLETA' , 'B003',  3, '2026-11-07 20:20:00', 3, 13,    3, 1),
('BOLETA' , 'B003',  4, '2026-11-12 18:30:00', 3, 14,   12, 3),
('BOLETA' , 'B003',  5, '2026-11-16 10:40:00', 3, 13,   24, 2),
('FACTURA', 'F003',  2, '2026-11-17 10:40:00', 3, 14,   26, 2),
('BOLETA' , 'B003',  6, '2026-11-18 11:10:00', 3, 14,   22, 1),
('BOLETA' , 'B003',  7, '2026-11-18 17:55:00', 3, 13,    9, 2),
('BOLETA' , 'B003',  8, '2026-11-20 16:55:00', 3, 13,   10, 2),
('FACTURA', 'F003',  3, '2026-11-22 21:25:00', 3, 14,   28, 2),
('BOLETA' , 'B003',  9, '2026-11-25 21:55:00', 3, 14,   24, 3),
('BOLETA' , 'B004',  1, '2026-11-01 12:45:00', 4, 18, NULL, 2),
('BOLETA' , 'B004',  2, '2026-11-03 10:50:00', 4, 17,   21, 3),
('FACTURA', 'F004',  1, '2026-11-03 12:15:00', 4, 17,   25, 2),
('BOLETA' , 'B004',  3, '2026-11-07 18:50:00', 4, 18,    6, 2),
('BOLETA' , 'B004',  4, '2026-11-09 09:55:00', 4, 18,   20, 3),
('BOLETA' , 'B004',  5, '2026-11-16 08:20:00', 4, 17, NULL, 3),
('FACTURA', 'F004',  2, '2026-11-16 21:00:00', 4, 18,   27, 2),
('BOLETA' , 'B004',  6, '2026-11-17 18:00:00', 4, 17,    6, 3),
('BOLETA' , 'B004',  7, '2026-11-18 18:40:00', 4, 18, NULL, 2),
('BOLETA' , 'B004',  8, '2026-11-19 16:15:00', 4, 18, NULL, 1),
('FACTURA', 'F004',  3, '2026-11-21 08:35:00', 4, 18,   25, 2),
('BOLETA' , 'B004',  9, '2026-11-24 16:10:00', 4, 17,   20, 3);

INSERT INTO detalle_ventas (id_venta, id_producto, cantidad, precio_unitario, descuento) VALUES
(1, 19, 3, 8.50, 0.00), (1, 30, 4, 5.90, 2.36), (1, 10, 1, 19.90, 0.00), (1, 20, 4, 15.90, 0.00), (1, 2, 3, 23.90, 0.00),
(2, 2, 1, 23.90, 0.00), (2, 15, 4, 7.20, 0.00), (2, 9, 4, 32.90, 0.00), (2, 4, 1, 4.60, 0.00), (2, 34, 4, 5.60, 0.00),
(3, 20, 6, 15.90, 4.77), (3, 33, 24, 10.90, 0.00), (3, 31, 18, 6.40, 0.00), (3, 26, 19, 9.50, 0.00), (3, 14, 10, 3.50, 0.00), (3, 7, 19, 7.50, 0.00),
(4, 3, 1, 10.50, 0.00), (4, 19, 3, 8.50, 0.00), (4, 21, 2, 21.90, 0.00), (4, 30, 4, 5.90, 0.00),
(5, 13, 4, 9.90, 0.00), (5, 27, 1, 36.50, 1.83), (5, 10, 2, 19.90, 0.00),
(6, 23, 2, 9.90, 0.00), (6, 10, 4, 19.90, 0.00), (6, 1, 3, 4.20, 0.63), (6, 21, 2, 21.90, 0.00), (6, 32, 3, 11.90, 0.00),
(7, 1, 3, 4.20, 0.00), (7, 7, 24, 7.50, 0.00), (7, 25, 4, 7.90, 3.16), (7, 5, 14, 3.80, 0.00),
(8, 30, 2, 5.90, 0.00),
(9, 22, 4, 11.50, 2.30), (9, 30, 1, 5.90, 0.00), (9, 15, 1, 7.20, 0.00), (9, 5, 2, 3.80, 0.00),
(10, 14, 2, 3.50, 0.00), (10, 34, 4, 5.60, 0.00), (10, 9, 1, 32.90, 0.00), (10, 11, 2, 9.40, 0.00), (10, 22, 3, 11.50, 0.00), (10, 28, 4, 6.90, 0.00),
(11, 8, 11, 3.90, 2.15), (11, 34, 18, 5.60, 0.00), (11, 18, 17, 7.90, 0.00), (11, 7, 9, 7.50, 0.00), (11, 28, 15, 6.90, 0.00), (11, 32, 15, 11.90, 0.00),
(12, 8, 1, 3.90, 0.00), (12, 18, 1, 7.90, 0.00), (12, 14, 2, 3.50, 0.35), (12, 19, 3, 8.50, 0.00), (12, 9, 2, 32.90, 0.00),
(13, 5, 2, 3.80, 0.00), (13, 19, 1, 8.50, 0.85), (13, 21, 4, 21.90, 0.00),
(14, 20, 1, 15.90, 0.00), (14, 8, 3, 3.90, 0.00),
(15, 14, 20, 3.50, 0.00), (15, 30, 12, 5.90, 0.00), (15, 28, 15, 6.90, 10.35), (15, 8, 4, 3.90, 0.00), (15, 22, 14, 11.50, 0.00), (15, 12, 7, 12.90, 0.00),
(16, 35, 2, 8.40, 0.00), (16, 22, 1, 11.50, 1.15), (16, 13, 3, 9.90, 1.49), (16, 4, 3, 4.60, 0.00), (16, 8, 4, 3.90, 0.00),
(17, 10, 3, 19.90, 0.00), (17, 26, 2, 9.50, 0.00), (17, 24, 4, 8.90, 0.00), (17, 15, 4, 7.20, 0.00), (17, 18, 3, 7.90, 0.00), (17, 27, 4, 36.50, 0.00),
(18, 27, 3, 36.50, 0.00), (18, 3, 3, 10.50, 0.00), (18, 12, 1, 12.90, 0.00), (18, 6, 1, 6.90, 0.00), (18, 20, 3, 15.90, 0.00),
(19, 7, 14, 7.50, 0.00), (19, 6, 13, 6.90, 4.49), (19, 10, 9, 19.90, 0.00), (19, 25, 13, 7.90, 0.00),
(20, 1, 2, 4.20, 0.00), (20, 31, 1, 6.40, 0.00), (20, 28, 2, 6.90, 0.00), (20, 23, 1, 9.90, 0.00),
(21, 24, 2, 8.90, 0.00), (21, 20, 2, 15.90, 0.00), (21, 14, 3, 3.50, 0.00),
(22, 20, 4, 15.90, 0.00), (22, 8, 1, 3.90, 0.00), (22, 23, 2, 9.90, 0.00),
(23, 6, 12, 6.90, 0.00), (23, 32, 11, 11.90, 0.00), (23, 20, 8, 15.90, 0.00),
(24, 26, 2, 9.50, 0.00), (24, 21, 3, 21.90, 0.00), (24, 12, 3, 12.90, 0.00), (24, 13, 4, 9.90, 0.00), (24, 35, 4, 8.40, 0.00), (24, 15, 2, 7.20, 0.00),
(25, 18, 4, 7.90, 0.00),
(26, 22, 3, 11.50, 0.00), (26, 10, 4, 19.90, 0.00), (26, 8, 4, 3.90, 1.56),
(27, 32, 10, 11.90, 0.00), (27, 35, 24, 8.40, 0.00), (27, 34, 16, 5.60, 0.00),
(28, 17, 4, 22.90, 0.00), (28, 9, 1, 32.90, 0.00), (28, 22, 1, 11.50, 0.00), (28, 27, 3, 36.50, 0.00), (28, 31, 2, 6.40, 0.00),
(29, 24, 1, 8.90, 0.00), (29, 6, 2, 6.90, 0.00), (29, 13, 2, 9.90, 0.00), (29, 35, 2, 8.40, 0.00), (29, 1, 1, 4.20, 0.00),
(30, 9, 1, 32.90, 0.00), (30, 7, 2, 7.50, 0.00), (30, 2, 4, 23.90, 0.00), (30, 18, 3, 7.90, 0.00), (30, 27, 3, 36.50, 0.00),
(31, 3, 15, 10.50, 0.00), (31, 32, 18, 11.90, 0.00), (31, 9, 12, 32.90, 0.00), (31, 2, 6, 23.90, 0.00), (31, 31, 5, 6.40, 0.00),
(32, 33, 3, 10.90, 0.00), (32, 20, 3, 15.90, 0.00), (32, 31, 1, 6.40, 0.00), (32, 6, 2, 6.90, 0.00), (32, 28, 4, 6.90, 0.00), (32, 17, 2, 22.90, 2.29),
(33, 11, 3, 9.40, 0.00), (33, 12, 2, 12.90, 0.00), (33, 6, 1, 6.90, 0.00), (33, 5, 2, 3.80, 0.00), (33, 34, 4, 5.60, 0.00), (33, 25, 1, 7.90, 0.00),
(34, 19, 2, 8.50, 0.00), (34, 31, 1, 6.40, 0.00), (34, 18, 1, 7.90, 0.79), (34, 5, 3, 3.80, 0.00), (34, 13, 2, 9.90, 0.00),
(35, 6, 9, 6.90, 0.00), (35, 8, 17, 3.90, 0.00), (35, 31, 18, 6.40, 0.00), (35, 20, 10, 15.90, 0.00), (35, 7, 24, 7.50, 0.00), (35, 14, 21, 3.50, 0.00),
(36, 4, 2, 4.60, 0.00), (36, 3, 4, 10.50, 0.00), (36, 14, 4, 3.50, 0.70), (36, 29, 3, 1.50, 0.00), (36, 6, 3, 6.90, 0.00), (36, 34, 4, 5.60, 0.00),
(37, 5, 2, 3.80, 0.00), (37, 4, 4, 4.60, 0.00), (37, 25, 1, 7.90, 0.00),
(38, 19, 1, 8.50, 0.00), (38, 14, 3, 3.50, 0.53), (38, 25, 1, 7.90, 0.00),
(39, 29, 8, 1.50, 1.20), (39, 20, 6, 15.90, 0.00), (39, 25, 12, 7.90, 4.74), (39, 1, 6, 4.20, 0.00), (39, 5, 3, 3.80, 1.14), (39, 13, 8, 9.90, 0.00),
(40, 34, 2, 5.60, 0.00), (40, 8, 3, 3.90, 0.00), (40, 16, 4, 12.50, 0.00),
(41, 26, 4, 9.50, 0.00), (41, 20, 1, 15.90, 0.00),
(42, 23, 3, 9.90, 0.00), (42, 19, 4, 8.50, 0.00), (42, 5, 1, 3.80, 0.00), (42, 12, 2, 12.90, 0.00), (42, 8, 1, 3.90, 0.00), (42, 34, 2, 5.60, 0.00),
(43, 4, 10, 4.60, 2.30), (43, 34, 20, 5.60, 0.00), (43, 18, 3, 7.90, 1.19), (43, 16, 5, 12.50, 0.00), (43, 1, 24, 4.20, 0.00), (43, 8, 21, 3.90, 8.19),
(44, 34, 4, 5.60, 0.00),
(45, 24, 2, 8.90, 1.78), (45, 3, 4, 10.50, 0.00),
(46, 7, 3, 7.50, 0.00), (46, 10, 2, 19.90, 0.00), (46, 35, 1, 8.40, 0.00), (46, 30, 2, 5.90, 0.00), (46, 8, 2, 3.90, 0.00),
(47, 27, 4, 36.50, 0.00), (47, 30, 19, 5.90, 0.00), (47, 4, 22, 4.60, 0.00), (47, 6, 15, 6.90, 5.18), (47, 1, 24, 4.20, 0.00),
(48, 34, 2, 5.60, 0.00), (48, 32, 1, 11.90, 0.00),
(49, 32, 2, 11.90, 0.00), (49, 4, 2, 4.60, 0.00),
(50, 3, 3, 10.50, 0.00), (50, 6, 3, 6.90, 2.07), (50, 1, 2, 4.20, 0.00), (50, 28, 1, 6.90, 0.00),
(51, 24, 18, 8.90, 0.00), (51, 3, 13, 10.50, 0.00), (51, 17, 7, 22.90, 0.00), (51, 12, 14, 12.90, 0.00),
(52, 8, 3, 3.90, 0.00), (52, 35, 1, 8.40, 0.00), (52, 13, 2, 9.90, 0.00), (52, 17, 4, 22.90, 0.00), (52, 10, 3, 19.90, 0.00),
(53, 16, 1, 12.50, 0.00), (53, 24, 2, 8.90, 0.00), (53, 10, 4, 19.90, 0.00), (53, 7, 2, 7.50, 0.00), (53, 28, 4, 6.90, 0.00), (53, 13, 1, 9.90, 0.00),
(54, 30, 3, 5.90, 0.00), (54, 13, 3, 9.90, 0.00), (54, 22, 3, 11.50, 0.00), (54, 10, 2, 19.90, 3.98), (54, 28, 4, 6.90, 0.00),
(55, 1, 23, 4.20, 0.00), (55, 4, 9, 4.60, 0.00), (55, 10, 10, 19.90, 0.00), (55, 8, 21, 3.90, 4.09), (55, 7, 7, 7.50, 0.00), (55, 27, 7, 36.50, 0.00),
(56, 22, 1, 11.50, 0.00), (56, 10, 3, 19.90, 0.00), (56, 15, 3, 7.20, 0.00), (56, 13, 1, 9.90, 0.00), (56, 1, 2, 4.20, 0.00);


INSERT INTO movimientos_puntos (id_cliente, id_venta, tipo, puntos, fecha, detalle)
SELECT id_cliente, id_venta, 'ACUMULA', FLOOR(total / 10), fecha_venta,
       CONCAT('Compra ', serie, '-', LPAD(numero, 8, '0'))
FROM ventas
WHERE id_cliente IS NOT NULL
  AND FLOOR(total / 10) > 0;

INSERT INTO movimientos_puntos (id_cliente, id_venta, tipo, puntos, fecha, detalle) VALUES
(5, NULL, 'CANJE',  10, '2026-11-25 10:00:00', 'canje por vale de S/ 10'),
(1, NULL, 'AJUSTE', 15, '2026-11-01 08:00:00', 'bono de bienvenida al programa');

UPDATE clientes c
SET c.puntos = (
    SELECT COALESCE(SUM(CASE WHEN m.tipo = 'CANJE' THEN -m.puntos ELSE m.puntos END), 0)
    FROM movimientos_puntos m
    WHERE m.id_cliente = c.id_cliente
)
WHERE c.id_cliente > 0;

USE supermercado_tottus_mysql;

CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_catalogo_productos AS
SELECT p.id_producto, p.codigo_barras, p.nombre AS producto, p.presentacion,
       c.nombre AS categoria, m.nombre AS marca, p.precio_venta, p.activo
FROM productos p JOIN categorias c ON c.id_categoria=p.id_categoria
JOIN marcas m ON m.id_marca=p.id_marca;

CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_inventario AS
SELECT i.id_sucursal, s.nombre AS sucursal, i.id_producto, p.nombre AS producto,
       i.stock_actual, i.stock_minimo, i.ultima_actualizacion,
       CASE WHEN i.stock_actual=0 THEN 'AGOTADO'
            WHEN i.stock_actual<=i.stock_minimo THEN 'STOCK BAJO'
            ELSE 'DISPONIBLE' END AS estado_stock
FROM inventario_sucursal i JOIN sucursales s USING (id_sucursal)
JOIN productos p USING (id_producto);

CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_alertas_stock AS
SELECT * FROM vw_inventario WHERE stock_actual<=stock_minimo;

CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_ventas_diarias AS
SELECT DATE(v.fecha_venta) AS fecha, v.id_sucursal, s.nombre AS sucursal,
       COUNT(*) AS cantidad_ventas, SUM(v.total) AS importe_total,
       ROUND(AVG(v.total),2) AS ticket_promedio
FROM ventas v JOIN sucursales s USING (id_sucursal)
WHERE v.estado='EMITIDA'
GROUP BY DATE(v.fecha_venta), v.id_sucursal, s.nombre;

CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_detalle_ventas AS
SELECT v.id_venta, v.fecha_venta, v.serie, v.numero, v.estado,
       v.id_sucursal, s.nombre AS sucursal, d.id_producto, p.nombre AS producto,
       d.cantidad, d.precio_unitario, d.descuento, d.subtotal
FROM ventas v JOIN detalle_ventas d USING (id_venta)
JOIN productos p USING (id_producto) JOIN sucursales s USING (id_sucursal);

CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_productos_vendidos AS
SELECT p.id_producto, p.nombre AS producto, SUM(d.cantidad) AS unidades_vendidas,
       SUM(d.subtotal) AS importe_ventas
FROM detalle_ventas d JOIN ventas v USING (id_venta)
JOIN productos p USING (id_producto) WHERE v.estado='EMITIDA'
GROUP BY p.id_producto,p.nombre;

CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_compras AS
SELECT c.id_compra,c.fecha_compra,c.nro_documento,p.razon_social AS proveedor,
       s.nombre AS sucursal,c.total,c.estado
FROM compras_proveedores c JOIN proveedores p USING (id_proveedor)
JOIN sucursales s USING (id_sucursal);

CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_empleados AS
SELECT e.id_empleado,e.nombres,e.apellidos,c.nombre AS cargo,
       s.nombre AS sucursal,t.nombre AS turno,e.activo
FROM empleados e JOIN cargos c USING (id_cargo)
JOIN sucursales s USING (id_sucursal) JOIN turnos t USING (id_turno);

CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_clientes_puntos AS
SELECT id_cliente,puntos,fecha_registro FROM clientes;

CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_ventas_metodo_pago AS
SELECT DATE(v.fecha_venta) AS fecha,m.nombre AS metodo_pago,
       COUNT(*) AS cantidad_ventas,SUM(v.total) AS importe_total
FROM ventas v JOIN metodos_pago m USING (id_metodo_pago)
WHERE v.estado='EMITIDA' GROUP BY DATE(v.fecha_venta),m.nombre;

CREATE ROLE IF NOT EXISTS 'rk_super_admin', 'rk_super_gerencia',
    'rk_super_caja', 'rk_super_almacen', 'rk_super_compras', 'rk_super_analista';
GRANT ALL PRIVILEGES ON supermercado_tottus_mysql.* TO 'rk_super_admin';
GRANT SELECT ON supermercado_tottus_mysql.vw_catalogo_productos TO 'rk_super_gerencia';
GRANT SELECT ON supermercado_tottus_mysql.vw_inventario TO 'rk_super_gerencia';
GRANT SELECT ON supermercado_tottus_mysql.vw_alertas_stock TO 'rk_super_gerencia';
GRANT SELECT ON supermercado_tottus_mysql.vw_ventas_diarias TO 'rk_super_gerencia';
GRANT SELECT ON supermercado_tottus_mysql.vw_detalle_ventas TO 'rk_super_gerencia';
GRANT SELECT ON supermercado_tottus_mysql.vw_productos_vendidos TO 'rk_super_gerencia';
GRANT SELECT ON supermercado_tottus_mysql.vw_compras TO 'rk_super_gerencia';
GRANT SELECT ON supermercado_tottus_mysql.vw_empleados TO 'rk_super_gerencia';
GRANT SELECT ON supermercado_tottus_mysql.vw_clientes_puntos TO 'rk_super_gerencia';
GRANT SELECT ON supermercado_tottus_mysql.vw_ventas_metodo_pago TO 'rk_super_gerencia';
GRANT SELECT ON supermercado_tottus_mysql.vw_catalogo_productos TO 'rk_super_caja';
GRANT SELECT ON supermercado_tottus_mysql.vw_inventario TO 'rk_super_caja';
GRANT SELECT ON supermercado_tottus_mysql.vw_clientes_puntos TO 'rk_super_caja';
GRANT SELECT ON supermercado_tottus_mysql.metodos_pago TO 'rk_super_caja';
GRANT SELECT ON supermercado_tottus_mysql.sucursales TO 'rk_super_caja';
GRANT SELECT ON supermercado_tottus_mysql.vw_empleados TO 'rk_super_caja';
GRANT SELECT ON supermercado_tottus_mysql.vw_catalogo_productos TO 'rk_super_almacen';
GRANT SELECT ON supermercado_tottus_mysql.vw_inventario TO 'rk_super_almacen';
GRANT SELECT ON supermercado_tottus_mysql.vw_alertas_stock TO 'rk_super_almacen';
GRANT SELECT ON supermercado_tottus_mysql.vw_catalogo_productos TO 'rk_super_compras';
GRANT SELECT ON supermercado_tottus_mysql.vw_inventario TO 'rk_super_compras';
GRANT SELECT ON supermercado_tottus_mysql.vw_alertas_stock TO 'rk_super_compras';
GRANT SELECT ON supermercado_tottus_mysql.vw_compras TO 'rk_super_compras';
GRANT SELECT ON supermercado_tottus_mysql.proveedores TO 'rk_super_compras';
GRANT SELECT ON supermercado_tottus_mysql.sucursales TO 'rk_super_compras';
GRANT SELECT ON supermercado_tottus_mysql.vw_empleados TO 'rk_super_compras';
GRANT SELECT ON supermercado_tottus_mysql.vw_catalogo_productos TO 'rk_super_analista';
GRANT SELECT ON supermercado_tottus_mysql.vw_inventario TO 'rk_super_analista';
GRANT SELECT ON supermercado_tottus_mysql.vw_alertas_stock TO 'rk_super_analista';
GRANT SELECT ON supermercado_tottus_mysql.vw_ventas_diarias TO 'rk_super_analista';
GRANT SELECT ON supermercado_tottus_mysql.vw_productos_vendidos TO 'rk_super_analista';
GRANT SELECT ON supermercado_tottus_mysql.vw_ventas_metodo_pago TO 'rk_super_analista';

GRANT SELECT (id_venta,serie,numero,fecha_venta,id_sucursal,id_empleado,id_cliente,id_metodo_pago,total,estado,tipo_comprobante),
INSERT (tipo_comprobante,serie,numero,id_sucursal,id_empleado,id_cliente,id_metodo_pago)
ON supermercado_tottus_mysql.ventas TO 'rk_super_caja';
GRANT INSERT (id_venta,id_producto,cantidad,precio_unitario,descuento)
ON supermercado_tottus_mysql.detalle_ventas TO 'rk_super_caja';
GRANT SELECT (id_cliente,tipo_documento,nro_documento,nombres,apellidos),
INSERT (tipo_documento,nro_documento,nombres,apellidos,correo,telefono)
ON supermercado_tottus_mysql.clientes TO 'rk_super_caja';
GRANT SELECT, UPDATE (stock_minimo) ON supermercado_tottus_mysql.inventario_sucursal TO 'rk_super_almacen';
GRANT INSERT (id_proveedor,id_sucursal,id_empleado,nro_documento,fecha_compra,estado)
ON supermercado_tottus_mysql.compras_proveedores TO 'rk_super_compras';
GRANT INSERT (id_compra,id_producto,cantidad,costo_unitario)
ON supermercado_tottus_mysql.detalle_compras TO 'rk_super_compras';
GRANT INSERT, UPDATE (razon_social,contacto,telefono,correo,activo)
ON supermercado_tottus_mysql.proveedores TO 'rk_super_compras';
