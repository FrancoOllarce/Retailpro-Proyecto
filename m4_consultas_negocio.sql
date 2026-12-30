USE Ventas_Tech_DB;
GO

-- Consulta 1: Resumen ejecutivo mensual

SELECT
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM dbo.ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;
-- Consulta 2: Ranking de los cinco productos con mayor facturación

SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM dbo.ventas
GROUP BY id_producto
ORDER BY total_facturado DESC, id_producto ASC;
-- Consulta 3: Clientes con más de un pedido

SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM dbo.ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC, id_cliente ASC;
-- Consulta 4: Facturación por producto comparada con el promedio

;WITH facturacion_productos AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM dbo.ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (
            SELECT AVG(total_facturado)
            FROM facturacion_productos
        ) THEN 'Por encima'
        WHEN total_facturado < (
            SELECT AVG(total_facturado)
            FROM facturacion_productos
        ) THEN 'Por debajo'
        ELSE 'Igual al promedio'
    END AS comparacion_promedio
FROM facturacion_productos
ORDER BY total_facturado DESC, id_producto ASC;
-- Hallazgos:
-- 1. En marzo de 2024 se facturaron 6444,00 en 10 pedidos,
--    con un ticket promedio de 644,40.
-- 2. El producto 1 lidera la facturación con 3600,00,
--    aproximadamente el 55,87% del total.
-- 3. Los cinco clientes realizaron dos pedidos cada uno.
--    El cliente 1 registró el mayor gasto: 2640,00.