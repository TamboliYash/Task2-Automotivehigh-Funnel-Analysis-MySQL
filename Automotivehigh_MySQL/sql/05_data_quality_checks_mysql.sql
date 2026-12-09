-- Referential and event-trail quality checks. Each row returns a named validation and its count.
USE automotivehigh;
SELECT 'enquiries_missing_enquiry_event' AS check_name, COUNT(*) AS issue_count
FROM enquiries e
LEFT JOIN funnel_events f ON f.enquiry_id = e.enquiry_id AND f.event_type = 'enquiry'
WHERE f.event_id IS NULL
UNION ALL
SELECT 'orders_without_paid_purchase_event', COUNT(*)
FROM service_orders so
LEFT JOIN funnel_events f ON f.enquiry_id = so.enquiry_id AND f.event_type = 'purchase'
WHERE so.payment_status = 'paid' AND f.event_id IS NULL
UNION ALL
SELECT 'purchase_events_without_order', COUNT(*)
FROM funnel_events f
LEFT JOIN service_orders so ON so.enquiry_id = f.enquiry_id
WHERE f.event_type = 'purchase' AND so.order_id IS NULL
UNION ALL
SELECT 'duplicate_customer_ids', COUNT(*)
FROM (SELECT customer_id FROM customers GROUP BY customer_id HAVING COUNT(*) > 1) AS dup_customers
UNION ALL
SELECT 'duplicate_enquiry_ids', COUNT(*)
FROM (SELECT enquiry_id FROM enquiries GROUP BY enquiry_id HAVING COUNT(*) > 1) AS dup_enquiries;
