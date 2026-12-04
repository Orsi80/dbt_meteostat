# Northwind Sales Insights with dbt

## What business problem does the dbt model solve?
Northwind's raw data was messy: column names were inconsistent (e.g. `orderid`, `unitprice`), and prices, discounts and dates were stored as text. Every analyst wrote their own long joins and calculated revenue differently.
This dbt project cleans the data once and defines **one shared rule for revenue**, so everyone works with the same clean, business-ready tables.

## Which models did I build, and what does each do?
All models are in `models/northwind/` and materialized as tables.

| Layer | Model | What it does |
|---|---|---|
| Staging | `staging_orders` | renames columns to snake_case, casts order / required / shipped dates to DATE |
| Staging | `staging_order_details` | casts unit price and discount from text to numbers |
| Staging | `staging_products` | renames columns, keeps product, supplier, category and price |
| Staging | `staging_categories` | keeps category id, name and description |
| Prep | `prep_sales` | joins orders, order details, products and categories; adds `revenue = unit_price * quantity * (1 - discount)`, `order_year`, `order_month` |
| Mart | `mart_sales_performance` | aggregates by year, month and category: total revenue, number of orders, average revenue per order |

Tests (`schema.yml`): `not_null` on `order_year`, `order_month`, `category_name` and `total_revenue` in the mart.

## What insights can the mart provide to Northwind?
- Which product categories bring the most revenue, and how this changes month by month
- How many orders each category gets and how big an average order is
- Seasonal peaks, e.g. **Beverages in November 1996** with about 17,162 in revenue, roughly twice the other months, and about 1,430 per order
- A ready-made source for a BI dashboard, without anyone writing joins again

## What was my biggest learning moment?
Seeing how much the raw data has to be checked first: the column names and data types had to be looked up in the database before writing any SQL, and values like prices and dates were stored as text and needed casting.
I also learnt why the number of orders needs `COUNT(DISTINCT order_id)`: `prep_sales` has one row per product in an order, so a normal count would count one order several times.
