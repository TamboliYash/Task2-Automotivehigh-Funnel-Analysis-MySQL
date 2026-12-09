-- Compare key funnel metrics by Region and Customer Type separately.
USE automotivehigh;
WITH raw_segments AS (
  SELECT 'Region' AS segment_dimension, region AS segment,
    COUNT(*) AS enquiries,
    SUM(appointment_reached) AS appointments,
    SUM(checkin_reached) AS checkins,
    SUM(inspection_reached) AS inspections,
    SUM(quote_reached) AS quotes,
    SUM(purchase_reached) AS purchases,
    SUM(CASE WHEN purchase_reached = 1 THEN amount_inr ELSE 0 END) AS revenue_inr,
    AVG(CASE WHEN purchase_reached = 1 THEN amount_inr END) AS average_order_value_inr,
    AVG(CASE WHEN purchase_reached = 1
             THEN TIMESTAMPDIFF(SECOND, enquiry_ts, purchase_ts) / 86400.0 END) AS avg_days_enquiry_to_purchase
  FROM v_enquiry_funnel GROUP BY region
  UNION ALL
  SELECT 'Customer Type', customer_type,
    COUNT(*), SUM(appointment_reached), SUM(checkin_reached), SUM(inspection_reached), SUM(quote_reached), SUM(purchase_reached),
    SUM(CASE WHEN purchase_reached = 1 THEN amount_inr ELSE 0 END),
    AVG(CASE WHEN purchase_reached = 1 THEN amount_inr END),
    AVG(CASE WHEN purchase_reached = 1
             THEN TIMESTAMPDIFF(SECOND, enquiry_ts, purchase_ts) / 86400.0 END)
  FROM v_enquiry_funnel GROUP BY customer_type
), metrics AS (
  SELECT *,
    ROUND(100.0 * appointments / NULLIF(enquiries, 0), 2) AS enquiry_to_appointment_pct,
    ROUND(100.0 * checkins / NULLIF(appointments, 0), 2) AS appointment_to_checkin_pct,
    ROUND(100.0 * quotes / NULLIF(inspections, 0), 2) AS inspection_to_quote_pct,
    ROUND(100.0 * purchases / NULLIF(quotes, 0), 2) AS quote_to_purchase_pct,
    ROUND(100.0 * purchases / NULLIF(enquiries, 0), 2) AS enquiry_to_purchase_pct,
    ROUND(revenue_inr, 2) AS revenue_inr_rounded,
    ROUND(average_order_value_inr, 2) AS average_order_value_inr_rounded,
    ROUND(avg_days_enquiry_to_purchase, 2) AS avg_days_enquiry_to_purchase_rounded
  FROM raw_segments
)
SELECT segment_dimension, segment, enquiries, appointments, checkins, inspections, quotes, purchases,
       enquiry_to_appointment_pct, appointment_to_checkin_pct, inspection_to_quote_pct, quote_to_purchase_pct,
       enquiry_to_purchase_pct, revenue_inr_rounded AS revenue_inr,
       average_order_value_inr_rounded AS average_order_value_inr,
       avg_days_enquiry_to_purchase_rounded AS avg_days_enquiry_to_purchase,
       RANK() OVER (PARTITION BY segment_dimension ORDER BY enquiry_to_purchase_pct DESC) AS conversion_rank
FROM metrics
ORDER BY segment_dimension, conversion_rank, segment;
