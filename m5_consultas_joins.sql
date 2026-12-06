
USE Ventas_Tech_DB;
GO

-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Integra la información de ventas, clientes, productos y categorías para obtener una vista completa de cada operación
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad,
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    (v.cantidad * v.precio_unitario) AS total_venta

FROM ventas v
INNER JOIN clientes c
    ON v.id_cliente = c.id_cliente

INNER JOIN productos p
    ON v.id_producto = p.id_producto

INNER JOIN categorias cat
    ON p.id_categoria = cat.id_categoria

ORDER BY v.fecha_venta;
-- Hallazgo: Se identifican 10 ventas registradas durante marzo,
-- permitiendo analizar la facturación según cliente, producto, categoría y ciudad.


-- Consulta 2 — Clientes sin ventas (LEFT JOIN) 
-- Identifica clientes registrados que todavía no realizaron compras
SELECT
    c.id_cliente,
    c.nombre,
    c.email,
    c.fecha_registro

FROM clientes c
LEFT JOIN ventas v
    ON c.id_cliente = v.id_cliente

WHERE v.id_cliente IS NULL;
-- Hallazgo: No se encontraron clientes sin compras (0 registros)
-- Para CRM, esto indica que todos los clientes registrados realizaron al menos una compra


-- Consulta 3 — Productos sin ventas (LEFT JOIN)
-- Identifica productos del catálogo que no tienen ventas registradas
SELECT
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio

FROM productos p
LEFT JOIN ventas v
    ON p.id_producto = v.id_producto

INNER JOIN categorias cat
    ON p.id_categoria = cat.id_categoria

WHERE v.id_producto IS NULL;
-- Hallazgo: No se encontraron productos sin ventas (0 registros)
-- Para el área de Producto, esto indica que todos los artículos del catálogo registran demanda


-- Consulta 4 — Consolidado por canal (UNION ALL)
-- Separa las ventas en dos períodos, combina los resultados y compara la facturación obtenida en cada uno
SELECT
    canal,
    SUM(total) AS total_canal

FROM (
    -- Primer período
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Primer período' AS canal
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-05' AND '2024-03-10'

    UNION ALL

    -- Segundo período
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Segundo período' AS canal
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-11' AND '2024-03-15'

) AS consolidado

GROUP BY canal;
-- Hallazgo: La facturación del primer período fue superior a la del segundo
