# Fabric_Sales_Pipeline_v2
## Fabric medallion pipeline for sales data: parameterised ingestion, Dataflow Gen2 cleaning and SQL gold views. Rebuild of an earlier version, now with a customer dimension.

A Microsoft Fabric pipeline that takes sales CSV files, loads them through a medallion architecture, quarantines bad rows, and feeds two aggregated SQL views for monthly sales and top-spending customers. Sales are linked to a customer dim table by ID. All data is synthetic.

Many businesses still run sales reporting out of Excel. That's fine at first, but a few problems tend to show up as it grows:

- Files spread everywhere, and version control. Monthly files get copied, renamed and edited by hand, and nobody is sure which one is right. Here the same pipeline loads any file just by changing a parameter, and the raw data is kept as it arrived.

- Bad rows can run through the pipeline with no problems, but put out wrong numbers or break tasks downstream. A zero or negative value in a spreadsheet is easy to miss and can end up in a report. 

- Everyone should be using the same numbers. The reporting logic lives in two SQL views, so a monthly total means the same thing to everyone who queries it.

None of this needs people to move off the way they already produce their files.

![Architecture: CSV files to Bronze, Silver, Gold](https://raw.githubusercontent.com/t-enneverESP/Fabric_Sales_Pipeline_v2/main/1-animated_architecture_pipeline.gif)

What I built: 
- Parameterised pipeline (ingest_sales_pipeline). A Copy activity reads Raw/Sales_2026/@{pipeline().parameters.file_name} and appends it to BronzeSales, then a Dataflow refresh runs. The same pipeline handles the .csv files, you just pass the file name and the pipeline does the rest.

![Pipeline Setup](https://raw.githubusercontent.com/t-enneverESP/Fabric_Sales_Pipeline_v2/main/2-pipeline.png)

- Silver dataflow (cleanflow, Dataflow Gen2). Sets data types, converts the date column to a date data type with UK locale, adds year, month and month_name, and removes duplicate sale_ids. It then splits the result into valid rows (silverSales) and rows with a total_value of 0 or less (silver_rejected_rows).

![Dataflow Diagram](https://raw.githubusercontent.com/t-enneverESP/Fabric_Sales_Pipeline_v2/main/3-dataflow.png)

- Customer dimension (dim_customer). One row per customer with customer_id, name, email, city, country, gender and birth date. I used Spark SQL in a notebook to load the customers file to a Delta table.

- Gold views. gold_sales_monthly (sales and quantity per month) and gold_top_spenders (total spend per customer, joined to dim_customer).

![Gold Monthly Sales](https://raw.githubusercontent.com/t-enneverESP/Fabric_Sales_Pipeline_v2/main/5-gold-sales-monthly.png)

![Gold Top_Spenders](https://raw.githubusercontent.com/t-enneverESP/Fabric_Sales_Pipeline_v2/main/6-gold-top-spenders.png)

- Git integration. The workspace is synced to this repo, so the pipeline, dataflow and notebook are version-controlled under fabric/.


Design decisions:

- Sales reference a customer_id, and the customer table holds the details once. Names aren't unique, so grouping by name would merge different people. For this synthetic data I generated one ID for each distinct name.

- Bronze keeps the raw rows, Silver is rebuilt each time. Bronze appends every file as loaded. The Silver dataflow reads all of Bronze, removes duplicate sale_ids, and replaces its tables, so Silver is always a clean rebuild. A file loaded twice by mistake leaves duplicates in Bronze, but not in Silver or Gold.

- One shared cleaning step, two outputs. The valid and rejected tables both read from the same silver_clean query, so the cleaning logic exists once and the two outputs can't drift apart.

- Fixed schema on the destinations. If a column changes, the dataflow fails instead of quietly changing the table the Gold views depend on.

- Gold as SQL views and not tables. Views always reflect the current Silver data and need no refresh. I also ensured that the Gold layer left out personal information like email and DOB: reporting shouldn't expose personal fields it doesn't need.

After each load I run one query that compares every layer. At the end of the full load I had these results:

![Verifying the Numbers ](https://raw.githubusercontent.com/t-enneverESP/Fabric_Sales_Pipeline_v2/main/4-verify-numbers.png)

Everything is synthetic: 3,847 sales dated across 2026 and 844 customers, with made-up names, @example.com emails and random UK cities. There are monthly files, plus Q1, Q2, Q3 and Q4 files. I split it that way to test the same pipeline with different batch sizes, from a couple of rows up to about 1,000. The CSVs are in data/, and the Gold view SQL is in sql/.

One zero-value sale (S3334) is left in silver_rejected_rows on purpose, to show the quarantine working. Two test customers exist in dim_customer for the same reason. 

The pipeline has some limitations: 

- It's a demo, built at a few thousand rows. Fabric is designed for far larger volumes, but I haven't tested that here.
- Loads are run by hand by passing a file name. There is no schedule or file-arrival trigger.
- Bronze can hold duplicates if a file is reloaded. Silver removes them, but Bronze isn't protected.

Possible next steps involve adding a Power BI report over the gold layer, and adding a ForEach activity to the pipeline so that multiple files could be ingested at once in the future, rather than one at a time.
