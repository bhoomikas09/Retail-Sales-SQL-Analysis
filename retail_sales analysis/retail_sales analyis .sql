-- creating database 
create database sql_p1;
-- using database 
USE sql_p1;
-- creating table retail_sales 
create table retail_sales (
transactions_id	INT, 
sale_date DATE,	
sale_time TIME ,
customer_id	INT,
gender VARCHAR(20),
age	INT,
category VARCHAR(50),
quantiy	INT,
price_per_unit FLOAT,
cogs FLOAT,
total_sale FLOAT
);

-- imported retail_sales_analysis csv file from device 

-- made transaction id as PRIMARY KEY so that it can contain unique and not null values 
alter TABLE retail_sales  ADD PRIMARY KEY (transactions_id);

-- preview of data -- 


select* from retail_sales;
select* from retail_sales 
LIMIT 100 ;


-- 1. total number of unique customer_id 
SELECT COUNT(DISTINCT customer_id) AS total_customers FROM retail_sales;


-- 2.list of all products category 
SELECT DISTINCT category FROM retail_sales;

-- 3.  Check for NULL values in every column (run before cleaning)
SELECT
    SUM(CASE WHEN transactions_id IS NULL THEN 1 ELSE 0 END) AS null_transactions_id,
    SUM(CASE WHEN sale_date IS NULL THEN 1 ELSE 0 END)       AS null_sale_date,
    SUM(CASE WHEN sale_time IS NULL THEN 1 ELSE 0 END)       AS null_sale_time,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END)     AS null_customer_id,
    SUM(CASE WHEN gender IS NULL THEN 1 ELSE 0 END)          AS null_gender,
    SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END)             AS null_age,
    SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END)        AS null_category,
    SUM(CASE WHEN quantiy IS NULL THEN 1 ELSE 0 END)         AS null_quantity,
    SUM(CASE WHEN price_per_unit IS NULL THEN 1 ELSE 0 END)  AS null_price,
    SUM(CASE WHEN cogs IS NULL THEN 1 ELSE 0 END)            AS null_cogs,
    SUM(CASE WHEN total_sale IS NULL THEN 1 ELSE 0 END)      AS null_total_sale
FROM retail_sales;

-- 4. Check for duplicate transaction IDs (transactions_id should be unique)
SELECT transactions_id, COUNT(*)
FROM retail_sales
GROUP BY transactions_id
HAVING COUNT(*) > 1;

-- 5 check date range of dataset 
select MIN(sale_date ) AS first_sale , MAX(sale_date) as last_sale from retail_sales;

-- 6 Check for any illogical/invalid values (e.g. negative or zero quantity/price)
SELECT *
FROM retail_sales
WHERE quantiy <= 0 OR price_per_unit <= 0 OR total_sale <= 0 OR age <= 0;
 -- 7 data cleaning 
 -- 7 View the rows that have NULL values (so you know what you're deleting) 
SELECT * FROM retail_sales
WHERE age IS NULL
   OR quantiy IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;
   
-- 8  Delete rows with NULL values in key analysis columns
--     (only ~13 rows in this dataset are affected, safe to drop)
DELETE FROM retail_sales
WHERE age IS NULL
   OR quantiy IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;
-- 11. Re-confirm row count after cleaning
SELECT COUNT(*) AS records_after_cleaning FROM retail_sales;

-- =====================================================================
-- SECTION 3: DATA ANALYSIS / BUSINESS QUESTIONS
-- =====================================================================

-- Q1. Retrieve all sales made on a specific date
SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';

-- Q2. All transactions for "Clothing" category with quantity > 3 in Nov-2022
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND quantiy > 3
  AND DATE_FORMAT(sale_date, '%Y-%m') = '2022-11';

-- Q3. Total sales (revenue) and total orders for each category
SELECT
    category,
    SUM(total_sale) AS total_revenue,
    COUNT(*) AS total_orders
FROM retail_sales
GROUP BY category
ORDER BY total_revenue DESC;

-- Q4. Average age of customers who purchased from the "Beauty" category
SELECT ROUND(AVG(age), 2) AS avg_age_beauty
FROM retail_sales
WHERE category = 'Beauty';

-- Q5. All transactions where total_sale is greater than 1000
SELECT *
FROM retail_sales
WHERE total_sale > 1000;

-- Q6. Total number of transactions made by each gender, in each category
SELECT
    category,
    gender,
    COUNT(*) AS total_transactions
FROM retail_sales
GROUP BY category, gender
ORDER BY category, gender;

-- Q7. Average sale per month and the best-selling month for each year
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

-- Q8. Top 5 customers by total sales (highest spenders)
SELECT
    customer_id,
    SUM(total_sale) AS total_spent
FROM retail_sales
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 5;

-- Q9. Number of unique customers per category
SELECT
    category,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales
GROUP BY category;

-- Q10. Number of orders by time-of-day shift (Morning <12, Afternoon 12-17, Evening >17)
SELECT
    shift,
    COUNT(*) AS total_orders
FROM (
    SELECT *,
        CASE
            WHEN HOUR(sale_time) < 12 THEN 'Morning'
            WHEN HOUR(sale_time) BETWEEN 12 AND 16 THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
) AS shift_data
GROUP BY shift
ORDER BY total_orders DESC;

