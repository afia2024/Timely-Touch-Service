
-- ==========================================
-- TIMELY TOUCH SERVICE
-- BUSINESS MANAGEMENT & DATA ANALYTICS SYSTEM
-- ==========================================

CREATE DATABASE IF NOT EXISTS timely_touch_service;

USE timely_touch_service;


-- ==========================================
-- TABLE 1: CUSTOMERS
-- ==========================================

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    address VARCHAR(255),
    zip_code VARCHAR(10),
    preferred_detergent VARCHAR(100),
    preferred_scent VARCHAR(100),
    date_joined DATE,
    notes TEXT
);


-- ==========================================
-- TABLE 2: SERVICE PLANS
-- ==========================================

CREATE TABLE IF NOT EXISTS service_plans (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    plan_name VARCHAR(50) NOT NULL UNIQUE,
    turnaround_hours INT NOT NULL,
    bags_per_week INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    description TEXT
);


-- ==========================================
-- TABLE 3: ORDERS
-- ==========================================

CREATE TABLE IF NOT EXISTS orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    plan_id INT NOT NULL,
    order_date DATE NOT NULL,
    pickup_date DATETIME,
    delivery_date DATETIME,
    order_status VARCHAR(30) DEFAULT 'Pending',
    total_amount DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    FOREIGN KEY (plan_id)
        REFERENCES service_plans(plan_id)
);


-- ==========================================
-- TABLE 4: PAYMENTS
-- ==========================================

CREATE TABLE IF NOT EXISTS payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_date DATE,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50),
    payment_status VARCHAR(30) DEFAULT 'Pending',

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);


-- ==========================================
-- TABLE 5: INVENTORY
-- ==========================================

CREATE TABLE IF NOT EXISTS inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    quantity INT NOT NULL DEFAULT 0,
    unit VARCHAR(30),
    reorder_level INT DEFAULT 5,
    unit_cost DECIMAL(10,2),
    last_updated TIMESTAMP
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
);


-- ==========================================
-- TABLE 6: EXPENSES
-- ==========================================

CREATE TABLE IF NOT EXISTS expenses (
    expense_id INT AUTO_INCREMENT PRIMARY KEY,
    expense_date DATE NOT NULL,
    category VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50)
);


-- ==========================================
-- ADD SERVICE PLANS
-- ==========================================

INSERT INTO service_plans
(plan_name, turnaround_hours, bags_per_week,
 price, description)
VALUES
('Standard', 24, 1, 75.00,
 'Standard laundry service'),

('Express', 12, 2, 180.00,
 'Express laundry service'),

('Priority', 6, 3, 240.00,
 'Priority laundry service')

ON DUPLICATE KEY UPDATE
    plan_id = service_plans.plan_id;


-- ==========================================
-- PHASE 2: SAMPLE CUSTOMER DATA
-- ==========================================

INSERT INTO customers
(first_name, last_name, phone, email,
 address, zip_code, preferred_detergent,
 preferred_scent, date_joined, notes)
VALUES

('Maya', 'Johnson', '555-0101',
 'maya.test@example.com',
 '123 Example Street', '10463',
 'Tide', 'Fresh', '2026-11-01',
 'Sample customer'),

('Daniel', 'Brown', '555-0102',
 'daniel.test@example.com',
 '456 Sample Avenue', '10468',
 'Gain', 'Lavender', '2026-11-02',
 'Sample customer'),

('Sophia', 'Williams', '555-0103',
 'sophia.test@example.com',
 '789 Demo Road', '10458',
 'All Free Clear', 'Unscented',
 '2026-11-03', 'Sample customer')

ON DUPLICATE KEY UPDATE
    customer_id = customers.customer_id;


-- ==========================================
-- SAMPLE ORDER 1: MAYA JOHNSON
-- ==========================================

INSERT INTO orders
(customer_id, plan_id, order_date,
 pickup_date, delivery_date,
 order_status, total_amount)

SELECT
    c.customer_id,
    sp.plan_id,
    '2026-11-11',
    '2026-11-11 09:00:00',
    '2026-11-12 09:00:00',
    'Pending',
    75.00

FROM customers c
CROSS JOIN service_plans sp

WHERE c.email = 'maya.test@example.com'
AND sp.plan_name = 'Standard'

AND NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
    AND o.plan_id = sp.plan_id
    AND o.pickup_date = '2026-11-11 09:00:00'
);


