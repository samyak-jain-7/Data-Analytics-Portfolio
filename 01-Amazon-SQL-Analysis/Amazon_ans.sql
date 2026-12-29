-- =====================================================
-- Brazilian E-Commerce Sales & Delivery Analysis
-- Author: Samyak Jain
-- Database: MySQL 8.0+
-- =====================================================

-- PROJECT OVERVIEW AND KEY PERFORMANCE INDICATORS

SELECT
    (SELECT COUNT(*)
     FROM orders) AS Total_Orders,

    (SELECT COUNT(*)
     FROM order_items) AS Total_Order_Items,

    (SELECT COUNT(DISTINCT customer_unique_id)
     FROM customers) AS Unique_Customers,

    (SELECT COUNT(*)
     FROM sellers) AS Total_Sellers,

    (SELECT ROUND(SUM(payment_value), 2)
     FROM order_payments) AS Total_Payments,

    ROUND(
        (SELECT SUM(payment_value) FROM order_payments) /
        (SELECT COUNT(*) FROM orders), 2
    ) AS Avg_Order_Value,

    ROUND(
        (SELECT COUNT(*) FROM order_items) /
        (SELECT COUNT(*) FROM orders), 2
    ) AS Avg_Basket_Size;

# Q1. Find the total number of orders fulfilled by each seller state.

-- SELECT S.seller_state, COUNT(DISTINCT OT.order_id) AS Total_Orders
-- FROM order_items AS OT
-- JOIN sellers AS S ON S.seller_id = OT.seller_id
-- GROUP BY S.seller_state
-- ORDER BY Total_Orders DESC;

# Q2. For each product category, calculate the cumulative revenue generated as orders come in over time

-- WITH Monthly_Cat_Sales AS (
--     SELECT P.product_category_name,
--            DATE_FORMAT(O.order_purchase_timestamp, '%Y-%m') AS order_month,
--            SUM(OT.price) AS monthly_revenue
--     FROM products AS P
--     JOIN order_items AS OT ON OT.product_id = P.product_id
--     JOIN orders AS O ON O.order_id = OT.order_id
--     WHERE P.product_category_name IS NOT NULL
--     GROUP BY P.product_category_name, DATE_FORMAT(O.order_purchase_timestamp, '%Y-%m')
-- )
-- SELECT product_category_name,
--        order_month,
--        ROUND(monthly_revenue, 2) AS monthly_revenue,
--        ROUND(SUM(monthly_revenue) OVER (
--            PARTITION BY product_category_name
--            ORDER BY order_month
--        ), 2) AS cumulative_revenue
-- FROM Monthly_Cat_Sales
-- ORDER BY product_category_name, order_month
-- LIMIT 15;

# Q3. Which payment method do customers use the most, and what is the average order value for each payment type? 
-- WITH Order_Value AS ( SELECT order_id, SUM(payment_value) AS Total_Amount
-- FROM order_payments
-- GROUP BY order_id)
-- SELECT OP.payment_type, COUNT( DISTINCT OP.order_id) AS total_orders, ROUND(AVG(OV.Total_Amount),2) AS Avg_Order_Value
-- FROM order_payments AS OP
-- JOIN Order_Value AS OV ON OP.order_id = OV.order_id
-- GROUP BY OP.payment_type
-- ORDER BY total_orders DESC

# Q4. Find the customer who has spent the most money across all their orders. 
-- SELECT C.customer_unique_id, ROUND(SUM(OP.payment_value),2) AS Total_spent
-- FROM customers AS C
-- JOIN orders AS O ON O.customer_id = C.customer_id
-- JOIN order_payments AS OP ON OP.order_id = O.order_id
-- GROUP BY C.customer_unique_id
-- ORDER BY Total_spent DESC LIMIT 10;


 # Q5. Find the average review score for each product category.
-- SELECT P.product_category_name, COUNT(R.review_id) AS Review_Count ,ROUND(AVG(R.review_score),2) AS AVG_Review_Score
-- FROM products AS P
-- LEFT JOIN order_items AS OT ON OT.product_id = P.product_id
-- LEFT JOIN order_reviews AS R  ON R.order_id = OT.order_id
-- WHERE P.product_category_name IS NOT NULL
-- GROUP BY P.product_category_name
-- ORDER BY AVG_Review_Score DESC LIMIT 10;

