CREATE OR REPLACE VIEW `your-gcp-project-id.portfolio_ecommerce_audit.ecommerce_ops_master_en` AS
WITH monthly_metrics AS (
  SELECT 
    FORMAT_TIMESTAMP('%Y-%m', TIMESTAMP(order_purchase_timestamp)) AS month_period,
    COUNT(order_id) AS total_orders,
    COUNTIF(order_status = 'delivered') AS delivered_orders,
    COUNTIF(order_status IN ('canceled', 'unavailable')) AS canceled_orders,
    -- Average days from purchase to carrier handoff (warehouse bottleneck)
    ROUND(AVG(TIMESTAMP_DIFF(TIMESTAMP(order_delivered_carrier_date), TIMESTAMP(order_purchase_timestamp), HOUR)) / 24.0, 1) AS warehouse_dispatch_days,
    -- Average total days until final customer delivery
    ROUND(AVG(TIMESTAMP_DIFF(TIMESTAMP(order_delivered_customer_date), TIMESTAMP(order_purchase_timestamp), DAY)), 1) AS total_delivery_days,
    -- Orders delivered AFTER the estimated delivery date
    COUNTIF(TIMESTAMP(order_delivered_customer_date) > TIMESTAMP(order_estimated_delivery_date)) AS late_deliveries
  FROM `your-gcp-project-id.portfolio_ecommerce_audit.Orders`
  WHERE order_purchase_timestamp IS NOT NULL
  GROUP BY 1
  HAVING total_orders >= 100
)
SELECT 
  month_period,
  total_orders,
  delivered_orders,
  canceled_orders,
  warehouse_dispatch_days,
  total_delivery_days,
  late_deliveries,
  ROUND(SAFE_DIVIDE(late_deliveries, delivered_orders) * 100, 1) AS late_delivery_pct,
  ROUND(SAFE_DIVIDE(canceled_orders, total_orders) * 100, 1) AS cancellation_pct,
  -- Financial estimation (Average Order Value: $85 USD and CAC: $22 USD)
  ROUND(delivered_orders * 85.0, 2) AS estimated_revenue_usd,
  ROUND(total_orders * 22.0, 2) AS ad_spend_usd,
  ROUND(SAFE_DIVIDE((delivered_orders - late_deliveries) * 85.0, total_orders * 22.0), 2) AS adjusted_net_roas
FROM monthly_metrics
ORDER BY month_period DESC;