-- ==========================================
-- SAMPLE ORDER 2: DANIEL BROWN
-- ==========================================

INSERT INTO orders
(customer_id, plan_id, order_date,
 pickup_date, delivery_date,
 order_status, total_amount)

SELECT
    c.customer_id,
    sp.plan_id,
    '2026-11-11',
    '2026-11-11 10:00:00',
    '2026-11-11 22:00:00',
    'In Progress',
    180.00

FROM customers c
CROSS JOIN service_plans sp

WHERE c.email = 'daniel.test@example.com'
AND sp.plan_name = 'Express'

AND NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
    AND o.plan_id = sp.plan_id
    AND o.pickup_date = '2026-11-11 10:00:00'
);


-- ==========================================
-- SAMPLE ORDER 3: SOPHIA WILLIAMS
-- ==========================================

INSERT INTO orders
(customer_id, plan_id, order_date,
 pickup_date, delivery_date,
 order_status, total_amount)

SELECT
    c.customer_id,
    sp.plan_id,
    '2026-11-11',
    '2026-11-11 12:00:00',
    '2026-11-11 18:00:00',
    'Completed',
    240.00

FROM customers c
CROSS JOIN service_plans sp

WHERE c.email = 'sophia.test@example.com'
AND sp.plan_name = 'Priority'

AND NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
    AND o.plan_id = sp.plan_id
    AND o.pickup_date = '2026-11-11 12:00:00'
);


-- ==========================================
-- VERIFY ALL SIX TABLES
-- ==========================================

SHOW TABLES;


-- ==========================================
-- VIEW SERVICE PLANS
-- ==========================================

SELECT * FROM service_plans;


-- ==========================================
-- VIEW CUSTOMERS
-- ==========================================

SELECT * FROM customers;


-- ==========================================
-- VIEW LAUNDRY ORDERS
-- THREE-TABLE JOIN
-- ==========================================

SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,
    sp.plan_name,
    o.order_date,
    o.order_status,
    o.total_amount

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

JOIN service_plans sp
    ON o.plan_id = sp.plan_id

ORDER BY o.order_id;


-- ==========================================
-- VIEW PAYMENTS
-- ==========================================

SELECT * FROM payments;


-- ==========================================
-- CHECK FOR EXISTING DUPLICATE ORDERS
-- ==========================================

SELECT
    customer_id,
    plan_id,
    pickup_date,
    COUNT(*) AS number_of_orders
FROM orders
GROUP BY customer_id, plan_id, pickup_date
HAVING COUNT(*) > 1;
 
 
-- ==========================================
-- PHASE 2: SAMPLE PAYMENTS
-- ==========================================

USE timely_touch_service;

-- MAYA: FULL PAYMENT

INSERT INTO payments
(order_id, payment_date, amount,
 payment_method, payment_status)
SELECT
    o.order_id,
    '2026-11-11',
    75.00,
    'Card',
    'Completed'
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.email = 'maya.test@example.com'
AND o.pickup_date = '2026-11-11 09:00:00'
AND NOT EXISTS (
    SELECT 1 FROM payments p
    WHERE p.order_id = o.order_id
    AND p.payment_date = '2026-11-11'
    AND p.amount = 75.00
);


-- DANIEL: PARTIAL PAYMENT

INSERT INTO payments
(order_id, payment_date, amount,
 payment_method, payment_status)
SELECT
    o.order_id,
    '2026-11-11',
    90.00,
    'Cash',
    'Completed'
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.email = 'daniel.test@example.com'
AND o.pickup_date = '2026-11-11 10:00:00'
AND NOT EXISTS (
    SELECT 1 FROM payments p
    WHERE p.order_id = o.order_id
    AND p.payment_date = '2026-11-11'
    AND p.amount = 90.00
);


-- ==========================================
-- PAYMENT AND OUTSTANDING BALANCE REPORT
-- ==========================================

SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,

    o.total_amount,

    COALESCE(SUM(
        CASE
            WHEN p.payment_status = 'Completed'
            THEN p.amount
            ELSE 0
        END
    ), 0) AS amount_paid,

    o.total_amount - COALESCE(SUM(
        CASE
            WHEN p.payment_status = 'Completed'
            THEN p.amount
            ELSE 0
        END
    ), 0) AS balance_due

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

LEFT JOIN payments p
    ON o.order_id = p.order_id

GROUP BY
    o.order_id,
    c.first_name,
    c.last_name,
    o.total_amount

ORDER BY o.order_id;


