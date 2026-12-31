-- Inventory Management System | MySQL 8.0+
-- Portfolio project: schema, sample data, automation, reporting and optimization.
-- Run this file in MySQL Workbench. It recreates the database.

DROP DATABASE IF EXISTS inventory_management;
CREATE DATABASE inventory_management;
USE inventory_management;

-- 1. MASTER TABLES
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(120) UNIQUE,
    phone VARCHAR(20),
    city VARCHAR(60),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE warehouses (
    warehouse_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_name VARCHAR(100) NOT NULL,
    city VARCHAR(60) NOT NULL
);

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(30) NOT NULL UNIQUE,
    product_name VARCHAR(120) NOT NULL,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    unit_cost DECIMAL(10,2) NOT NULL CHECK (unit_cost >= 0),
    selling_price DECIMAL(10,2) NOT NULL CHECK (selling_price >= 0),
    reorder_level INT NOT NULL DEFAULT 10 CHECK (reorder_level >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(category_id),
    CONSTRAINT fk_products_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE inventory (
    warehouse_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity_on_hand INT NOT NULL DEFAULT 0 CHECK (quantity_on_hand >= 0),
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (warehouse_id, product_id),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 2. TRANSACTION TABLES
CREATE TABLE purchase_orders (
    purchase_order_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    order_date DATE NOT NULL,
    status ENUM('PENDING','RECEIVED','CANCELLED') NOT NULL DEFAULT 'PENDING',
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
);

CREATE TABLE purchase_order_items (
    purchase_order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_cost DECIMAL(10,2) NOT NULL CHECK (unit_cost >= 0),
    PRIMARY KEY (purchase_order_id, product_id),
    FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders(purchase_order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE sales_orders (
    sales_order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(120) NOT NULL,
    warehouse_id INT NOT NULL,
    order_date DATE NOT NULL,
    status ENUM('PENDING','COMPLETED','CANCELLED') NOT NULL DEFAULT 'PENDING',
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
);

CREATE TABLE sales_order_items (
    sales_order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (sales_order_id, product_id),
    FOREIGN KEY (sales_order_id) REFERENCES sales_orders(sales_order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE stock_movements (
    movement_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    warehouse_id INT NOT NULL,
    product_id INT NOT NULL,
    movement_type ENUM('OPENING','PURCHASE_IN','SALE_OUT','ADJUSTMENT_IN','ADJUSTMENT_OUT') NOT NULL,
    quantity_change INT NOT NULL,
    reference_type VARCHAR(30),
    reference_id INT,
    movement_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    INDEX idx_movement_product_time (product_id, movement_time)
);

-- 3. SAMPLE MASTER DATA
INSERT INTO suppliers (supplier_name, contact_email, phone, city) VALUES
('TechSource Distributors','sales@techsource.example','9000000001','Delhi'),
('OfficeHub Supplies','orders@officehub.example','9000000002','Mumbai'),
('HomeStyle Wholesale','support@homestyle.example','9000000003','Pune'),
('Gadget World','contact@gadgetworld.example','9000000004','Bengaluru');

INSERT INTO categories (category_name) VALUES
('Electronics'),('Office Supplies'),('Home & Kitchen'),('Accessories');

INSERT INTO warehouses (warehouse_name, city) VALUES
('Central Warehouse','Bhopal'),
('North Warehouse','Delhi'),
('West Warehouse','Mumbai');

INSERT INTO products
(sku, product_name, category_id, supplier_id, unit_cost, selling_price, reorder_level) VALUES
('EL-001','Wireless Mouse',1,1,450.00,699.00,20),
('EL-002','Mechanical Keyboard',1,1,1800.00,2499.00,12),
('EL-003','USB-C Hub',1,4,900.00,1299.00,15),
('OF-001','Notebook Pack',2,2,120.00,199.00,30),
('OF-002','Office Chair',2,2,3200.00,4499.00,8),
('HM-001','Water Bottle',3,3,180.00,299.00,25),
('HM-002','Storage Container Set',3,3,350.00,549.00,18),
('AC-001','Laptop Sleeve',4,4,400.00,649.00,15),
('AC-002','Wireless Headphones',4,1,1400.00,1999.00,10),
('AC-003','Phone Stand',4,4,150.00,249.00,20);

INSERT INTO inventory (warehouse_id, product_id, quantity_on_hand) VALUES
(1,1,55),(1,2,14),(1,3,9),(1,4,80),(1,5,6),
(1,6,42),(1,7,17),(1,8,22),(1,9,11),(1,10,35),
(2,1,18),(2,2,8),(2,3,20),(2,4,25),(2,5,12),
(3,6,15),(3,7,28),(3,8,7),(3,9,16),(3,10,19);

INSERT INTO purchase_orders (supplier_id, warehouse_id, order_date, status) VALUES
(1,1,'2026-12-01','RECEIVED'),
(2,1,'2026-12-05','RECEIVED'),
(4,2,'2026-12-10','PENDING');

INSERT INTO purchase_order_items VALUES
(1,1,30,450.00),(1,2,10,1800.00),(1,9,12,1400.00),
(2,4,50,120.00),(2,5,5,3200.00),
(3,3,20,900.00),(3,8,15,400.00);

INSERT INTO sales_orders (customer_name, warehouse_id, order_date, status) VALUES
('Aarav Retail',1,'2026-12-12','COMPLETED'),
('Bright Office',1,'2026-12-14','COMPLETED'),
('City Electronics',2,'2026-12-16','COMPLETED'),
('Meera Stores',3,'2026-12-18','PENDING'),
('Nova Traders',1,'2026-12-20','CANCELLED');

INSERT INTO sales_order_items VALUES
(1,1,5,699.00),(1,3,2,1299.00),(2,4,10,199.00),
(2,5,1,4499.00),(3,2,3,2499.00),(3,9,2,1999.00),
(4,6,4,299.00),(4,10,5,249.00),(5,8,3,649.00);

-- 4. DATA QUALITY AND BUSINESS LOGIC
DELIMITER $$

CREATE TRIGGER trg_inventory_no_negative_update
BEFORE UPDATE ON inventory
FOR EACH ROW
BEGIN
    IF NEW.quantity_on_hand < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Inventory quantity cannot be negative';
    END IF;
END$$

CREATE PROCEDURE receive_purchase_order(IN p_purchase_order_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_warehouse_id INT;

    DECLARE item_cursor CURSOR FOR
        SELECT poi.product_id, poi.quantity
        FROM purchase_order_items poi
        WHERE poi.purchase_order_id = p_purchase_order_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    START TRANSACTION;

    SELECT status, warehouse_id
      INTO v_status, v_warehouse_id
    FROM purchase_orders
    WHERE purchase_order_id = p_purchase_order_id
    FOR UPDATE;

    IF v_status IS NULL OR v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Purchase order does not exist or is not pending';
    END IF;

    OPEN item_cursor;
    purchase_loop: LOOP
        FETCH item_cursor INTO v_product_id, v_quantity;
        IF v_done = 1 THEN
            LEAVE purchase_loop;
        END IF;

        INSERT INTO inventory (warehouse_id, product_id, quantity_on_hand)
        VALUES (v_warehouse_id, v_product_id, v_quantity)
        ON DUPLICATE KEY UPDATE quantity_on_hand = quantity_on_hand + v_quantity;

        INSERT INTO stock_movements
        (warehouse_id, product_id, movement_type, quantity_change, reference_type, reference_id)
        VALUES (v_warehouse_id, v_product_id, 'PURCHASE_IN', v_quantity, 'PURCHASE_ORDER', p_purchase_order_id);
    END LOOP;
    CLOSE item_cursor;

    UPDATE purchase_orders
    SET status = 'RECEIVED'
    WHERE purchase_order_id = p_purchase_order_id;

    COMMIT;
END$$

CREATE PROCEDURE complete_sales_order(IN p_sales_order_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_warehouse_id INT;

    DECLARE item_cursor CURSOR FOR
        SELECT soi.product_id, soi.quantity
        FROM sales_order_items soi
        WHERE soi.sales_order_id = p_sales_order_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    START TRANSACTION;

    SELECT status, warehouse_id
      INTO v_status, v_warehouse_id
    FROM sales_orders
    WHERE sales_order_id = p_sales_order_id
    FOR UPDATE;

    IF v_status IS NULL OR v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sales order does not exist or is not pending';
    END IF;

    -- Validate all items before changing stock.
    IF EXISTS (
        SELECT 1
        FROM sales_order_items soi
        LEFT JOIN inventory i
          ON i.product_id = soi.product_id
         AND i.warehouse_id = v_warehouse_id
        WHERE soi.sales_order_id = p_sales_order_id
          AND COALESCE(i.quantity_on_hand, 0) < soi.quantity
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock for this sales order';
    END IF;

    OPEN item_cursor;
    sales_loop: LOOP
        FETCH item_cursor INTO v_product_id, v_quantity;
        IF v_done = 1 THEN
            LEAVE sales_loop;
        END IF;

        UPDATE inventory
        SET quantity_on_hand = quantity_on_hand - v_quantity
        WHERE warehouse_id = v_warehouse_id AND product_id = v_product_id;

        INSERT INTO stock_movements
        (warehouse_id, product_id, movement_type, quantity_change, reference_type, reference_id)
        VALUES (v_warehouse_id, v_product_id, 'SALE_OUT', -v_quantity, 'SALES_ORDER', p_sales_order_id);
    END LOOP;
    CLOSE item_cursor;

    UPDATE sales_orders
    SET status = 'COMPLETED'
    WHERE sales_order_id = p_sales_order_id;

    COMMIT;
END$$

DELIMITER ;

-- Seed opening stock movement records for audit history.
INSERT INTO stock_movements
(warehouse_id, product_id, movement_type, quantity_change, reference_type, reference_id)
SELECT warehouse_id, product_id, 'OPENING', quantity_on_hand, 'INITIAL_LOAD', NULL
FROM inventory;

-- 5. REPORTING VIEWS
CREATE VIEW vw_inventory_status AS
SELECT
    w.warehouse_name,
    p.product_id,
    p.sku,
    p.product_name,
    c.category_name,
    i.quantity_on_hand,
    p.reorder_level,
    CASE
        WHEN i.quantity_on_hand = 0 THEN 'OUT OF STOCK'
        WHEN i.quantity_on_hand <= p.reorder_level THEN 'LOW STOCK'
        ELSE 'IN STOCK'
    END AS stock_status,
    p.unit_cost,
    i.quantity_on_hand * p.unit_cost AS inventory_cost_value
FROM inventory i
JOIN products p ON p.product_id = i.product_id
JOIN categories c ON c.category_id = p.category_id
JOIN warehouses w ON w.warehouse_id = i.warehouse_id;

CREATE VIEW vw_sales_summary AS
SELECT
    so.sales_order_id,
    so.order_date,
    so.customer_name,
    w.warehouse_name,
    SUM(soi.quantity) AS units_sold,
    SUM(soi.quantity * soi.unit_price) AS order_revenue
FROM sales_orders so
JOIN sales_order_items soi ON soi.sales_order_id = so.sales_order_id
JOIN warehouses w ON w.warehouse_id = so.warehouse_id
WHERE so.status = 'COMPLETED'
GROUP BY so.sales_order_id, so.order_date, so.customer_name, w.warehouse_name;

-- 6. BUSINESS / ANALYTICAL QUERIES

-- Q1: Products currently below their reorder threshold.
SELECT * FROM vw_inventory_status
WHERE stock_status IN ('LOW STOCK','OUT OF STOCK')
ORDER BY quantity_on_hand;

-- Q2: Total inventory value by warehouse.
SELECT warehouse_name, SUM(inventory_cost_value) AS total_inventory_value
FROM vw_inventory_status
GROUP BY warehouse_name
ORDER BY total_inventory_value DESC;

-- Q3: Revenue by product.
SELECT p.product_name,
       SUM(soi.quantity) AS units_sold,
       SUM(soi.quantity * soi.unit_price) AS revenue
FROM sales_orders so
JOIN sales_order_items soi ON soi.sales_order_id = so.sales_order_id
JOIN products p ON p.product_id = soi.product_id
WHERE so.status = 'COMPLETED'
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC;

-- Q4: Top 3 products by revenue in each category.
WITH product_revenue AS (
    SELECT c.category_name, p.product_id, p.product_name,
           SUM(soi.quantity * soi.unit_price) AS revenue
    FROM sales_orders so
    JOIN sales_order_items soi ON soi.sales_order_id = so.sales_order_id
    JOIN products p ON p.product_id = soi.product_id
    JOIN categories c ON c.category_id = p.category_id
    WHERE so.status = 'COMPLETED'
    GROUP BY c.category_name, p.product_id, p.product_name
),
ranked_products AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY category_name ORDER BY revenue DESC) AS revenue_rank
    FROM product_revenue
)
SELECT * FROM ranked_products
WHERE revenue_rank <= 3
ORDER BY category_name, revenue_rank;

-- Q5: Supplier purchase spend.
SELECT s.supplier_name,
       SUM(poi.quantity * poi.unit_cost) AS purchase_value
FROM purchase_orders po
JOIN purchase_order_items poi ON poi.purchase_order_id = po.purchase_order_id
JOIN suppliers s ON s.supplier_id = po.supplier_id
WHERE po.status IN ('RECEIVED','PENDING')
GROUP BY s.supplier_id, s.supplier_name
ORDER BY purchase_value DESC;

-- Q6: Stock movement audit trail.
SELECT sm.movement_time, p.sku, p.product_name, w.warehouse_name,
       sm.movement_type, sm.quantity_change, sm.reference_type, sm.reference_id
FROM stock_movements sm
JOIN products p ON p.product_id = sm.product_id
JOIN warehouses w ON w.warehouse_id = sm.warehouse_id
ORDER BY sm.movement_time DESC, sm.movement_id DESC;

-- Q7: Products with no sales in completed orders.
SELECT p.product_id, p.product_name
FROM products p
LEFT JOIN sales_order_items soi ON soi.product_id = p.product_id
LEFT JOIN sales_orders so
  ON so.sales_order_id = soi.sales_order_id
 AND so.status = 'COMPLETED'
GROUP BY p.product_id, p.product_name
HAVING COUNT(so.sales_order_id) = 0;

-- 7. INDEXING (primary/unique keys are indexed automatically)
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_supplier ON products(supplier_id);
CREATE INDEX idx_sales_date_status ON sales_orders(order_date, status);
CREATE INDEX idx_purchase_date_status ON purchase_orders(order_date, status);
CREATE INDEX idx_sales_items_product ON sales_order_items(product_id);

-- Example query plan to inspect:
EXPLAIN
SELECT p.product_name, SUM(soi.quantity * soi.unit_price) AS revenue
FROM sales_orders so
JOIN sales_order_items soi ON soi.sales_order_id = so.sales_order_id
JOIN products p ON p.product_id = soi.product_id
WHERE so.status = 'COMPLETED'
GROUP BY p.product_id, p.product_name;

-- 8. TEST THE AUTOMATION (uncomment and run separately)
-- Receive pending purchase order 3; inventory increases and stock movement is logged.
-- CALL receive_purchase_order(3);
--
-- Complete pending sales order 4; stock decreases and movement is logged.
-- CALL complete_sales_order(4);
--
-- Check the results:
-- SELECT * FROM inventory ORDER BY warehouse_id, product_id;
-- SELECT * FROM stock_movements ORDER BY movement_id DESC;
