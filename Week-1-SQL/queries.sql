USE CLE_Retail;
GO

-- =============================================
-- Q1: Regional Customer List
-- Display all customers from Texas.
-- Sort the customer names alphabetically.
-- =============================================

SELECT
    customer_id,
    name,
    city,
    segment
FROM customers
WHERE state = 'Texas'
ORDER BY name ASC;


-- Q2: Premium Product List
--  Display products from a selected category with unit price greater than 500.
-- Sort products from highest to lowest price.

SELECT
    product_id,
    product_name,
    category,
    unit_price
FROM products
WHERE category = 'Electronics'
  AND unit_price > 500
ORDER BY unit_price DESC;

-- =============================================
-- Q3: January 2026 Orders
-- Display all orders placed in January 2026,excluding cancelled orders.
-- =============================================

SELECT
    order_id,
    customer_id,
    order_date,
    status,
    payment_method
FROM orders
WHERE order_date >= '2026-01-01'
  AND order_date < '2026-02-01'
  AND status <> 'Cancelled'
ORDER BY order_date ASC;

-- =============================================
-- Q4: Orders by Status
-- Count the total number of orders under each order status.
-- =============================================

SELECT
    status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY status
ORDER BY status;

-- =============================================
-- Q5: Net Revenue by Category
-- Calculate total net revenue for each product category.
-- Include only Completed orders.
-- =============================================

SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price * (1 - oi.discount))
        AS net_revenue
FROM order_items oi
INNER JOIN orders o
    ON oi.order_id = o.order_id
INNER JOIN products p
    ON oi.product_id = p.product_id
WHERE o.status = 'Completed'
GROUP BY p.category
ORDER BY net_revenue DESC;

-- =============================================
-- Q6: Monthly Revenue
-- Calculate net revenue month-wise and year-wise for Completed orders.
-- =============================================

SELECT
    YEAR(o.order_date) AS order_year,
    MONTH(o.order_date) AS order_month,
    SUM(oi.quantity * oi.unit_price * (1 - oi.discount))
        AS monthly_revenue
FROM order_items oi
INNER JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.status = 'Completed'
GROUP BY
    YEAR(o.order_date),
    MONTH(o.order_date)
ORDER BY
    order_year,
    order_month;
 -- =============================================
-- Q7: Top 10 Products by Revenue
-- Find the 10 products generating the highest net revenue.
-- Include total units sold.
-- =============================================

SELECT TOP 10
    p.product_id,
    p.product_name,
    SUM(oi.quantity * oi.unit_price * (1 - oi.discount))
        AS net_revenue,
    SUM(oi.quantity) AS units_sold
FROM order_items oi
 JOIN orders o ON oi.order_id = o.order_id
 JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Completed'
GROUP BY p.product_id, p.product_name
ORDER BY net_revenue DESC;

-- =============================================
-- Q8: 20 Most Recent Orders
-- Display the 20 most recent orders with customer name and city.
-- =============================================

SELECT TOP 20
    o.order_id,
    c.name AS customer_name,
    c.city,
    o.order_date,
    o.status
FROM orders o
 JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC, o.order_id DESC;

-- =============================================
-- Q9: Customers Without Orders
-- Find customers who have never placed an order.
-- =============================================

SELECT
    c.customer_id,
    c.name,
    c.signup_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.customer_id IS NULL;

-- =============================================
-- Q10: Average Completed Order Value
-- Objective: Calculate the average value of completed orders.
-- =============================================
WITH order_totals AS (
    SELECT o.order_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS
           order_value
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Completed'
    GROUP BY o.order_id
)
SELECT AVG(order_value) AS avg_order_value
FROM order_totals;

-- =============================================
-- Q11: Repeat Customers
-- Objective: Find customers who have placed more than one Completed order.
-- =============================================

SELECT
    c.customer_id,
    c.name,
    COUNT(o.order_id) AS completed_orders
FROM customers c
 JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'Completed'
GROUP BY
    c.customer_id,
    c.name
HAVING COUNT(o.order_id) > 1
ORDER BY completed_orders DESC;

-- =============================================
-- Q11: Repeat Customers
-- Objective: Find customers who have placed more than one Completed order.
-- =============================================

SELECT
    c.customer_id,
    c.name,
    COUNT(DISTINCT o.order_id) AS order_count
FROM customers c
JOIN orders o
    ON o.customer_id = c.customer_id
WHERE o.status = 'Completed'
GROUP BY
    c.customer_id,
    c.name
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY order_count DESC;

-- =============================================
-- Q12: Order Size Bands
-- Objective: Categorize completed orders based on their net order value.
-- =============================================

WITH order_totals AS (
    SELECT
        o.order_id,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS order_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY o.order_id
)

SELECT CASE
        WHEN order_value < 1000 THEN 'Small'
        WHEN order_value <= 5000 THEN 'Medium'
        ELSE 'Large'
    END AS order_band,
    COUNT(*) AS order_count
FROM order_totals
GROUP BY
    CASE
        WHEN order_value < 1000 THEN 'Small'
        WHEN order_value <= 5000 THEN 'Medium'
        ELSE 'Large'
    END;
    
-- =============================================
-- Q13: Customer Segment Summary
-- Objective: Show customers, unique orders and accurate net revenue for each segment.
-- =============================================

WITH unique_orders AS (
    SELECT DISTINCT
        order_id,
        customer_id,
        status
    FROM orders
),
segment_summary AS (
    SELECT
        c.segment,
        COUNT(DISTINCT c.customer_id) AS customers,
        COUNT(DISTINCT o.order_id) AS orders,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount))
            AS net_revenue
    FROM customers c
    JOIN unique_orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY c.segment
)
SELECT *
FROM segment_summary;

-- =============================================
-- Q14: Data Quality Checks
--  Find duplicate Order IDs and missing keys
-- =============================================

SELECT
    order_id,
    COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT
    COUNT(*) AS bad_rows
FROM order_items
WHERE product_id IS NULL
   OR quantity <= 0;

   -- =============================================
-- Q15: Latest Order per Customer
-- Objective: Find the most recent order for   each customer.
-- =============================================

WITH ranked AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_date DESC, order_id DESC
        ) AS rn
    FROM orders
)
SELECT
    customer_id,
    order_id,
    order_date
FROM ranked
WHERE rn = 1;