-- ==========================================
-- PHASE 2: INVENTORY MANAGEMENT
-- ==========================================

USE timely_touch_service;

INSERT INTO inventory
(item_name, category, quantity,
 unit, reorder_level, unit_cost)

SELECT 'Tide Detergent', 'Detergent',
       20, 'Bottles', 5, 12.99
WHERE NOT EXISTS (
    SELECT 1 FROM inventory
    WHERE item_name = 'Tide Detergent'
);

INSERT INTO inventory
(item_name, category, quantity,
 unit, reorder_level, unit_cost)

SELECT 'Fabric Softener', 'Laundry Supplies',
       10, 'Bottles', 5, 8.99
WHERE NOT EXISTS (
    SELECT 1 FROM inventory
    WHERE item_name = 'Fabric Softener'
);

INSERT INTO inventory
(item_name, category, quantity,
 unit, reorder_level, unit_cost)

SELECT 'Laundry Bags', 'Packaging',
       50, 'Bags', 10, 2.50
WHERE NOT EXISTS (
    SELECT 1 FROM inventory
    WHERE item_name = 'Laundry Bags'
);

INSERT INTO inventory
(item_name, category, quantity,
 unit, reorder_level, unit_cost)

SELECT 'Dryer Sheets', 'Laundry Supplies',
       3, 'Boxes', 5, 6.99
WHERE NOT EXISTS (
    SELECT 1 FROM inventory
    WHERE item_name = 'Dryer Sheets'
);


-- ==========================================
-- INVENTORY REPORT
-- ==========================================

SELECT
    item_name,
    category,
    quantity,
    unit,
    unit_cost,
    quantity * unit_cost AS inventory_value,

    CASE
        WHEN quantity <= reorder_level
        THEN 'Low Stock'
        ELSE 'In Stock'
    END AS stock_status

FROM inventory;


-- ==========================================
-- PHASE 2: BUSINESS EXPENSES
-- ==========================================

INSERT INTO expenses
(expense_date, category, description,
 amount, payment_method)

SELECT '2026-11-11', 'Supplies',
       'Laundry detergent purchase',
       45.00, 'Card'
WHERE NOT EXISTS (
    SELECT 1 FROM expenses
    WHERE expense_date = '2026-11-11'
    AND description = 'Laundry detergent purchase'
);

INSERT INTO expenses
(expense_date, category, description,
 amount, payment_method)

SELECT '2026-11-11', 'Transportation',
       'Pickup and delivery fuel',
       30.00, 'Cash'
WHERE NOT EXISTS (
    SELECT 1 FROM expenses
    WHERE expense_date = '2026-11-11'
    AND description = 'Pickup and delivery fuel'
);

INSERT INTO expenses
(expense_date, category, description,
 amount, payment_method)

SELECT '2026-11-11', 'Packaging',
       'Laundry bags purchase',
       25.00, 'Card'
WHERE NOT EXISTS (
    SELECT 1 FROM expenses
    WHERE expense_date = '2026-11-11'
    AND description = 'Laundry bags purchase'
);


-- ==========================================
-- EXPENSE REPORT
-- ==========================================

SELECT
    category,
    SUM(amount) AS total_expenses
FROM expenses
GROUP BY category;


-- ==========================================
-- FINANCIAL SUMMARY
-- ==========================================

SELECT
    (SELECT COALESCE(SUM(amount), 0)
     FROM payments
     WHERE payment_status = 'Completed')
     AS payments_received,

    (SELECT COALESCE(SUM(amount), 0)
     FROM expenses)
     AS total_expenses,

    (SELECT COALESCE(SUM(amount), 0)
     FROM payments
     WHERE payment_status = 'Completed')
     -
    (SELECT COALESCE(SUM(amount), 0)
     FROM expenses)
     AS net_cash_flow;


-- ==========================================
-- TIMELY TOUCH SERVICE
-- BUSINESS DATA ANALYTICS
-- ==========================================

USE timely_touch_service;


-- REPORT 1: BUSINESS PERFORMANCE (KPIs)

SELECT
    (SELECT COUNT(*) FROM customers)
        AS total_customers,

    (SELECT COUNT(*) FROM orders)
        AS total_orders,

    (SELECT COALESCE(SUM(total_amount), 0)
     FROM orders)
        AS total_order_value,

    (SELECT COALESCE(SUM(amount), 0)
     FROM payments
     WHERE payment_status = 'Completed')
        AS payments_received,

    (SELECT COALESCE(SUM(amount), 0)
     FROM expenses)
        AS total_expenses;


