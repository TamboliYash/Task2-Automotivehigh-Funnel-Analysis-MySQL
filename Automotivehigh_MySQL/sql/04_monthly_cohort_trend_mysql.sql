-- Monthly enquiry cohorts segmented by both region and customer type.
USE automotivehigh;
WITH monthly AS (
  SELECT DATE_FORMAT(enquiry_at, '%Y-%m') AS enquiry_month,
         region, customer_type,
         COUNT(*) AS enquiries,
         SUM(purchase_reached) AS purchases,
         ROUND(100.0 * SUM(purchase_reached) / NULLIF(COUNT(*), 0), 2) AS purchase_conversion_pct,
         ROUND(SUM(CASE WHEN purchase_reached = 1 THEN amount_inr ELSE 0 END), 2) AS revenue_inr
  FROM v_enquiry_funnel
  GROUP BY DATE_FORMAT(enquiry_at, '%Y-%m'), region, customer_type
)
SELECT enquiry_month, region, customer_type, enquiries, purchases, purchase_conversion_pct, revenue_inr,
       LAG(purchase_conversion_pct) OVER (PARTITION BY region, customer_type ORDER BY enquiry_month) AS prior_month_conversion_pct,
       ROUND(purchase_conversion_pct - LAG(purchase_conversion_pct)
             OVER (PARTITION BY region, customer_type ORDER BY enquiry_month), 2) AS change_vs_prior_month_pp
FROM monthly
ORDER BY enquiry_month, region, customer_type;
