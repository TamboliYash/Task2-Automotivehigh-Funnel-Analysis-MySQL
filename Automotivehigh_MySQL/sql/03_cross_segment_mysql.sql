-- Region x Customer Type comparison.
USE automotivehigh;
SELECT region, customer_type, COUNT(*) AS enquiries,
       SUM(appointment_reached) AS appointments,
       SUM(checkin_reached) AS checkins,
       SUM(quote_reached) AS quotes,
       SUM(purchase_reached) AS purchases,
       ROUND(100.0 * SUM(purchase_reached) / NULLIF(COUNT(*), 0), 2) AS enquiry_to_purchase_pct,
       ROUND(100.0 * SUM(purchase_reached) / NULLIF(SUM(quote_reached), 0), 2) AS quote_to_purchase_pct,
       ROUND(SUM(CASE WHEN purchase_reached = 1 THEN amount_inr ELSE 0 END), 2) AS revenue_inr
FROM v_enquiry_funnel
GROUP BY region, customer_type
ORDER BY region, customer_type;
