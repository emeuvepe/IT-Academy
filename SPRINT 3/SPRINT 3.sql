-- NIVEL 1
-- EJERCICIO 1

CREATE SCHEMA if not exists `sprint3-analytics-mvaliente.sprint3_silver`
OPTIONS(location='europe-southwest1')



-- EJERCICIO 2

CREATE EXTERNAL TABLE `sprint3_bronze.transactions_raw`
OPTIONS (
  format = 'CSV',
  uris = ['gs://bootcamp-data-analytics-public/ERP/transactions.csv'],
  field_delimiter = ';'
)

CREATE EXTERNAL TABLE `sprint3_bronze.companies_raw` (
company_id STRING,
company_name STRING,
phone STRING,
email STRING,
country STRING,
website STRING
)
OPTIONS (
  format = 'CSV',
  uris = ['gs://bootcamp-data-analytics-public/ERP/companies.csv'],
  skip_leading_rows = 1
);

CREATE EXTERNAL TABLE `sprint3_bronze.american_users_raw`
OPTIONS (
  format = 'CSV',
  uris = ['gs://bootcamp-data-analytics-public/CRM/american_users.csv']
);


CREATE EXTERNAL TABLE `sprint3_bronze.european_users_raw`
OPTIONS (
  format = 'CSV',
  uris = ['gs://bootcamp-data-analytics-public/CRM/european_users.csv']
);

CREATE EXTERNAL TABLE `sprint3_bronze.credit_cards_raw`
OPTIONS (
  format = 'CSV',
  uris = ['gs://bootcamp-data-analytics-public/CRM/credit_cards.csv']
);


-- EJERCICIO 4

CREATE OR REPLACE TABLE `sprint3-analytics-mvaliente.sprint3_bronze.transactions_raw_native` AS
SELECT
  *
FROM
  `sprint3-analytics-mvaliente.sprint3_bronze.transactions_raw`;

SELECT id
FROM `sprint3_bronze.transactions_raw`

SELECT id
FROM `sprint3_bronze.transactions_raw_native`

SELECT * FROM `sprint3_bronze.transactions_raw_native`

SELECT * FROM `sprint3_bronze.transactions_raw_native` LIMIT 10

SELECT id
FROM `sprint3_bronze.transactions_raw_native`



-- EJERCICIO 5

SELECT DATE(timestamp) as dia, ROUND(SUM(amount),2) as total_ingresos
FROM sprint3_bronze.transactions_raw_native
WHERE EXTRACT(YEAR FROM timestamp) = 2021
GROUP BY dia
ORDER BY total_ingresos DESC
LIMIT 5



-- EJERCICIO 6

SELECT c.company_name, c.country, DATE(t.timestamp) as fecha_transacciones
FROM sprint3_bronze.companies_raw c
INNER JOIN sprint3_bronze.transactions_raw t
ON c.company_id = t.business_id
WHERE t.amount BETWEEN 100 AND 200
AND DATE(t.timestamp) IN ('2015-04-29', '2018-07-20', '2024-03-13')







-- NIVEL 2
-- EJERCICIO 1

CREATE OR REPLACE TABLE `sprint3-analytics-mvaliente.sprint3_silver.products_clean` AS
SELECT 
id AS product_id,
product_name AS name,
CAST(price AS FLOAT64) AS price,
colour,
weight,
CAST(REGEXP_REPLACE(TRIM(warehouse_id), r'^WH-', '') AS INT64) AS warehouse_id,
category,
brand,
cost,
launch_date
FROM `sprint3-analytics-mvaliente.sprint3_bronze.products_raw`



-- EJERCICIO 2

