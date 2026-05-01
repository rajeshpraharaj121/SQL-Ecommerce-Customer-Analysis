-- CREATE DATABASE ecommerce;
-- USE ecommerce;

-- RENAME TABLE sales_data_clean TO customers;

-- ==============================================================
-- Customer Purchase Analysis Project
-- ==============================================================
-- Description: This script analyzes e-commerce customer 
-- transaction data to uncover insights about revenue trends, 
-- customer behavior, demographic impact, and product performance.
-- ==============================================================

-- 1. Total Revenue Generated
SELECT 
    ROUND(SUM(Purchase_Amount), 2) AS total_revenue
FROM customers;


-- 2. Revenue by Product Category
SELECT 
    Product_Category, 
    ROUND(SUM(Purchase_Amount), 2) AS revenue
FROM customers
GROUP BY Product_Category
ORDER BY revenue DESC;


-- 3. Revenue by City
SELECT 
    City, 
    ROUND(SUM(Purchase_Amount), 2) AS revenue
FROM customers
GROUP BY City
ORDER BY revenue DESC;


-- 4. Top 3 Customers by Total Spending
SELECT 
    Customer_ID, 
    ROUND(SUM(Purchase_Amount), 2) AS total_spent
FROM customers
GROUP BY Customer_ID
ORDER BY total_spent DESC
LIMIT 3;


-- 5. Second Highest Spending Customer (Handling Ties with DENSE_RANK)
WITH RankedCustomers AS (
    SELECT 
        Customer_ID, 
        ROUND(SUM(Purchase_Amount), 2) AS total_spent,
        DENSE_RANK() OVER (ORDER BY SUM(Purchase_Amount) DESC) as spending_rank
    FROM customers
    GROUP BY Customer_ID
)
SELECT 
    Customer_ID, 
    total_spent
FROM RankedCustomers
WHERE spending_rank = 2;


-- 6. Monthly Revenue Trend
SELECT 
    Year, 
    Month, 
    ROUND(SUM(Purchase_Amount), 2) AS monthly_revenue
FROM customers
GROUP BY Year, Month
ORDER BY Year ASC, Month ASC;


-- 7. Running Total Revenue (Window Function)
SELECT 
    Year,
    Month,
    ROUND(SUM(Purchase_Amount), 2) AS monthly_revenue,
    ROUND(SUM(SUM(Purchase_Amount)) OVER (ORDER BY Year ASC, Month ASC), 2) AS running_total
FROM customers
GROUP BY Year, Month;


-- 8. High-Value Customers (Spending > 5000)
SELECT 
    Customer_ID, 
    ROUND(SUM(Purchase_Amount), 2) AS total_spent
FROM customers
GROUP BY Customer_ID
HAVING total_spent > 5000
ORDER BY total_spent DESC;


-- 9. Customers Who Did Not Purchase Electronics (Using NOT EXISTS for optimization)
SELECT DISTINCT 
    c1.Customer_ID
FROM customers c1
WHERE NOT EXISTS (
    SELECT 1 
    FROM customers c2 
    WHERE c1.Customer_ID = c2.Customer_ID 
    AND c2.Product_Category = 'Electronics'
);


-- 10. Highest Revenue Generating City
SELECT 
    City, 
    ROUND(SUM(Purchase_Amount), 2) AS revenue
FROM customers
GROUP BY City
ORDER BY revenue DESC
LIMIT 1;


-- 11. Total Spending by Gender
SELECT 
    Gender, 
    ROUND(SUM(Purchase_Amount), 2) AS total_spent
FROM customers
GROUP BY Gender
ORDER BY total_spent DESC;


-- 12. Revenue by Category Across Cities
SELECT 
    City, 
    Product_Category, 
    ROUND(SUM(Purchase_Amount), 2) AS revenue
FROM customers
GROUP BY City, Product_Category
ORDER BY City ASC, revenue DESC;


-- 13. Revenue by Age Group (Demographic Analysis)
SELECT 
    CASE 
        WHEN Age < 25 THEN 'Under 25'
        WHEN Age BETWEEN 25 AND 35 THEN '25 - 35'
        WHEN Age BETWEEN 36 AND 45 THEN '36 - 45'
        WHEN Age BETWEEN 46 AND 55 THEN '46 - 55'
        ELSE 'Over 55'
    END AS age_group,
    ROUND(SUM(Purchase_Amount), 2) AS total_revenue
FROM customers
GROUP BY age_group
ORDER BY total_revenue DESC;