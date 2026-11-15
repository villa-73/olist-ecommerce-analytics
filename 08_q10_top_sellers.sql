USE olist;

SELECT  oi.seller_id,
		s.seller_state AS state, 
        COUNT(DISTINCT o.order_id) AS total_orders, 
        ROUND(SUM(oi.price), 2) AS revenue, 
        ROUND(100 * SUM(CASE WHEN DATE(o.order_delivered_carrier_date) > DATE(oi.shipping_limit_date) 
        THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_ship_pct 
        

FROM orders o 
JOIN order_items oi ON o.order_id = oi.order_id
JOIN sellers s ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_carrier_date IS NOT NULL 
GROUP BY oi.seller_id, s.seller_state
ORDER BY revenue DESC
LIMIT 10; 