CREATE OR REPLACE TABLE `sprint3-analytics-mvaliente.sprint3_silver.transactions_clean` AS
SELECT 
id AS transaction_id,
card_id,
business_id,
SAFE_CAST(timestamp AS TIMESTAMP) AS timestamp,
IFNULL(SAFE_CAST(amount AS FLOAT64),0) AS amount,
declined,
ARRAY (
  SELECT SAFE_CAST(TRIM(item) AS INT64)
  FROM UNNEST(SPLIT(product_ids, ',')) AS item
  WHERE TRIM(item) != ''
) AS product_ids,
user_id,
SAFE_CAST(lat AS FLOAT64) AS lat,
SAFE_CAST(longitude AS FLOAT64) AS longitude
FROM `sprint3-analytics-mvaliente.sprint3_bronze.transactions_raw`

SELECT
  transaction_id,
  product_ids,
  ARRAY_LENGTH(product_ids) AS num_elementos
FROM `sprint3-analytics-mvaliente.sprint3_silver.transactions_clean`
LIMIT 5;


-- EJERCICIO 3

CREATE OR REPLACE TABLE `sprint3-analytics-mvaliente.sprint3_silver.users_combined` AS 
  SELECT 
  id AS user_id,
  * EXCEPT(id),
  'America' AS origin
  FROM `sprint3-analytics-mvaliente.sprint3_bronze.american_users_raw`
  UNION ALL
   SELECT 
     id AS user_id,
  * EXCEPT(id),
  'Europa' AS origin,
  FROM `sprint3-analytics-mvaliente.sprint3_bronze.european_users_raw`



-- EJERCICIO 4

CREATE OR REPLACE TABLE `sprint3-analytics-mvaliente.sprint3_silver.companies_clean` AS
SELECT * FROM `sprint3-analytics-mvaliente.sprint3_bronze.companies_raw`

CREATE OR REPLACE TABLE `sprint3-analytics-mvaliente.sprint3_silver.credit_cards_clean` AS
SELECT 
id AS card_id,
* EXCEPT(id)
 FROM `sprint3-analytics-mvaliente.sprint3_bronze.credit_cards_raw`


SELECT
  table_name,
  table_type
FROM
 `sprint3-analytics-mvaliente.sprint3_silver.INFORMATION_SCHEMA.TABLES`
WHERE
  table_name IN ('companies_clean', 'credit_cards_clean')


-- NIVEL 3
--EJERCICIO 1

 CREATE OR REPLACE VIEW `sprint3-analytics-mvaliente.sprint3_gold.v_marketing_kpis` AS
 SELECT c.company_name,
  c.phone,
  c.country, 
 (
  SELECT AVG(t.amount) AS media
 FROM `sprint3-analytics-mvaliente.sprint3_silver.transactions_clean` t
 WHERE c.company_id = t.business_id
 ) AS media_compras,
 CASE 
    WHEN (
      SELECT AVG(t.amount) AS media
      FROM `sprint3-analytics-mvaliente.sprint3_silver.transactions_clean` t
      WHERE c.company_id = t.business_id
      ) >260 
      THEN 'Premium'
      ELSE 'Standard'
      END AS client_tier
 FROM `sprint3-analytics-mvaliente.sprint3_silver.companies_clean` c
 WHERE EXISTS(
  SELECT 1
  FROM `sprint3-analytics-mvaliente.sprint3_silver.transactions_clean` t
  WHERE t.business_id = c.company_id
 )


SELECT *
FROM `sprint3-analytics-mvaliente.sprint3_gold.v_marketing_kpis`
ORDER BY
  client_tier ASC,
  media_compras DESC



-- EJERCICIO 2

CREATE OR REPLACE TABLE `sprint3-analytics-mvaliente.sprint3_gold.product_sales_ranking` AS
WITH t AS (
  SELECT tc.transaction_id, pid
  FROM `sprint3-analytics-mvaliente.sprint3_silver.transactions_clean` AS tc,
  UNNEST(product_ids) AS pid
)
SELECT p.product_id, p.name, p.price, p.colour, COUNT (t.pid) AS total_sold
FROM `sprint3-analytics-mvaliente.sprint3_silver.products_clean` p
LEFT JOIN t ON p.product_id = t.pid
GROUP BY p.product_id, p.name, p.price, p.colour
ORDER BY total_sold DESC