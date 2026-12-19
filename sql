-- monthly sales view
CREATE VIEW gold_sales_monthly AS
SELECT year, month, month_name,
       CAST(SUM(total_value) AS DECIMAL(18,2)) AS total_sales,
       SUM(quantity) AS total_quantity
FROM SilverSales
GROUP BY year, month, month_name;

-- top spenders view
CREATE VIEW gold_top_spenders AS
SELECT c.customer_id, c.first_name, c.surname,
       CAST(SUM(s.total_value) AS DECIMAL(18,2)) AS total_spent
FROM SilverSales s
JOIN dim_customer c ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.first_name, c.surname;

-- reconciling the numbers
SELECT
(SELECT COUNT(*) FROM BronzeSales) AS bronze_rows,
(SELECT COUNT(DISTINCT sale_id) FROM BronzeSales) AS bronze_ids,
(SELECT COUNT(*) FROM SilverSales) AS silver_rows,
(SELECT COUNT(*) FROM silver_rejected_rows) AS rejected_rows,
(SELECT CAST(SUM(total_value) AS DECIMAL(18,2)) FROM BronzeSales WHERE total_value > 0) AS bronze_value,
(SELECT CAST(SUM(total_value) AS DECIMAL(18,2)) FROM SilverSales) AS silver_value,
(SELECT SUM(total_sales) FROM gold_sales_monthly) AS gold_monthly_value,
(SELECT SUM(total_spent) FROM gold_top_spenders) AS gold_spender_value;

%%sql
-- load customers csv to delta table
create or replace temporary view customers_temp
using CSV
OPTIONS (
    path 'Files/Raw/Customers/customers.csv',
    header true,
    inferschema true
);
create or replace table dim_customers
using delta
as
select * from customers_temp;


-- remove accidental dupes from bronze, one-off cleanup

CREATE OR REPLACE TEMPORARY VIEW bronze_dedup AS
SELECT DISTINCT * FROM BronzeSales;

INSERT OVERWRITE BronzeSales
SELECT * FROM bronze_dedup;

