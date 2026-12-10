USE superandino;

DELIMITER $$

CREATE TRIGGER trg_movimiento_puntos_ai
AFTER INSERT ON movimientos_puntos
FOR EACH ROW
BEGIN
    DECLARE variacion INT;
    SET variacion = IF(NEW.tipo IN ('CANJE', 'ANULACION'), -NEW.puntos, NEW.puntos);

    UPDATE clientes
    SET puntos = puntos + variacion
    WHERE id_cliente = NEW.id_cliente AND puntos + variacion >= 0;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saldo de puntos insuficiente';
    END IF;
END$$

CREATE TRIGGER trg_venta_bu
BEFORE UPDATE ON ventas
FOR EACH ROW
BEGIN
    IF NEW.id_sucursal <> OLD.id_sucursal OR NOT (NEW.id_cliente <=> OLD.id_cliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La sucursal y el cliente de la venta son inmutables';
    END IF;

    IF NEW.estado <> OLD.estado THEN
        IF OLD.estado <> 'EMITIDA' OR NEW.estado <> 'ANULADA' OR NEW.total <> OLD.total THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transición de venta no permitida';
        END IF;

        INSERT INTO inventario_sucursal (id_sucursal, id_producto, stock_actual)
        SELECT OLD.id_sucursal, devoluciones.id_producto, devoluciones.cantidad
        FROM (
            SELECT id_producto, cantidad FROM detalle_ventas WHERE id_venta = OLD.id_venta
        ) AS devoluciones
        ORDER BY devoluciones.id_producto
        ON DUPLICATE KEY UPDATE stock_actual = inventario_sucursal.stock_actual + devoluciones.cantidad;

        IF OLD.id_cliente IS NOT NULL AND OLD.total >= 10 THEN
            INSERT INTO movimientos_puntos (id_cliente, id_venta, tipo, puntos, detalle)
            VALUES (OLD.id_cliente, OLD.id_venta, 'ANULACION', FLOOR(OLD.total / 10), 'Anulación de venta');
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_detalle_venta_bi
BEFORE INSERT ON detalle_ventas
FOR EACH ROW
BEGIN
    DECLARE estado_venta VARCHAR(10);

    SELECT estado INTO estado_venta
    FROM ventas WHERE id_venta = NEW.id_venta FOR UPDATE;

    IF estado_venta IS NULL OR estado_venta <> 'EMITIDA' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El detalle requiere una venta emitida';
    END IF;
END$$

CREATE TRIGGER trg_detalle_venta_ai
AFTER INSERT ON detalle_ventas
FOR EACH ROW
BEGIN
    DECLARE sucursal INT;
    DECLARE cliente INT;
    DECLARE importe_anterior DECIMAL(10,2);
    DECLARE fecha DATETIME;
    DECLARE puntos_ganados INT;

    SELECT id_sucursal, id_cliente, total, fecha_venta
    INTO sucursal, cliente, importe_anterior, fecha
    FROM ventas WHERE id_venta = NEW.id_venta FOR UPDATE;

    UPDATE inventario_sucursal
    SET stock_actual = stock_actual - NEW.cantidad
    WHERE id_sucursal = sucursal AND id_producto = NEW.id_producto
      AND stock_actual >= NEW.cantidad;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente para el producto en esta sucursal';
    END IF;

    UPDATE ventas SET total = importe_anterior + NEW.subtotal
    WHERE id_venta = NEW.id_venta;

    SET puntos_ganados = FLOOR((importe_anterior + NEW.subtotal) / 10) - FLOOR(importe_anterior / 10);
    IF cliente IS NOT NULL AND puntos_ganados > 0 THEN
        INSERT INTO movimientos_puntos (id_cliente, id_venta, tipo, puntos, fecha, detalle)
        VALUES (cliente, NEW.id_venta, 'ACUMULA', puntos_ganados, fecha, 'Puntos por venta');
    END IF;
END$$

CREATE TRIGGER trg_compra_bi
BEFORE INSERT ON compras_proveedores
FOR EACH ROW
BEGIN
    IF NEW.estado <> 'PENDIENTE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La compra debe empezar como pendiente';
    END IF;
END$$

CREATE TRIGGER trg_compra_bu
BEFORE UPDATE ON compras_proveedores
FOR EACH ROW
BEGIN
    IF NEW.id_sucursal <> OLD.id_sucursal THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La sucursal de la compra es inmutable';
    END IF;

    IF NEW.estado <> OLD.estado THEN
        IF OLD.estado <> 'PENDIENTE' OR NEW.total <> OLD.total THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transición de compra no permitida';
        END IF;

        IF NEW.estado = 'RECIBIDA' THEN
            INSERT INTO inventario_sucursal (id_sucursal, id_producto, stock_actual)
            SELECT OLD.id_sucursal, entradas.id_producto, entradas.cantidad
            FROM (
                SELECT id_producto, cantidad FROM detalle_compras WHERE id_compra = OLD.id_compra
            ) AS entradas
            ORDER BY entradas.id_producto
            ON DUPLICATE KEY UPDATE stock_actual = inventario_sucursal.stock_actual + entradas.cantidad;

            IF ROW_COUNT() = 0 THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La compra requiere al menos una línea para recibirse';
            END IF;
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_detalle_compra_bi
BEFORE INSERT ON detalle_compras
FOR EACH ROW
BEGIN
    DECLARE estado_compra VARCHAR(10);

    SELECT estado INTO estado_compra
    FROM compras_proveedores WHERE id_compra = NEW.id_compra FOR UPDATE;

    IF estado_compra IS NULL OR estado_compra <> 'PENDIENTE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El detalle requiere una compra pendiente';
    END IF;
END$$

CREATE TRIGGER trg_detalle_compra_ai
AFTER INSERT ON detalle_compras
FOR EACH ROW
BEGIN
    UPDATE compras_proveedores SET total = total + NEW.subtotal
    WHERE id_compra = NEW.id_compra;
END$$

CREATE TRIGGER trg_detalle_venta_bu
BEFORE UPDATE ON detalle_ventas FOR EACH ROW
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El detalle de venta es inmutable'$$

CREATE TRIGGER trg_detalle_venta_bd
BEFORE DELETE ON detalle_ventas FOR EACH ROW
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El detalle de venta es inmutable'$$

CREATE TRIGGER trg_detalle_compra_bu
BEFORE UPDATE ON detalle_compras FOR EACH ROW
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El detalle de compra es inmutable'$$

CREATE TRIGGER trg_detalle_compra_bd
BEFORE DELETE ON detalle_compras FOR EACH ROW
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El detalle de compra es inmutable'$$

CREATE TRIGGER trg_movimiento_puntos_bu
BEFORE UPDATE ON movimientos_puntos FOR EACH ROW
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El movimiento de puntos es inmutable'$$

CREATE TRIGGER trg_movimiento_puntos_bd
BEFORE DELETE ON movimientos_puntos FOR EACH ROW
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El movimiento de puntos es inmutable'$$

CREATE PROCEDURE recibir_compra(IN compra INT)
SQL SECURITY DEFINER
BEGIN
    UPDATE compras_proveedores
    SET estado = 'RECIBIDA'
    WHERE id_compra = compra AND estado = 'PENDIENTE';

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La compra no existe o ya no está pendiente';
    END IF;
END$$

DELIMITER ;
