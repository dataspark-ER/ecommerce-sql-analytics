# E-commerce SQL Analytics Portfolio Project

An end-to-end SQL analytics project built around a large, linked **synthetic** e-commerce dataset. It models customer profiles, products, orders, order line items, payments, and returns, then uses MySQL queries to answer business questions about sales, customers, fulfillment, and product performance.

> **Data note:** All records are generated for this portfolio project. Customer emails use non-deliverable `example.com` addresses; the files contain no real customer dataset.

## Dataset at a glance

| Table | Rows | Example fields |
|---|---:|---|
| `customers` | 25,000 | signup date, location, loyalty tier |
| `products` | 1,500 | category, brand, price, stock |
| `orders` | 120,000 | date, status, shipping, order total |
| `order_items` | 250,820 | product, quantity, discount, line total |
| `payments` | 120,000 | payment method, amount, status |
| `returns` | 9,504 | returned product, reason, resolution |

The six tables are connected by primary and foreign keys. The CSV files are in [`data/`](data/).

## Project workflow

1. Generate the reproducible dataset with `python generate_dataset.py` (Python standard library only).
2. Create and populate the MySQL schema using the instructions below.
3. Run the business analysis queries in [`analysis_queries.sql`](analysis_queries.sql).
4. Review the findings and recommendations in the [final project report](Ecommerce_SQL_Analytics_Project_Report_Final.docx).

## Load into MySQL 8.0

### One-file bulk import (recommended)

1. Enable `LOCAL INFILE` on the MySQL server and for the MySQL Workbench connection.
2. Open [`ecommerce_project_v2_full_import.sql`](ecommerce_project_v2_full_import.sql) in MySQL Workbench.
3. Replace `C:/path/to/ecommerce_sql_project/` in the six `LOAD DATA LOCAL INFILE` statements with your project folder's absolute path.
4. Execute the script once. It creates `ecommerce_project_v2`, creates all six tables, imports the CSV files, and prints row counts.

The import script uses the SQL `NULL` value for blank shipment and delivery dates. The individual schema is also available in [`schema_mysql.sql`](schema_mysql.sql); import parent tables before child tables if using Workbench's CSV import wizard.

## SQL skills demonstrated

- `INNER JOIN` and `LEFT JOIN` across the normalized tables
- Aggregations with `GROUP BY`, `HAVING`, and conditional `CASE` logic
- Common table expressions and subqueries
- Date-based sales and fulfillment analysis
- Window functions and customer ranking
- RFM customer segmentation and lifetime value analysis
- Data quality checks, reconciliation, indexes, and query plan comparisons

See [`analysis_queries.sql`](analysis_queries.sql) for 32 commented analysis queries.

## Repository contents

- `analysis_queries.sql` — MySQL analytics queries
- `schema_mysql.sql` — MySQL schema with key relationships and indexes
- `ecommerce_project_v2_full_import.sql` — one-file database setup and CSV import
- `data/*.csv` — generated project dataset
- `generate_dataset.py` — reproducible dataset generator
- `Ecommerce_SQL_Analytics_Project_Report_Final.docx` — project report and findings
- `Ecommerce_SQL_Analytics_Dashboard.pbix` — Power BI report with revenue, order status, and product category visuals
- `schema.sql` — PostgreSQL schema reference

## Reproduce the dataset

From this directory, run:

```bash
python generate_dataset.py
```

The generator uses a fixed random seed and writes the six CSVs into `data/`.
