-- Automotivehigh Stage 2: MySQL 8.0+ schema
-- Run this once in MySQL Workbench before importing the CSV data.
CREATE DATABASE IF NOT EXISTS automotivehigh
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE automotivehigh;

CREATE TABLE IF NOT EXISTS customers (
  customer_id VARCHAR(20) NOT NULL,
  customer_type VARCHAR(20) NOT NULL,
  region VARCHAR(20) NOT NULL,
  city VARCHAR(80) NOT NULL,
  created_at DATETIME NOT NULL,
  PRIMARY KEY (customer_id),
  CONSTRAINT chk_customers_type CHECK (customer_type IN ('Individual','Fleet','Corporate')),
  CONSTRAINT chk_customers_region CHECK (region IN ('North','South','East','West','Central')),
  KEY idx_customer_region_type (region, customer_type)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS vehicles (
  vehicle_id VARCHAR(20) NOT NULL,
  customer_id VARCHAR(20) NOT NULL,
  make VARCHAR(60) NOT NULL,
  model VARCHAR(80) NOT NULL,
  model_year SMALLINT NOT NULL,
  PRIMARY KEY (vehicle_id),
  CONSTRAINT chk_vehicle_model_year CHECK (model_year BETWEEN 1990 AND 2026),
  CONSTRAINT fk_vehicles_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  KEY idx_vehicles_customer (customer_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS enquiries (
  enquiry_id VARCHAR(20) NOT NULL,
  customer_id VARCHAR(20) NOT NULL,
  vehicle_id VARCHAR(20) NOT NULL,
  enquiry_at DATETIME NOT NULL,
  lead_channel VARCHAR(40) NOT NULL,
  service_category VARCHAR(60) NOT NULL,
  PRIMARY KEY (enquiry_id),
  CONSTRAINT fk_enquiries_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  CONSTRAINT fk_enquiries_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id),
  KEY idx_enquiries_customer (customer_id),
  KEY idx_enquiries_vehicle (vehicle_id),
  KEY idx_enquiries_date (enquiry_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS funnel_events (
  event_id BIGINT NOT NULL,
  enquiry_id VARCHAR(20) NOT NULL,
  event_type VARCHAR(40) NOT NULL,
  event_ts DATETIME NOT NULL,
  event_note VARCHAR(255) NULL,
  PRIMARY KEY (event_id),
  CONSTRAINT chk_event_type CHECK (event_type IN ('enquiry','appointment_booked','vehicle_checked_in','inspection_completed','quotation_shared','purchase','follow_up_call')),
  CONSTRAINT fk_events_enquiry FOREIGN KEY (enquiry_id) REFERENCES enquiries(enquiry_id),
  KEY idx_events_enquiry_type_ts (enquiry_id, event_type, event_ts),
  KEY idx_events_timestamp (event_ts)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS service_orders (
  order_id VARCHAR(20) NOT NULL,
  enquiry_id VARCHAR(20) NOT NULL,
  order_date DATETIME NOT NULL,
  service_type VARCHAR(60) NOT NULL,
  amount_inr DECIMAL(12,2) NOT NULL,
  payment_status VARCHAR(20) NOT NULL,
  PRIMARY KEY (order_id),
  UNIQUE KEY uq_service_orders_enquiry (enquiry_id),
  CONSTRAINT chk_order_amount CHECK (amount_inr >= 0),
  CONSTRAINT chk_payment_status CHECK (payment_status IN ('paid','pending','refunded')),
  CONSTRAINT fk_orders_enquiry FOREIGN KEY (enquiry_id) REFERENCES enquiries(enquiry_id),
  KEY idx_orders_date (order_date)
) ENGINE=InnoDB;

-- Drop and recreate the analytical view so it picks up the current definition.
DROP VIEW IF EXISTS v_enquiry_funnel;
CREATE VIEW v_enquiry_funnel AS
WITH ranked_events AS (
  SELECT enquiry_id, event_type, event_ts, event_id,
         ROW_NUMBER() OVER (
           PARTITION BY enquiry_id, event_type
           ORDER BY event_ts, event_id
         ) AS event_rank
  FROM funnel_events
  WHERE event_type IN ('enquiry','appointment_booked','vehicle_checked_in',
                       'inspection_completed','quotation_shared','purchase')
), first_events AS (
  SELECT enquiry_id, event_type, event_ts
  FROM ranked_events
  WHERE event_rank = 1
), event_pivot AS (
  SELECT enquiry_id,
    MAX(CASE WHEN event_type='enquiry' THEN event_ts END) AS enquiry_ts,
    MAX(CASE WHEN event_type='appointment_booked' THEN event_ts END) AS appointment_ts,
    MAX(CASE WHEN event_type='vehicle_checked_in' THEN event_ts END) AS checkin_ts,
    MAX(CASE WHEN event_type='inspection_completed' THEN event_ts END) AS inspection_ts,
    MAX(CASE WHEN event_type='quotation_shared' THEN event_ts END) AS quote_ts,
    MAX(CASE WHEN event_type='purchase' THEN event_ts END) AS purchase_ts
  FROM first_events
  GROUP BY enquiry_id
), joined AS (
  SELECT e.enquiry_id, e.enquiry_at, e.lead_channel, e.service_category,
         c.customer_id, c.customer_type, c.region, c.city,
         v.make AS vehicle_brand, v.model AS vehicle_model,
         p.enquiry_ts, p.appointment_ts, p.checkin_ts, p.inspection_ts,
         p.quote_ts, p.purchase_ts,
         so.order_id, so.order_date, so.amount_inr, so.payment_status
  FROM enquiries e
  JOIN customers c ON c.customer_id = e.customer_id
  JOIN vehicles v ON v.vehicle_id = e.vehicle_id
  LEFT JOIN event_pivot p ON p.enquiry_id = e.enquiry_id
  LEFT JOIN service_orders so ON so.enquiry_id = e.enquiry_id
), stage_flags AS (
  SELECT *,
    CASE WHEN enquiry_ts IS NOT NULL THEN 1 ELSE 0 END AS enquiry_reached,
    CASE WHEN enquiry_ts IS NOT NULL AND appointment_ts IS NOT NULL
              AND appointment_ts >= enquiry_ts THEN 1 ELSE 0 END AS appointment_reached,
    CASE WHEN enquiry_ts IS NOT NULL AND appointment_ts IS NOT NULL
              AND appointment_ts >= enquiry_ts AND checkin_ts IS NOT NULL
              AND checkin_ts >= appointment_ts THEN 1 ELSE 0 END AS checkin_reached,
    CASE WHEN enquiry_ts IS NOT NULL AND appointment_ts IS NOT NULL
              AND appointment_ts >= enquiry_ts AND checkin_ts IS NOT NULL
              AND checkin_ts >= appointment_ts AND inspection_ts IS NOT NULL
              AND inspection_ts >= checkin_ts THEN 1 ELSE 0 END AS inspection_reached,
    CASE WHEN enquiry_ts IS NOT NULL AND appointment_ts IS NOT NULL
              AND appointment_ts >= enquiry_ts AND checkin_ts IS NOT NULL
              AND checkin_ts >= appointment_ts AND inspection_ts IS NOT NULL
              AND inspection_ts >= checkin_ts AND quote_ts IS NOT NULL
              AND quote_ts >= inspection_ts THEN 1 ELSE 0 END AS quote_reached,
    CASE WHEN enquiry_ts IS NOT NULL AND appointment_ts IS NOT NULL
              AND appointment_ts >= enquiry_ts AND checkin_ts IS NOT NULL
              AND checkin_ts >= appointment_ts AND inspection_ts IS NOT NULL
              AND inspection_ts >= checkin_ts AND quote_ts IS NOT NULL
              AND quote_ts >= inspection_ts AND purchase_ts IS NOT NULL
              AND purchase_ts >= quote_ts AND payment_status = 'paid'
         THEN 1 ELSE 0 END AS purchase_reached
  FROM joined
)
SELECT * FROM stage_flags;
