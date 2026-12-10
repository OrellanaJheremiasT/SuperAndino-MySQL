USE superandino;

DELIMITER $$

DROP PROCEDURE IF EXISTS prueba_integracion$$
CREATE PROCEDURE prueba_integracion()
BEGIN
    DECLARE venta INT;
    DECLARE compra INT;
    DECLARE producto_nuevo INT;
    DECLARE stock_inicial INT;
    DECLARE stock_segundo INT;
    DECLARE stock_tercero INT;
    DECLARE puntos_iniciales INT;
    DECLARE rechazo BOOLEAN DEFAULT FALSE;
    DECLARE motivo TEXT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF (SELECT COUNT(*) FROM sucursales) < 4 OR (SELECT COUNT(*) FROM productos) < 35
        OR (SELECT COUNT(*) FROM vw_detalle_ventas) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Faltan los datos de demostración';
    END IF;

    SELECT stock_actual INTO stock_inicial FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 1;
    SELECT stock_actual INTO stock_segundo FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 2;
    SELECT stock_actual INTO stock_tercero FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 3;
    SELECT puntos INTO puntos_iniciales FROM clientes WHERE id_cliente = 1;

    INSERT INTO ventas (serie, numero, id_sucursal, id_empleado, id_cliente, id_metodo_pago)
    VALUES ('B999', 1, 1, 3, 1, 1);
    SET venta = LAST_INSERT_ID();

    INSERT INTO detalle_ventas (id_venta, id_producto, cantidad, precio_unitario, descuento)
    VALUES (venta, 1, 2, 6.00, 3.00), (venta, 2, 1, 12.00, 0.00);

    IF (SELECT stock_actual FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 1) <> stock_inicial - 2
        OR (SELECT stock_actual FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 2) <> stock_segundo - 1
        OR (SELECT total FROM ventas WHERE id_venta = venta) <> 21.00
        OR (SELECT puntos FROM clientes WHERE id_cliente = 1) <> puntos_iniciales + 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La venta no actualizó stock, importe o puntos correctamente';
    END IF;
    SELECT 'OK: venta, descuento y acumulación de puntos' AS resultado;

    UPDATE ventas SET estado = 'ANULADA' WHERE id_venta = venta;
    IF (SELECT stock_actual FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 1) <> stock_inicial
        OR (SELECT stock_actual FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 2) <> stock_segundo
        OR (SELECT puntos FROM clientes WHERE id_cliente = 1) <> puntos_iniciales
        OR (SELECT COUNT(*) FROM detalle_ventas WHERE id_venta = venta) <> 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La anulación debe revertir stock y puntos y conservar el detalle';
    END IF;
    SELECT 'OK: anulación de venta' AS resultado;

    INSERT INTO ventas (serie, numero, id_sucursal, id_empleado, id_cliente, id_metodo_pago)
    VALUES ('B999', 2, 1, 3, 1, 1);
    SET venta = LAST_INSERT_ID();

    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' GET DIAGNOSTICS CONDITION 1 motivo = MESSAGE_TEXT;
        INSERT INTO detalle_ventas (id_venta, id_producto, cantidad, precio_unitario)
        VALUES (venta, 1, 1, 20.00), (venta, 3, stock_tercero + 1, 5.00);
    END;
    IF NOT (motivo <=> 'Stock insuficiente para el producto en esta sucursal')
        OR EXISTS (SELECT 1 FROM detalle_ventas WHERE id_venta = venta)
        OR EXISTS (SELECT 1 FROM movimientos_puntos WHERE id_venta = venta)
        OR (SELECT stock_actual FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 1) <> stock_inicial
        OR (SELECT total FROM ventas WHERE id_venta = venta) <> 0.00
        OR (SELECT puntos FROM clientes WHERE id_cliente = 1) <> puntos_iniciales THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El rechazo por falta de stock debe revertir la sentencia completa';
    END IF;
    SELECT 'OK: stock insuficiente y reversión de toda la inserción' AS resultado;

    BEGIN
        DECLARE CONTINUE HANDLER FOR 3819 SET rechazo = TRUE;
        INSERT INTO ventas (tipo_comprobante, serie, numero, id_sucursal, id_empleado, id_metodo_pago)
        VALUES ('FACTURA', 'F999', 1, 1, 3, 1);
    END;
    IF NOT rechazo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una factura sin cliente debe ser rechazada';
    END IF;
    SELECT 'OK: factura sin cliente rechazada' AS resultado;

    SET motivo = NULL;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' GET DIAGNOSTICS CONDITION 1 motivo = MESSAGE_TEXT;
        INSERT INTO movimientos_puntos (id_cliente, tipo, puntos, detalle)
        VALUES (1, 'CANJE', puntos_iniciales + 1, 'Canje inválido de prueba');
    END;
    IF NOT (motivo <=> 'Saldo de puntos insuficiente')
        OR (SELECT puntos FROM clientes WHERE id_cliente = 1) <> puntos_iniciales
        OR EXISTS (SELECT 1 FROM movimientos_puntos WHERE detalle = 'Canje inválido de prueba') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un canje sin saldo debe rechazarse íntegramente';
    END IF;
    SELECT 'OK: canje sin saldo rechazado' AS resultado;

    INSERT INTO productos (codigo_barras, nombre, presentacion, id_categoria, id_marca, precio_venta)
    VALUES ('0000000000099', 'Producto temporal de prueba', 'Unidad', 1, 1, 10.00);
    SET producto_nuevo = LAST_INSERT_ID();

    INSERT INTO compras_proveedores (id_proveedor, id_sucursal, id_empleado, nro_documento, fecha_compra)
    VALUES (1, 1, 6, 'PRUEBA-RECEPCION', CURRENT_DATE());
    SET compra = LAST_INSERT_ID();

    SET motivo = NULL;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' GET DIAGNOSTICS CONDITION 1 motivo = MESSAGE_TEXT;
        CALL recibir_compra(compra);
    END;
    IF NOT (motivo <=> 'La compra requiere al menos una línea para recibirse') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una compra sin líneas no puede recibirse';
    END IF;

    INSERT INTO detalle_compras (id_compra, id_producto, cantidad, costo_unitario)
    VALUES (compra, 1, 5, 4.20), (compra, producto_nuevo, 3, 1.00);
    IF (SELECT stock_actual FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 1) <> stock_inicial
        OR EXISTS (SELECT 1 FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = producto_nuevo)
        OR (SELECT total FROM compras_proveedores WHERE id_compra = compra) <> 24.00 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una compra pendiente solo debe actualizar el total';
    END IF;
    SELECT 'OK: compra pendiente, total y rechazo de compra vacía' AS resultado;

    CALL recibir_compra(compra);
    IF NOT ((SELECT stock_actual FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 1) <=> stock_inicial + 5)
        OR NOT ((SELECT stock_actual FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = producto_nuevo) <=> 3)
        OR (SELECT estado FROM compras_proveedores WHERE id_compra = compra) <> 'RECIBIDA' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Recibir la compra debe crear o aumentar el inventario';
    END IF;

    SET motivo = NULL;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' GET DIAGNOSTICS CONDITION 1 motivo = MESSAGE_TEXT;
        CALL recibir_compra(compra);
    END;
    IF NOT (motivo <=> 'La compra no existe o ya no está pendiente')
        OR (SELECT stock_actual FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 1) <> stock_inicial + 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una segunda recepción no debe sumar stock';
    END IF;
    SELECT 'OK: recepción de compras y rechazo de recepción duplicada' AS resultado;

    SET motivo = NULL;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' GET DIAGNOSTICS CONDITION 1 motivo = MESSAGE_TEXT;
        INSERT INTO detalle_compras (id_compra, id_producto, cantidad, costo_unitario)
        VALUES (compra, 2, 1, 4.00);
    END;
    IF NOT (motivo <=> 'El detalle requiere una compra pendiente')
        OR (SELECT total FROM compras_proveedores WHERE id_compra = compra) <> 24.00
        OR (SELECT stock_actual FROM inventario_sucursal WHERE id_sucursal = 1 AND id_producto = 2) <> stock_segundo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una compra recibida no admite más líneas';
    END IF;
    SELECT 'OK: compra recibida cerrada a nuevas líneas' AS resultado;

    ROLLBACK;
END$$

DELIMITER ;

CALL prueba_integracion();
DROP PROCEDURE prueba_integracion;
