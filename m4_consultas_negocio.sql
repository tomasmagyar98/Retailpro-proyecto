-- Motor utilizado: SQL Server
-- Proyecto RetailPro - Pre-entrega 4: Consultas SQL de negocio

USE Ventas_Tech_DB;
GO

-- === CONSULTA 1: Resumen ejecutivo mensual ===
SELECT
    MONTH(fecha_venta)                  AS mes,
    SUM(cantidad * precio_unitario)     AS total_facturado,
    COUNT(*)                            AS cantidad_pedidos,
    CAST(AVG(cantidad * precio_unitario) AS DECIMAL(10,2)) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;

-- === CONSULTA 2: Top 5 de productos por facturación ===
SELECT TOP 5
    id_producto,
    SUM(cantidad)                       AS unidades_vendidas,
    SUM(cantidad * precio_unitario)     AS total_generado
FROM ventas
GROUP BY id_producto
ORDER BY total_generado DESC;

-- === CONSULTA 3: Clientes recurrentes ===
SELECT
    id_cliente,
    COUNT(*)                            AS cantidad_pedidos,
    SUM(cantidad * precio_unitario)     AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;

-- === CONSULTA 4: Productos por encima o por debajo del promedio ===
WITH totales_producto AS (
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
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM totales_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM totales_producto
ORDER BY total_facturado DESC;

-- === HALLAZGOS ===
-- 1. El producto 1 concentra el 55,9% de la facturación de marzo de 2024 (3600 de 6444).
-- 2. Solo los productos 1 y 3 superan el promedio por producto (1074); juntos suman el 76,8% del total.
-- 3. Los 5 clientes hicieron 2 pedidos cada uno, pero los clientes 1 y 5 concentran el 73,6% del gasto.
