-- Opcional. MySQL genera una contraseña aleatoria para cada cuenta local.
CREATE USER 'demo_superandino_admin'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rol_superandino_admin' TO 'demo_superandino_admin'@'localhost';
SET DEFAULT ROLE 'rol_superandino_admin' TO 'demo_superandino_admin'@'localhost';

CREATE USER 'demo_superandino_gerencia'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rol_superandino_gerencia' TO 'demo_superandino_gerencia'@'localhost';
SET DEFAULT ROLE 'rol_superandino_gerencia' TO 'demo_superandino_gerencia'@'localhost';

CREATE USER 'demo_superandino_caja'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rol_superandino_caja' TO 'demo_superandino_caja'@'localhost';
SET DEFAULT ROLE 'rol_superandino_caja' TO 'demo_superandino_caja'@'localhost';

CREATE USER 'demo_superandino_almacen'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rol_superandino_almacen' TO 'demo_superandino_almacen'@'localhost';
SET DEFAULT ROLE 'rol_superandino_almacen' TO 'demo_superandino_almacen'@'localhost';

CREATE USER 'demo_superandino_compras'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rol_superandino_compras' TO 'demo_superandino_compras'@'localhost';
SET DEFAULT ROLE 'rol_superandino_compras' TO 'demo_superandino_compras'@'localhost';

CREATE USER 'demo_superandino_analista'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rol_superandino_analista' TO 'demo_superandino_analista'@'localhost';
SET DEFAULT ROLE 'rol_superandino_analista' TO 'demo_superandino_analista'@'localhost';
