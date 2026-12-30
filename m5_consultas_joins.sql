USE Ventas_Tech_DB;
GO

-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: reunir los datos de las ventas para analizarlos en Power BI.

SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad AS ciudad_cliente,
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM dbo.ventas AS v
INNER JOIN dbo.clientes AS c
    ON v.id_cliente = c.id_cliente
INNER JOIN dbo.productos AS p
    ON v.id_producto = p.id_producto
INNER JOIN dbo.categorias AS cat
    ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: las 10 ventas de marzo de 2024 suman 6444,00.
-- Se identifican el cliente, su ciudad y la categoría de cada producto.

-- Datos de ejemplo: clientes registrados sin compras.
-- Se verifica el ID para no duplicarlos al ejecutar nuevamente.

IF NOT EXISTS (
    SELECT 1 FROM dbo.clientes WHERE id_cliente = 6
)
BEGIN
    INSERT INTO dbo.clientes
        (id_cliente, nombre, email, ciudad, fecha_registro)
    VALUES
        (6, 'Julián Ortiz', 'julian@mail.com', 'Salta', '20240320');
END;

IF NOT EXISTS (
    SELECT 1 FROM dbo.clientes WHERE id_cliente = 7
)
BEGIN
    INSERT INTO dbo.clientes
        (id_cliente, nombre, email, ciudad, fecha_registro)
    VALUES
        (7, 'Sofía Paz', 'sofia@mail.com', 'Neuquén', '20240322');
END;
-- Dato de ejemplo: producto del catálogo sin ventas.

IF NOT EXISTS (
    SELECT 1 FROM dbo.productos WHERE id_producto = 7
)
BEGIN
    INSERT INTO dbo.productos
        (id_producto, nombre_producto, id_categoria, precio, stock, activo)
    VALUES
        (7, 'Webcam HD', 2, 65.00, 25, 1);
END;

-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: identificar clientes sin compras para que CRM los contacte.

SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM dbo.clientes AS c
LEFT JOIN dbo.ventas AS v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.id_cliente;
-- Hallazgo: 2 de los 7 clientes registrados no tienen compras.
-- CRM puede contactarlos para promover su primera compra.

-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: detectar artículos sin movimiento para que producto revise su oferta.

SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM dbo.productos AS p
LEFT JOIN dbo.ventas AS v
    ON p.id_producto = v.id_producto
LEFT JOIN dbo.categorias AS cat
    ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL
ORDER BY p.id_producto;
-- Hallazgo: 1 de los 7 productos, Webcam HD de Accesorios, no registra ventas.
-- El área de producto puede revisar su promoción y la demanda antes de reponerlo.

-- Consulta 4: Consolidado por períodos (UNION ALL)
-- Propósito: comparar la facturación de dos períodos de marzo.
-- La columna canal identifica períodos; no representa canales comerciales reales.

SELECT
    canal,
    SUM(total) AS total_canal
FROM (
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        '01 al 10 de marzo' AS canal
    FROM dbo.ventas
    WHERE fecha_venta >= '20240301'
      AND fecha_venta < '20240311'

    UNION ALL

    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        '11 al 31 de marzo' AS canal
    FROM dbo.ventas
    WHERE fecha_venta >= '20240311'
      AND fecha_venta < '20240401'
) AS consolidado
GROUP BY canal
ORDER BY canal;
-- Hallazgo: del 1 al 10 de marzo se facturaron 3620,00 y del 11 al 31, 2824,00.
-- Ambos períodos suman 6444,00; son grupos de fechas, no canales comerciales reales.