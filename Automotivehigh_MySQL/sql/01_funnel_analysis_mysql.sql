-- Funnel counts, sequential drop-offs and conversions for every Region x Customer Type.
-- Requires MySQL 8.0+ and the v_enquiry_funnel view.
USE automotivehigh;
WITH segment_counts AS (
  SELECT region, customer_type,
    SUM(enquiry_reached) AS enquiry_count,
    SUM(appointment_reached) AS appointment_count,
    SUM(checkin_reached) AS checkin_count,
    SUM(inspection_reached) AS inspection_count,
    SUM(quote_reached) AS quote_count,
    SUM(purchase_reached) AS purchase_count
  FROM v_enquiry_funnel
  GROUP BY region, customer_type
), stage_rows AS (
  SELECT region, customer_type, 1 AS stage_order, 'Enquiry' AS stage_name, enquiry_count AS reached_count FROM segment_counts
  UNION ALL SELECT region, customer_type, 2, 'Appointment booked', appointment_count FROM segment_counts
  UNION ALL SELECT region, customer_type, 3, 'Vehicle checked in', checkin_count FROM segment_counts
  UNION ALL SELECT region, customer_type, 4, 'Inspection completed', inspection_count FROM segment_counts
  UNION ALL SELECT region, customer_type, 5, 'Quotation shared', quote_count FROM segment_counts
  UNION ALL SELECT region, customer_type, 6, 'Paid purchase', purchase_count FROM segment_counts
), with_previous AS (
  SELECT *,
    LAG(reached_count) OVER (PARTITION BY region, customer_type ORDER BY stage_order) AS previous_stage_count,
    FIRST_VALUE(reached_count) OVER (
      PARTITION BY region, customer_type ORDER BY stage_order
      ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS enquiry_base
  FROM stage_rows
)
SELECT region, customer_type, stage_order, stage_name, reached_count,
       COALESCE(previous_stage_count, 0) AS previous_stage_count,
       CASE WHEN stage_order = 1 THEN 0 ELSE previous_stage_count - reached_count END AS drop_off_count,
       CASE WHEN stage_order = 1 THEN 100.0
            WHEN previous_stage_count > 0 THEN ROUND(100.0 * reached_count / previous_stage_count, 2)
            ELSE NULL END AS stage_conversion_pct,
       CASE WHEN enquiry_base > 0 THEN ROUND(100.0 * reached_count / enquiry_base, 2) ELSE NULL END AS overall_conversion_pct
FROM with_previous
ORDER BY region, customer_type, stage_order;
