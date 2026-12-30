CREATE OR REPLACE VIEW `your-gcp-project-id.portfolio_ecommerce_audit.vw_executive_alerts_en` AS
SELECT 
  month_period,
  total_orders,
  warehouse_dispatch_days,
  total_delivery_days,
  late_delivery_pct,
  cancellation_pct,
  estimated_revenue_usd,
  ad_spend_usd,
  adjusted_net_roas,
  CASE 
    WHEN late_delivery_pct > 15.0 THEN 'CRITICAL: Logistics Collapse (>15% delays)'
    WHEN adjusted_net_roas < 2.5 THEN 'CRITICAL: Low Net ROAS due to Cancellations/Delays'
    WHEN warehouse_dispatch_days > 3.5 THEN 'WARNING: Warehouse Bottleneck'
    ELSE 'OPTIMAL'
  END AS audit_status
FROM `your-gcp-project-id.portfolio_ecommerce_audit.ecommerce_ops_master_en`
ORDER BY month_period DESC;