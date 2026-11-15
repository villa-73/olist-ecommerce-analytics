USE olist; 

SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
	   COUNT(DISTINCT o.order_id) 													 AS total_orders, 
       ROUND(SUM(oi.price), 2) 														 AS revenue
       
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id 

LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name

WHERE o.order_status = 'delivered' 
GROUP BY category
ORDER BY revenue DESC
LIMIT 10; 