# Q6. Find the total number of orders placed by each customer, broken down by the state they live in.
-- SELECT C.customer_unique_id, COUNT(O.order_id) AS Total_Count, C.customer_state
--  FROM customers AS C
--  JOIN orders AS O ON O.customer_id = C.customer_id
-- GROUP BY C.customer_unique_id, C.customer_state
-- ORDER BY Total_Count DESC LIMIT 10;

# Q7. Identify sellers who registered on the platform but have never fulfilled a single order.
-- SELECT S.seller_id, S.seller_state
-- FROM sellers AS S 
-- LEFT JOIN order_items AS OT ON OT.seller_id = S.seller_id
-- WHERE OT.order_item_id IS NULL;

# Q8. Find the top 5 product categories by total revenue. 
-- SELECT P.product_category_name, ROUND(SUM(OI.price),2) AS Total_Revenue
-- FROM products AS P
-- JOIN order_items AS OI ON OI.product_id = P.product_id
-- GROUP BY P.product_category_name
-- ORDER BY Total_Revenue DESC LIMIT 5;

# Q9. Find the median delivery time (in days) between order placement and actual delivery.
-- WITH A AS (
-- SELECT DATEDIFF(DATE(order_delivered_customer_date),DATE(order_purchase_timestamp))  AS Time_Diff
-- FROM orders
-- WHERE order_delivered_customer_date IS NOT NULL AND order_status = 'delivered'),
-- B AS ( SELECT Time_Diff, ROW_NUMBER() OVER(ORDER BY Time_Diff) AS RN, COUNT(*) OVER() AS Total_Count
-- FROM A )
-- SELECT AVG(Time_Diff) AS Median_Delivery_Time
-- FROM B
-- WHERE RN IN( FLOOR((Total_Count+1)/2), FLOOR((Total_Count+2)/2)
-- );


# Q10. Find all products that have never been ordered. 
-- SELECT P.product_category_name , P.product_id
-- FROM products AS P
-- LEFT JOIN order_items AS OT ON OT.product_id = P.product_id
-- WHERE OT.product_id IS NULL;

# Q11. Find sellers who have fulfilled more orders than the average seller on the platform. 
-- WITH A AS (SELECT S.seller_id, COUNT(Distinct OT.order_id) AS Total_Order_Count
-- FROM order_items AS OT
-- JOIN sellers AS S ON S.seller_id = OT.seller_id
-- GROUP BY S.seller_id)
-- SELECT seller_id, Total_Order_Count, (SELECT ROUND(AVG(Total_Order_Count),2) FROM A) AS AVG_Count FROM A
-- WHERE Total_Order_Count > (SELECT ROUND(AVG(Total_Order_Count),2) FROM A)
-- ORDER BY Total_Order_Count DESC LIMIT 10;

# Q12. Find which Brazilian states have the highest average customer review score for orders delivered there. 
-- SELECT C.customer_state, ROUND(AVG(R.review_score),2) AS Avg_Reviews
-- FROM customers AS C
-- JOIN orders AS O ON O.customer_id = C.customer_id
-- JOIN order_reviews AS R ON O.order_id = R.order_id
-- WHERE LOWER(O.order_status) = 'delivered'
-- GROUP BY C.customer_state
-- ORDER BY Avg_Reviews DESC LIMIT 5;

# Q13. Identify customers who have placed orders but never left a review. 
-- SELECT  C.customer_unique_id, COUNT(DISTINCT O.order_id) AS Total_Orders
-- FROM customers AS C
-- JOIN orders AS O ON O.customer_id = C.customer_id
-- LEFT JOIN order_reviews AS R ON R.order_id = O.order_id
-- GROUP BY C.customer_unique_id
-- HAVING COUNT(R.review_id) = 0;

# Q14. Find the month with the highest number of orders placed across the entire platform. 
-- SELECT DATE_FORMAT(order_purchase_timestamp,'%Y-%m') AS Order_month, COUNT(*) AS Total_order_placed
-- FROM orders
-- GROUP BY DATE_FORMAT(order_purchase_timestamp,'%Y-%m')
-- ORDER BY Total_order_placed DESC LIMIT 5;




