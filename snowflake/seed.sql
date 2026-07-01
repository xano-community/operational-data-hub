-- Operational Data Hub — demo dataset for Snowflake.
--
-- Run this once in your Snowflake account (Snowsight worksheet or SnowSQL) to create the
-- CUSTOMERS and ORDERS objects the hub queries, seeded with a realistic spread of data.
-- The env vars you point Xano at (SNOWFLAKE_DATABASE / SNOWFLAKE_SCHEMA / SNOWFLAKE_WAREHOUSE)
-- must match where you create these. Defaults below use XANO_DEMO.PUBLIC on COMPUTE_WH.

CREATE DATABASE IF NOT EXISTS XANO_DEMO;
CREATE SCHEMA IF NOT EXISTS XANO_DEMO.PUBLIC;

-- Customers: STATUS is stored UPPERCASE (the search endpoint upper-cases its filter).
CREATE OR REPLACE TABLE XANO_DEMO.PUBLIC.CUSTOMERS (
  CUSTOMER_ID TEXT,
  NAME        TEXT,
  EMAIL       TEXT,
  STATUS      TEXT,
  PHONE       TEXT,
  CREATED_AT  TIMESTAMP
);

INSERT INTO XANO_DEMO.PUBLIC.CUSTOMERS (CUSTOMER_ID, NAME, EMAIL, STATUS, PHONE, CREATED_AT) VALUES
  ('C001', 'Acme Corporation',  'ops@acme.example',      'ACTIVE',   '+1-415-555-0100', '2024-01-15 10:00:00'),
  ('C002', 'Beta Labs',         'hi@beta.example',       'ACTIVE',   '+1-212-555-0142', '2024-02-03 09:30:00'),
  ('C003', 'Carter Retail',     'sales@carter.example',  'INACTIVE', '+1-303-555-0111', '2023-11-20 14:15:00'),
  ('C004', 'Delta Freight',     'ops@delta.example',     'ACTIVE',   '+44-20-5555-0198','2024-03-10 08:45:00'),
  ('C005', 'Echo Systems',      'contact@echo.example',  'PROSPECT', '+1-206-555-0173', '2024-04-01 11:05:00'),
  ('C006', 'Foxtrot Media',     'hello@foxtrot.example', 'PROSPECT', '+1-312-555-0155', '2024-04-22 16:20:00'),
  ('C007', 'Gamma Industrial',  'info@gamma.example',    'INACTIVE', '+1-646-555-0190', '2023-09-05 13:00:00'),
  ('C008', 'Helio Energy',      'team@helio.example',    'ACTIVE',   '+1-702-555-0126', '2024-05-18 10:40:00');

-- Orders: spread across six months so the monthly revenue rollup returns multiple rows.
CREATE OR REPLACE TABLE XANO_DEMO.PUBLIC.ORDERS (
  ORDER_ID    TEXT,
  CUSTOMER_ID TEXT,
  ORDER_DATE  DATE,
  AMOUNT      NUMBER(12,2)
);

INSERT INTO XANO_DEMO.PUBLIC.ORDERS (ORDER_ID, CUSTOMER_ID, ORDER_DATE, AMOUNT) VALUES
  ('O1001', 'C001', '2024-01-08', 1200.00),
  ('O1002', 'C002', '2024-01-19',  850.50),
  ('O1003', 'C001', '2024-01-27', 2300.00),
  ('O1004', 'C004', '2024-02-05',  990.00),
  ('O1005', 'C002', '2024-02-14', 1750.25),
  ('O1006', 'C008', '2024-02-23',  430.00),
  ('O1007', 'C001', '2024-03-03', 3100.00),
  ('O1008', 'C004', '2024-03-12', 1280.75),
  ('O1009', 'C002', '2024-03-19',  600.00),
  ('O1010', 'C008', '2024-03-28', 2050.00),
  ('O1011', 'C001', '2024-04-06',  975.00),
  ('O1012', 'C004', '2024-04-15', 1899.99),
  ('O1013', 'C008', '2024-04-24', 3400.00),
  ('O1014', 'C002', '2024-05-02',  720.00),
  ('O1015', 'C001', '2024-05-11', 2600.50),
  ('O1016', 'C004', '2024-05-20', 1150.00),
  ('O1017', 'C008', '2024-05-29',  505.25),
  ('O1018', 'C001', '2024-06-04', 4200.00),
  ('O1019', 'C002', '2024-06-13', 1320.00),
  ('O1020', 'C008', '2024-06-22', 2780.75);
