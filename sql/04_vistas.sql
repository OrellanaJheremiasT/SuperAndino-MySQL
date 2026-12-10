USE superandino;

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
SELECT id_sucursal, sucursal, id_producto, producto,
       stock_actual, stock_minimo, ultima_actualizacion, estado_stock
FROM vw_inventario
WHERE stock_actual <= stock_minimo;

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
