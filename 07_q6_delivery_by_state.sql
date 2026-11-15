USE olist; 

SELECT c.customer_state AS State,
COUNT(*) AS delivered_orders,
ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 1) AS avg_delivery_days,
ROUND(100 * SUM(CASE WHEN DATE(o.order_delivered_customer_date) >
 DATE(o.order_estimated_delivery_date) THEN 1 ELSE 0 END) / COUNT(*), 1)		 AS late_pct
 

FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered' 
AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state 
ORDER BY avg_delivery_days DESC; 
