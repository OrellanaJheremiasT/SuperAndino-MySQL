CREATE ROLE IF NOT EXISTS 'rol_superandino_admin', 'rol_superandino_gerencia',
    'rol_superandino_caja', 'rol_superandino_almacen', 'rol_superandino_compras', 'rol_superandino_analista';
GRANT ALL PRIVILEGES ON superandino.* TO 'rol_superandino_admin';
GRANT SELECT ON superandino.vw_catalogo_productos TO 'rol_superandino_gerencia';
GRANT SELECT ON superandino.vw_inventario TO 'rol_superandino_gerencia';
GRANT SELECT ON superandino.vw_alertas_stock TO 'rol_superandino_gerencia';
GRANT SELECT ON superandino.vw_ventas_diarias TO 'rol_superandino_gerencia';
GRANT SELECT ON superandino.vw_detalle_ventas TO 'rol_superandino_gerencia';
GRANT SELECT ON superandino.vw_productos_vendidos TO 'rol_superandino_gerencia';
GRANT SELECT ON superandino.vw_compras TO 'rol_superandino_gerencia';
GRANT SELECT ON superandino.vw_empleados TO 'rol_superandino_gerencia';
GRANT SELECT ON superandino.vw_clientes_puntos TO 'rol_superandino_gerencia';
GRANT SELECT ON superandino.vw_ventas_metodo_pago TO 'rol_superandino_gerencia';
GRANT SELECT ON superandino.vw_catalogo_productos TO 'rol_superandino_caja';
GRANT SELECT ON superandino.vw_inventario TO 'rol_superandino_caja';
GRANT SELECT ON superandino.vw_clientes_puntos TO 'rol_superandino_caja';
GRANT SELECT ON superandino.vw_detalle_ventas TO 'rol_superandino_caja';
GRANT SELECT ON superandino.metodos_pago TO 'rol_superandino_caja';
GRANT SELECT ON superandino.sucursales TO 'rol_superandino_caja';
GRANT SELECT ON superandino.vw_empleados TO 'rol_superandino_caja';
GRANT SELECT ON superandino.vw_catalogo_productos TO 'rol_superandino_almacen';
GRANT SELECT ON superandino.vw_inventario TO 'rol_superandino_almacen';
GRANT SELECT ON superandino.vw_alertas_stock TO 'rol_superandino_almacen';
GRANT SELECT ON superandino.vw_compras TO 'rol_superandino_almacen';
GRANT SELECT ON superandino.vw_catalogo_productos TO 'rol_superandino_compras';
GRANT SELECT ON superandino.vw_inventario TO 'rol_superandino_compras';
GRANT SELECT ON superandino.vw_alertas_stock TO 'rol_superandino_compras';
GRANT SELECT ON superandino.vw_compras TO 'rol_superandino_compras';
GRANT SELECT ON superandino.proveedores TO 'rol_superandino_compras';
GRANT SELECT ON superandino.sucursales TO 'rol_superandino_compras';
GRANT SELECT ON superandino.vw_empleados TO 'rol_superandino_compras';
GRANT SELECT ON superandino.vw_catalogo_productos TO 'rol_superandino_analista';
GRANT SELECT ON superandino.vw_inventario TO 'rol_superandino_analista';
GRANT SELECT ON superandino.vw_alertas_stock TO 'rol_superandino_analista';
GRANT SELECT ON superandino.vw_ventas_diarias TO 'rol_superandino_analista';
GRANT SELECT ON superandino.vw_productos_vendidos TO 'rol_superandino_analista';
GRANT SELECT ON superandino.vw_ventas_metodo_pago TO 'rol_superandino_analista';

GRANT SELECT (id_venta,serie,numero,fecha_venta,id_sucursal,id_empleado,id_cliente,id_metodo_pago,total,estado,tipo_comprobante),
INSERT (tipo_comprobante,serie,numero,id_sucursal,id_empleado,id_cliente,id_metodo_pago)
ON superandino.ventas TO 'rol_superandino_caja';
GRANT INSERT (id_venta,id_producto,cantidad,precio_unitario,descuento)
ON superandino.detalle_ventas TO 'rol_superandino_caja';
GRANT SELECT (id_cliente,tipo_documento,nro_documento,nombres,apellidos),
INSERT (tipo_documento,nro_documento,nombres,apellidos,correo,telefono)
ON superandino.clientes TO 'rol_superandino_caja';
GRANT SELECT, UPDATE (stock_minimo) ON superandino.inventario_sucursal TO 'rol_superandino_almacen';
GRANT INSERT (id_proveedor,id_sucursal,id_empleado,nro_documento,fecha_compra)
ON superandino.compras_proveedores TO 'rol_superandino_compras';
GRANT INSERT (id_compra,id_producto,cantidad,costo_unitario)
ON superandino.detalle_compras TO 'rol_superandino_compras';
GRANT INSERT, UPDATE (razon_social,contacto,telefono,correo,activo)
ON superandino.proveedores TO 'rol_superandino_compras';

GRANT EXECUTE ON PROCEDURE superandino.recibir_compra TO 'rol_superandino_almacen';
GRANT EXECUTE ON PROCEDURE superandino.recibir_compra TO 'rol_superandino_compras';
