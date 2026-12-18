-- Fabric notebook source

-- METADATA ********************

-- META {
-- META   "kernel_info": {
-- META     "name": "synapse_pyspark"
-- META   },
-- META   "dependencies": {
-- META     "lakehouse": {
-- META       "default_lakehouse": "74807cb7-3fdd-4907-b368-f94d02f5ba4d",
-- META       "default_lakehouse_name": "travs_LH",
-- META       "default_lakehouse_workspace_id": "b09dc824-3c64-4eb0-bd48-86fcba9ccc88",
-- META       "known_lakehouses": [
-- META         {
-- META           "id": "74807cb7-3fdd-4907-b368-f94d02f5ba4d"
-- META         }
-- META       ]
-- META     }
-- META   }
-- META }

-- CELL ********************

-- MAGIC %%sql
-- MAGIC create or replace temporary view customers_temp
-- MAGIC using CSV
-- MAGIC OPTIONS (
-- MAGIC     path 'Files/Raw/Customers/customers.csv',
-- MAGIC     header true,
-- MAGIC     inferschema true
-- MAGIC );
-- MAGIC create or replace table dim_customers
-- MAGIC using delta
-- MAGIC as
-- MAGIC select * from customers_temp;

-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- bronze table is a string, must be a number
%%pyspark
from pyspark.sql.functions import col

df = spark.table("BronzeSales").withColumn("total_value", col("total_value").cast("decimal(38,18)"))
df.write.format("delta").mode("overwrite").option("overwriteSchema", "true").saveAsTable("BronzeSales")

-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC # quantity must also be a number
-- MAGIC from pyspark.sql.functions import col
-- MAGIC 
-- MAGIC df = spark.table("BronzeSales").withColumn("quantity", col("quantity").cast("int"))
-- MAGIC df.write.format("delta").mode("overwrite").option("overwriteSchema", "true").saveAsTable("BronzeSales")

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC describe BronzeSales
-- MAGIC # bronze columns fixed

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- remove accidental dupes from bronze

CREATE OR REPLACE TEMPORARY VIEW bronze_dedup AS
SELECT DISTINCT * FROM BronzeSales;

INSERT OVERWRITE BronzeSales
SELECT * FROM bronze_dedup;

-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }
