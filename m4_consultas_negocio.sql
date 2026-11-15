---  Extrayendo métricas clave con SQL

USE Ventas_Tech_DB;
GO

---Consulta 1 — Resumen ejecutivo mensual
SELECT
MONTH(fecha_venta) AS mes,
SUM(cantidad * precio_unitario) AS total_facturado,
COUNT(id_venta) AS cantidad_pedidos,
AVG(cantidad * precio_unitario) AS ticket_promedio 
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;

----Consulta 2 — Ranking de productos
SELECT TOP 5
id_producto,
SUM(cantidad) AS unidades_vendidas,
SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;

--Consulta 3 — Clientes recurrentes
SELECT 
id_cliente,
COUNT(*) AS cantidad_pedidos,
SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY cantidad_pedidos DESC;

---Consulta 4 — Productos por encima/por debajo del promedio
WITH facturacion_por_producto AS(
SELECT
id_producto,
SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
)
SELECT
id_producto,
total_facturado,
CASE
WHEN total_facturado > (
SELECT AVG(total_facturado)
FROM facturacion_por_producto
)
THEN 'Por encima'
ELSE 'Por debajo'
END AS comparacion_promedio
FROM facturacion_por_producto
ORDER BY total_facturado DESC;

--Mencionar 3 hallazgos:
---1---El ticket promedio por pedido alcanza los $644,40, en todo el periodo analizado
---2---Hay 5 clientes que registraron compras recurrentes, con 2 pedidos cada uno durante el período analizado.
---3---Solo 2 de los 6 productos superan la facturación promedio por producto, concentrando entre ambos aproximadamente el 76,8% de los ingresos.
