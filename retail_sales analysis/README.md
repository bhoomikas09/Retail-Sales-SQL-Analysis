# Retail Sales Analysis — SQL Project

A SQL-based exploratory and business analysis of a retail sales dataset, covering data cleaning, exploration, and 18 business-question-driven queries. Built and tested in **MySQL Workbench**.

## 📌 Overview

This project analyzes 2,000 retail transactions across three product categories — **Clothing, Beauty, and Electronics** — spanning **January 2022 to December 2023**. The goal is to demonstrate an end-to-end SQL analysis workflow: setting up a database, exploring and cleaning raw data, then answering real business questions with queries.

## 🗂️ Project Structure

```
retail-sales-sql-analysis/
├── README.md
├── retail_sales_analysis.sql
└── data/
    └── SQL_-_Retail_Sales_Analysis_utf_.csv
```

## 🛠️ Tools Used

- **MySQL Workbench** for writing and running queries
- **SQL** (joins, aggregates, window functions, CASE statements, subqueries)

## 📊 Dataset

| Column | Description |
|---|---|
| transactions_id | Unique transaction ID |
| sale_date | Date of sale |
| sale_time | Time of sale |
| customer_id | Unique customer ID |
| gender | Customer gender |
| age | Customer age |
| category | Product category (Clothing / Beauty / Electronics) |
| quantiy | Units purchased *(typo preserved from the original source file)* |
| price_per_unit | Price per unit |
| cogs | Cost of goods sold |
| total_sale | Total transaction value |

## 🧹 Data Cleaning

- Checked for duplicate `transactions_id` values — none found.
- Checked for invalid values (negative/zero price, quantity, age) — none found.
- Found and removed rows with missing values: 10 missing `age`, and 3 missing `quantiy` / `price_per_unit` / `cogs` / `total_sale`.

## 🔍 Data Exploration & Cleaning Queries

```sql
-- Preview the data
SELECT * FROM retail_sales LIMIT 10;

-- Total records, unique customers, and categories
SELECT COUNT(*) AS total_records FROM retail_sales;
SELECT COUNT(DISTINCT customer_id) AS total_customers FROM retail_sales;
SELECT DISTINCT category FROM retail_sales;

-- Check for duplicate transaction IDs
SELECT transactions_id, COUNT(*)
FROM retail_sales
GROUP BY transactions_id
HAVING COUNT(*) > 1;

-- Identify and remove NULL values
SELECT * FROM retail_sales
WHERE age IS NULL OR quantiy IS NULL OR price_per_unit IS NULL
   OR cogs IS NULL OR total_sale IS NULL;

DELETE FROM retail_sales
WHERE age IS NULL OR quantiy IS NULL OR price_per_unit IS NULL
   OR cogs IS NULL OR total_sale IS NULL;
```

*(Full exploration and cleaning queries are in [`retail_sales_analysis.sql`](./retail_sales_analysis.sql).)*

## 📈 Business Questions Answered

The full SQL file answers 18 questions, including:

1. Total sales and order count per category
2. Average age of customers buying Beauty products
3. High-value transactions (total_sale > ₹1,000)
4. Transactions split by gender within each category
5. Best-selling month of each year (by average sale)
6. Top 5 customers by total spend
7. Unique customers per category
8. Order distribution by shift (Morning / Afternoon / Evening)
9. Average order value (AOV) per category
10. Year-over-year revenue comparison
11. Repeat customers (more than 1 order)
12. Age-group wise sales distribution
13. Most popular category by gender
14. Cumulative monthly revenue (running total)

Example query — best-selling month per year:

```sql
SELECT year, month, avg_sale
FROM (
    SELECT
        YEAR(sale_date) AS year,
        MONTH(sale_date) AS month,
        AVG(total_sale) AS avg_sale,
        RANK() OVER (PARTITION BY YEAR(sale_date) ORDER BY AVG(total_sale) DESC) AS rnk
    FROM retail_sales
    GROUP BY YEAR(sale_date), MONTH(sale_date)
) AS monthly_sales
WHERE rnk = 1;
```

*(See [`retail_sales_analysis.sql`](./retail_sales_analysis.sql) for all 18 queries with comments.)*

## 💡 Key Findings

1. Total revenue across the dataset is **₹9,11,720** from 2,000 transactions and 155 unique customers.
2. **Electronics** narrowly leads in revenue (₹3,13,810) over Clothing (₹3,11,070) and Beauty (₹2,86,840), despite Clothing having the most orders (702) — Electronics carries a higher revenue-per-order.
3. **Beauty** has the highest average order value (₹468.7), followed by Electronics (₹458.8) and Clothing (₹443.8).
4. **Evening is by far the busiest shift**, accounting for 1,275 of 2,000 orders (~64%), vs. 561 in the morning and 164 in the afternoon.
5. This evening-heavy pattern holds across every category — it's a store-wide behavior, not category-specific.
6. **306 transactions (~15%)** are high-value orders over ₹1,000 — a clear premium-purchase segment.
7. Spending is concentrated at the top: the top 5 customers (IDs 3, 1, 5, 2, 4) each spent between ₹23,580 and ₹38,440.
8. Revenue is almost flat year-over-year — ₹4,52,825 in 2022 vs. ₹4,58,895 in 2023.
9. The average customer is 41 years old (range 18–64); Beauty buyers specifically average 40.4.
10. Clothing sells the most units (1,785) but isn't the top revenue earner — it likely skews toward lower-priced items, while Electronics moves fewer units (1,698) at a higher value per unit.

## ✅ Conclusion

This project demonstrates a complete SQL workflow — from database setup and data cleaning to business-driven analysis — and surfaces actionable insights such as peak shopping hours, top-spending customers, and category-level revenue drivers that a retail business could use to guide staffing, promotions, and inventory decisions.

## 👤 Author

**Bhumika** — BSc Computer Science (Honours), University of Delhi
*Aspiring Data Analyst | SQL · Python · Excel · Tableau*

📫 Connect with me on [LinkedIn](#)
