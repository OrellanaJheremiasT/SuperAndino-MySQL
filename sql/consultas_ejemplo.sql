USE superandino;

-- Ventas por sucursal durante el periodo de la demo.
SELECT sucursal, SUM(cantidad_ventas) AS comprobantes, SUM(importe_total) AS total_pen
FROM vw_ventas_diarias
WHERE fecha >= '2026-11-01' AND fecha < '2026-12-01'
GROUP BY sucursal
ORDER BY total_pen DESC, sucursal;

-- Productos que alcanzaron o bajaron del mínimo de su sucursal.
SELECT sucursal, producto, stock_actual, stock_minimo, estado_stock
FROM vw_alertas_stock
ORDER BY sucursal, stock_actual, producto;

-- Productos con más unidades vendidas.
SELECT producto, unidades_vendidas, importe_ventas
FROM vw_productos_vendidos
ORDER BY unidades_vendidas DESC, id_producto
LIMIT 10;

-- Detalle de un comprobante, con el precio histórico de cada línea.
SELECT serie, numero, sucursal, producto, cantidad, precio_unitario, descuento, subtotal
FROM vw_detalle_ventas
WHERE serie = 'F001' AND numero = 1
ORDER BY id_producto;
