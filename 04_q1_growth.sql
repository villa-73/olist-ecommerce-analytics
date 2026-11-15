USE olist;

WITH monthly AS (
SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')  AS order_month,
COUNT(DISTINCT o.order_id) 								 AS total_orders,
ROUND(SUM(oi.price), 2) 								 AS revenue

FROM orders o 
JOIN order_items oi ON o.order_id = oi.order_id 
WHERE o.order_status = 'delivered'
GROUP BY order_month 
)
SELECT order_month,
	   total_orders,
       revenue, 
       LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
       
       ROUND((revenue - LAG(revenue) OVER (ORDER BY order_month)) 
       / LAG (revenue) OVER (ORDER BY order_month) * 100, 1 
       
	) AS growth_pct
    
FROM monthly 
ORDER BY order_month; 