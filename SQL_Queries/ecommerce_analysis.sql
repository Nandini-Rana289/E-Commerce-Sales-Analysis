CREATE DATABASE Ecommerce_Analytics;
USE Ecommerce_Analytics;

SHOW TABLES;

SELECT * FROM PRODUCTS LIMIT 10;
SELECT * FROM orders LIMIT 10;
SELECT * FROM CUSTOMERS LIMIT 10;
SELECT * FROM PAYMENTS LIMIT 10;
SELECT * FROM CATEGORIES LIMIT 10;

SHOW TABLES;

DESCRIBE customers;

SELECT * FROM orders LIMIT 10;




-----Q1

SELECT COUNT(*) AS Total_Orders , SUM(customer_id IS NULL) AS Missng_value, SUM(order_date IS NULL) AS Missing_date,
SUM(total_amount IS NULL) AS Missing_amount,SUM(quantity IS NULL) AS Missing_quantity, SUM(discount_amount IS NULL) AS Missing_discount FROM orders;


select id, count(*) as duplicate_count from orders 
group by id
having count(*) > 1;



SELECT *
FROM orders
WHERE total_amount < 0
   OR quantity <= 0
   OR discount_amount < 0;
   
   
SELECT
    email,
    COUNT(*) AS occurrences
FROM customers
GROUP BY email
HAVING COUNT(*) > 1;


SELECT o.*
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.id
WHERE c.id IS NULL;

SELECT p.*
FROM payments p
LEFT JOIN orders o
    ON p.order_id = o.id
WHERE o.id IS NULL;

----7

SELECT
    SUM(total_amount) AS total_sales
FROM orders;






----8

SELECT
    COUNT(*) AS total_orders
FROM orders;

----9


SELECT
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders;






----10

SELECT
    SUM(quantity) AS total_quantity
FROM orders;

-----11

SELECT
    SUM(discount_amount) AS total_discount
FROM orders;

----12
SELECT *
FROM orders
ORDER BY total_amount DESC
LIMIT 10;

----13


SELECT
    c.id,
    c.full_name,
    COUNT(o.id) AS total_orders,
    SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o
    ON c.id = o.customer_id
GROUP BY c.id, c.full_name
ORDER BY total_spent DESC
LIMIT 10;

----14

SELECT
    c.id,
    c.full_name,
    COUNT(o.id) AS order_count
FROM customers c
JOIN orders o
    ON c.id = o.customer_id
GROUP BY c.id, c.full_name
HAVING COUNT(o.id) > 1
ORDER BY order_count DESC;


-----15

SELECT
    c.id,
    c.full_name,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value
FROM customers c
JOIN orders o
    ON c.id = o.customer_id
GROUP BY c.id, c.full_name
ORDER BY avg_order_value DESC;

----16

SELECT
    c.id,
    c.full_name,
    c.email
FROM customers c
LEFT JOIN orders o
    ON c.id = o.customer_id
WHERE o.id IS NULL;

----17

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    COUNT(*) AS total_orders,
    SUM(total_amount) AS monthly_sales
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;





-----18


WITH MonthlySales AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
        SUM(total_amount) AS monthly_sales
    FROM orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
),

SalesComparison AS (
    SELECT
        sales_month,
        monthly_sales,
        LAG(monthly_sales) OVER (
            ORDER BY sales_month
        ) AS previous_month_sales
    FROM MonthlySales
)

SELECT
    sales_month,
    monthly_sales,
    previous_month_sales,

    ROUND(
        monthly_sales - previous_month_sales,
        2
    ) AS sales_difference,

    ROUND(
        100.0 * (monthly_sales - previous_month_sales)
        / NULLIF(previous_month_sales, 0),
        2
    ) AS growth_percentage

FROM SalesComparison;

----19

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    SUM(total_amount) AS monthly_sales
FROM orders
GROUP BY sales_month
ORDER BY monthly_sales DESC
LIMIT 1;


----20

SELECT
    city,
    COUNT(*) AS total_customers
FROM customers
GROUP BY city
ORDER BY total_customers DESC;

-----21

SELECT
    c.city,
    SUM(o.total_amount) AS total_sales,
    COUNT(o.id) AS total_orders
FROM customers c
JOIN orders o
    ON c.id = o.customer_id
GROUP BY c.city
ORDER BY total_sales DESC;

-----22



SELECT
    payment_method,
    COUNT(*) AS total_transactions
FROM payments
GROUP BY payment_method
ORDER BY total_transactions DESC;





----23

SELECT
    payment_method,
    COUNT(*) AS transactions,
    SUM(transaction_fee) AS total_fees,
    ROUND(AVG(transaction_fee), 2) AS average_fee
FROM payments
GROUP BY payment_method
ORDER BY total_fees DESC;


----24

SELECT
    payment_method,
    COUNT(*) AS transactions,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM payments),
        2
    ) AS transaction_percentage

FROM payments
GROUP BY payment_method
ORDER BY transactions DESC;

----25

SELECT
    product_name,
    price,
    rating
FROM products
ORDER BY price DESC
LIMIT 10;

----26

SELECT
    product_name,
    stock_quantity
FROM products
WHERE stock_quantity < 50
ORDER BY stock_quantity ASC;

----27

SELECT
    c.category_name,
    COUNT(p.id) AS total_products,
    ROUND(AVG(p.price), 2) AS average_product_price
FROM categories c
JOIN products p
    ON c.id = p.category_id
GROUP BY c.id, c.category_name
ORDER BY average_product_price DESC;

----28

SELECT
    product_name,
    rating,
    price
FROM products
WHERE rating IS NOT NULL
ORDER BY rating DESC, price DESC
LIMIT 10;

-----29

WITH CustomerSales AS (
    SELECT
        customer_id,
        SUM(total_amount) AS total_spent
    FROM orders
    GROUP BY customer_id
)

SELECT
    customer_id,
    total_spent,

    DENSE_RANK() OVER (
        ORDER BY total_spent DESC
    ) AS customer_rank

FROM CustomerSales;

----30




SELECT
    id,
    total_amount,

    CASE
        WHEN total_amount >= 3000 THEN 'High Value'
        WHEN total_amount >= 1500 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS order_category

FROM orders;

----31





SELECT
    id,
    order_date,
    total_amount,

    SUM(total_amount) OVER (
        ORDER BY order_date, id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS cumulative_sales

FROM orders;

----32

WITH CustomerSales AS (
    SELECT
        customer_id,
        SUM(total_amount) AS total_spent
    FROM orders
    GROUP BY customer_id
)

SELECT
    customer_id,
    total_spent,
    ROUND(AVG(total_spent) OVER (), 2) AS average_customer_spending,

    CASE
        WHEN total_spent > AVG(total_spent) OVER ()
        THEN 'Above Average'
        ELSE 'Below or Equal Average'
    END AS spending_segment

FROM CustomerSales;

----33

SELECT
    customer_id,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS latest_order_date,
    COUNT(*) AS total_orders
FROM orders
GROUP BY customer_id;

----34

SELECT
    COUNT(*) AS total_orders,

    COUNT(DISTINCT customer_id) AS active_customers,

    ROUND(SUM(total_amount), 2) AS total_sales,

    ROUND(AVG(total_amount), 2) AS average_order_value,

    SUM(quantity) AS total_quantity,

    ROUND(SUM(discount_amount), 2) AS total_discount,

    ROUND(
        SUM(total_amount) / NULLIF(COUNT(DISTINCT customer_id), 0),
        2
    ) AS sales_per_customer

FROM orders;