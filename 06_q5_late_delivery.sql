USE olist; 

SELECT COUNT(*) AS delivered_orders, 
	   SUM(CASE WHEN DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date) THEN 1 ELSE 0 END) AS late_orders,
	   ROUND(100* SUM(CASE WHEN DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)
				THEN 1 ELSE 0 END) / COUNT(*), 1) 					AS late_pct

FROM  orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL; 