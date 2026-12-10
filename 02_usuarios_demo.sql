CREATE USER 'super_admin'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rk_super_admin' TO 'super_admin'@'localhost';
SET DEFAULT ROLE 'rk_super_admin' TO 'super_admin'@'localhost';

CREATE USER 'super_gerencia'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rk_super_gerencia' TO 'super_gerencia'@'localhost';
SET DEFAULT ROLE 'rk_super_gerencia' TO 'super_gerencia'@'localhost';

CREATE USER 'super_caja'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rk_super_caja' TO 'super_caja'@'localhost';
SET DEFAULT ROLE 'rk_super_caja' TO 'super_caja'@'localhost';

CREATE USER 'super_almacen'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rk_super_almacen' TO 'super_almacen'@'localhost';
SET DEFAULT ROLE 'rk_super_almacen' TO 'super_almacen'@'localhost';

CREATE USER 'super_compras'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rk_super_compras' TO 'super_compras'@'localhost';
SET DEFAULT ROLE 'rk_super_compras' TO 'super_compras'@'localhost';

CREATE USER 'super_analista'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'rk_super_analista' TO 'super_analista'@'localhost';
SET DEFAULT ROLE 'rk_super_analista' TO 'super_analista'@'localhost';
