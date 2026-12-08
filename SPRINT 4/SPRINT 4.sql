
-- NIVEL 1
-- EJERCICIO 1

SELECT
  *
FROM
  `sprint3-analytics-mvaliente.sprint3_silver.transactions_clean` t
INNER JOIN
 `sprint3-analytics-mvaliente.sprint3_silver.companies_clean` c
ON
  t.business_id = c.company_id
WHERE
  c.country = 'Germany'
  AND DATE(t.timestamp) = '2022-03-12'
  AND t.declined = 0
;


-- EJERCICIO 2

CREATE OR REPLACE TABLE `sprint3-analytics-mvaliente.sprint3_silver.transactions_recent` AS
SELECT
  * EXCEPT(timestamp),
  TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL CAST(RAND() * 50 AS INT64) DAY) AS timestamp
FROM
 `sprint3-analytics-mvaliente.sprint3_silver.transactions_clean`;



CREATE OR REPLACE TABLE
  `sprint3-analytics-mvaliente.sprint3_gold.fact_transactions_optimized`
PARTITION BY
  DATE(timestamp)
CLUSTER BY
  business_id
AS (
  SELECT
    *
  FROM
    `sprint3-analytics-mvaliente.sprint3_silver.transactions_recent`
);

-- EJERCICIO 3

SELECT
  *
FROM
  `sprint3-analytics-mvaliente.sprint3_silver.transactions_recent`
WHERE
  timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 30 DAY);




SELECT
  *
FROM
  `sprint3-analytics-mvaliente.sprint3_gold.fact_transactions_optimized`
WHERE
  timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 30 DAY)
;

-- EJERCICIO 4

CREATE OR REPLACE MATERIALIZED VIEW `sprint3-analytics-mvaliente.sprint3_gold.mv_daily_sales` AS (
SELECT
  DATE(timestamp) AS dia,
  SUM(amount) AS total_ventas
FROM
 `sprint3-analytics-mvaliente.sprint3_gold.fact_transactions_optimized`
WHERE
  declined = 0
GROUP BY
  dia
);



-- NIVEL 2
-- EJERCICIO 1

WITH VIP_Stats AS(
  SELECT
    t.user_id,
    ROUND(SUM(t.amount),2) AS total_gastado,
    COUNT(t.transaction_id) AS num_compras,
    ROUND(AVG(t.amount),2) AS tiquet_medio,
    MAX(t.amount) AS max_compra
  FROM
    `sprint3-analytics-mvaliente.sprint3_gold.fact_transactions_optimized` t
  WHERE
   t.declined = 0
  GROUP BY 
    t.user_id
  HAVING 
    total_gastado > 500
 )
SELECT
  u.user_id,
  CONCAT(u.name,' ',u.surname) AS nombre_completo,
  u.email,
  v.num_compras,
  v.tiquet_medio,
  v.max_compra,
  v.total_gastado
FROM
  `sprint3-analytics-mvaliente.sprint3_silver.users_combined` u
  JOIN VIP_Stats v ON
    u.user_id = v.user_id
ORDER BY
      total_gastado DESC
;

-- EJERCICIO 2

SELECT
  dia AS Fecha,
  ROUND(total_ventas,2) AS Ventas_Hoy,
  ROUND(LAG(total_ventas)OVER(ORDER BY dia),2) AS Ventas_Ayer,
  ROUND(
    ((total_ventas - LAG(total_ventas) OVER (ORDER BY dia))
      / NULLIF(LAG(total_ventas) OVER (ORDER BY dia), 0)) * 100,
    2
  ) AS Diff_Porcentual
FROM
  `sprint3-analytics-mvaliente.sprint3_gold.mv_daily_sales`
ORDER BY
  dia DESC
;

-- EJERCICIO 3

SELECT
  dia AS Fecha,
  ROUND(total_ventas,2) AS Ventas_Hoy,
  ROUND(SUM(total_ventas) OVER (PARTITION BY EXTRACT(YEAR FROM dia) ORDER BY dia ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),2) AS Ventas_Acumuladas_YTD
FROM
  `sprint3-analytics-mvaliente.sprint3_gold.mv_daily_sales`
ORDER BY
  dia DESC;


-- EJERCICIO 4

WITH compras AS(
  SELECT
    t.user_id,
    DATE(t.timestamp) AS fecha_3a_compra,
    t.amount AS importe_3a_compra,
    ROW_NUMBER() OVER (PARTITION BY t.user_id ORDER BY t.timestamp ASC) AS n_compra,
    AVG(t.amount) OVER (PARTITION BY t.user_id ORDER BY t.timestamp ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS media_3_compras
  FROM
    `sprint3-analytics-mvaliente.sprint3_gold.fact_transactions_optimized` t
  WHERE
    t.declined = 0
  QUALIFY
    n_compra = 3
 )
SELECT
  u.user_id,
  CONCAT(u.name,' ',u.surname) AS nombre_completo,
  u.email,
  c.fecha_3a_compra,
  c.importe_3a_compra,
  ROUND(c.media_3_compras,2) AS media_3_compras
FROM
  `sprint3-analytics-mvaliente.sprint3_silver.users_combined` u
  JOIN compras c ON
    u.user_id = c.user_id
ORDER BY
  c.media_3_compras DESC;



-- NIVEL 3
-- EJERCICIO 1

CREATE OR REPLACE TABLE `sprint3-analytics-mvaliente.sprint3_gold.dim_transactions_flat` AS 
SELECT
 t.transaction_id,
 t.timestamp,
 t.amount AS tiquet_total,
 product_sku,
 p.name AS nombre_producto,
 p.price AS precio_producto
FROM
  `sprint3-analytics-mvaliente.sprint3_gold.fact_transactions_optimized` t
  CROSS JOIN UNNEST(t.product_ids) AS product_sku
  INNER JOIN `sprint3-analytics-mvaliente.sprint3_silver.products_clean` p
ON
  product_sku = p.product_id
WHERE
  t.declined = 0
;



-- EJERCICIO 2

WITH prod_rankeados AS(
SELECT
 nombre_producto,
 COUNT(*) AS num_ventas,
 RANK() OVER(ORDER BY COUNT(*) DESC) AS ranking
FROM
  `sprint3-analytics-mvaliente.sprint3_gold.dim_transactions_flat`
GROUP BY
  nombre_producto)
SELECT
  nombre_producto,
  num_ventas,
  ranking
FROM
  prod_rankeados
WHERE
  ranking <=5
ORDER BY
  ranking,
  nombre_producto
;


-- EJERCICIO 3

CREATE OR REPLACE FUNCTION `sprint3-analytics-mvaliente.sprint3_gold.calculate_tax`(amount FLOAT64, tax FLOAT64) 
RETURNS FLOAT64 AS (
  amount * (1 + tax)
);



CREATE OR REPLACE TABLE `sprint3-analytics-mvaliente.sprint3_gold.dim_transactions_flat` AS 
SELECT
 t.transaction_id,
 t.timestamp,
 t.amount AS tiquet_total,
 product_sku,
 p.name AS nombre_producto,
 p.price AS precio_producto,
 `sprint3-analytics-mvaliente.sprint3_gold.calculate_tax`(p.price, 0.21) AS producto_precio_tasa_inc
FROM
  `sprint3-analytics-mvaliente.sprint3_gold.fact_transactions_optimized` t
  CROSS JOIN UNNEST(t.product_ids) AS product_sku
  INNER JOIN `sprint3-analytics-mvaliente.sprint3_silver.products_clean` p
ON
  product_sku= p.product_id
WHERE
 t.declined = 0
;