-- REPORT 2: SERVICE PLAN PERFORMANCE

SELECT
    sp.plan_name,
    COUNT(o.order_id) AS total_orders,
    COALESCE(SUM(o.total_amount), 0)
        AS total_order_value

FROM service_plans sp

LEFT JOIN orders o
    ON sp.plan_id = o.plan_id

GROUP BY sp.plan_id, sp.plan_name

ORDER BY total_order_value DESC;


-- REPORT 3: ORDER STATUS ANALYSIS

SELECT
    order_status,
    COUNT(*) AS total_orders

FROM orders

GROUP BY order_status;


-- REPORT 4: CUSTOMER ORDER VALUE

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,

    COUNT(o.order_id) AS total_orders,

    COALESCE(SUM(o.total_amount), 0)
        AS total_order_value

FROM customers c

LEFT JOIN orders o
    ON c.customer_id = o.customer_id

GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name

ORDER BY total_order_value DESC;


-- REPORT 5: MONTHLY ORDER VALUE

SELECT
    DATE_FORMAT(order_date, '%Y-%m')
        AS order_month,

    COUNT(*) AS total_orders,

    SUM(total_amount) AS total_order_value

FROM orders

GROUP BY DATE_FORMAT(order_date, '%Y-%m')

ORDER BY order_month;


-- REPORT 6: LOW STOCK ALERT

SELECT
    item_name,
    quantity,
    reorder_level

FROM inventory

WHERE quantity <= reorder_level;


-- REPORT 7: EXPENSE ANALYSIS

SELECT
    category,
    SUM(amount) AS total_expenses

FROM expenses

GROUP BY category

ORDER BY total_expenses DESC;


-- REPORT 8: CASH FLOW SUMMARY

SELECT
    (SELECT COALESCE(SUM(amount), 0)
     FROM payments
     WHERE payment_status = 'Completed')
        AS cash_received,

    (SELECT COALESCE(SUM(amount), 0)
     FROM expenses)
        AS cash_spent,

    (SELECT COALESCE(SUM(amount), 0)
     FROM payments
     WHERE payment_status = 'Completed')
    -
    (SELECT COALESCE(SUM(amount), 0)
     FROM expenses)
        AS net_cash_flow;








USE timely_touch_service;

SELECT
    COUNT(*) AS total_orders,
    SUM(total_amount) AS total_order_value
FROM orders;

-- CUSTOMER PAYMENT ANALYSIS

SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    o.total_amount AS order_value,
    COALESCE(SUM(p.amount), 0) AS amount_paid,
    o.total_amount - COALESCE(SUM(p.amount), 0) AS balance_due
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
LEFT JOIN payments p
    ON o.order_id = p.order_id
    AND p.payment_status = 'Completed'
GROUP BY o.order_id, c.first_name,
         c.last_name, o.total_amount;

-- BUSINESS FINANCIAL SUMMARY VIEW

CREATE OR REPLACE VIEW financial_summary AS
SELECT
    (SELECT COALESCE(SUM(total_amount), 0)
     FROM orders) AS total_order_value,

    (SELECT COALESCE(SUM(amount), 0)
     FROM payments
     WHERE payment_status = 'Completed')
     AS total_payments,

    (SELECT COALESCE(SUM(amount), 0)
     FROM expenses) AS total_expenses,

    (SELECT COALESCE(SUM(total_amount), 0)
     FROM orders)
    -
    (SELECT COALESCE(SUM(amount), 0)
     FROM payments
     WHERE payment_status = 'Completed')
     AS outstanding_balance,

    (SELECT COALESCE(SUM(amount), 0)
     FROM payments
     WHERE payment_status = 'Completed')
    -
    (SELECT COALESCE(SUM(amount), 0)
     FROM expenses) AS net_cash_flow;

SELECT * FROM financial_summary;

CREATE OR REPLACE VIEW customer_balances AS
SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,
    o.total_amount AS order_value,
    COALESCE(SUM(p.amount), 0) AS amount_paid,
    o.total_amount - COALESCE(SUM(p.amount), 0)
        AS balance_due
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
LEFT JOIN payments p
    ON o.order_id = p.order_id
    AND p.payment_status = 'Completed'
GROUP BY o.order_id, c.first_name,
         c.last_name, o.total_amount;

SELECT * FROM customer_balances;