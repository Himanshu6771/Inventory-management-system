# Inventory Management System | MySQL Database Project

## Project Overview

The **Inventory Management System** is a relational database project developed using MySQL to manage and monitor inventory operations across multiple warehouses.

The project is designed to handle product information, supplier details, warehouse stock, purchase orders, sales orders, and stock movements. It also provides business-oriented SQL queries and reporting views to help analyze inventory levels, sales performance, purchase spending, and product demand.

The system uses relational database concepts, constraints, stored procedures, triggers, views, indexing, Common Table Expressions (CTEs), and window functions to support reliable inventory management and analytical reporting.

---

## Business Problem

Businesses managing multiple warehouses often face challenges such as:

- Difficulty tracking product availability across different warehouses.
- Inaccurate inventory records due to manual stock updates.
- Risk of stockouts and excess inventory.
- Lack of visibility into purchase and sales transactions.
- Difficulty identifying high-performing and low-performing products.
- Limited tracking of stock movements and inventory history.
- Time-consuming reporting and business analysis.

## Project Objectives

The primary objectives of this project are:

1. Design a structured relational database for inventory management.
2. Maintain product, supplier, category, and warehouse information.
3. Track inventory quantities across multiple warehouses.
4. Manage purchase and sales orders.
5. Automate stock updates through stored procedures.
6. Prevent invalid inventory updates using database constraints and triggers.
7. Maintain an audit trail of stock movements.
8. Generate business insights using SQL queries and reporting views.
9. Improve query performance through appropriate indexing.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| MySQL | Relational database management |
| MySQL Workbench | Database development and query execution |
| SQL | Data definition, manipulation, and analysis |
| Stored Procedures | Automating purchase and sales operations |
| Triggers | Enforcing inventory business rules |
| Views | Simplifying reporting and analysis |
| Indexing | Improving query performance |
| CTEs | Organizing complex SQL queries |
| Window Functions | Ranking products within categories |

---

## Database Architecture

The database contains **10 relational tables**, divided into master tables and transaction tables.

### 1. Master Tables

These tables store the core information required by the inventory system.

| Table | Description |
|---|---|
| `suppliers` | Stores supplier details such as name, email, phone, and city. |
| `categories` | Maintains product categories. |
| `warehouses` | Stores warehouse information and locations. |
| `products` | Maintains product details, SKU, pricing, supplier, and category. |
| `inventory` | Tracks product quantities in individual warehouses. |

### 2. Transaction Tables

These tables maintain purchasing, sales, and inventory movement records.

| Table | Description |
|---|---|
| `purchase_orders` | Stores purchase orders placed with suppliers. |
| `purchase_order_items` | Stores products and quantities included in purchase orders. |
| `sales_orders` | Maintains customer sales order information. |
| `sales_order_items` | Stores products and quantities included in sales orders. |
| `stock_movements` | Maintains an audit trail of inventory changes. |

---

## Entity Relationship Diagram (ERD)

The database follows a relational structure with primary keys and foreign keys to maintain data integrity.

```mermaid
erDiagram
    SUPPLIERS ||--o{ PRODUCTS : supplies
    CATEGORIES ||--o{ PRODUCTS : categorizes
    WAREHOUSES ||--o{ INVENTORY : stores
    PRODUCTS ||--o{ INVENTORY : tracked_in

    SUPPLIERS ||--o{ PURCHASE_ORDERS : receives
    WAREHOUSES ||--o{ PURCHASE_ORDERS : delivered_to
    PURCHASE_ORDERS ||--o{ PURCHASE_ORDER_ITEMS : contains
    PRODUCTS ||--o{ PURCHASE_ORDER_ITEMS : ordered

    WAREHOUSES ||--o{ SALES_ORDERS : processes
    SALES_ORDERS ||--o{ SALES_ORDER_ITEMS : contains
    PRODUCTS ||--o{ SALES_ORDER_ITEMS : sold

    WAREHOUSES ||--o{ STOCK_MOVEMENTS : records
    PRODUCTS ||--o{ STOCK_MOVEMENTS : has

    SUPPLIERS {
        int supplier_id PK
        varchar supplier_name
        varchar contact_email
        varchar phone
        varchar city
    }

    CATEGORIES {
        int category_id PK
        varchar category_name
    }

    WAREHOUSES {
        int warehouse_id PK
        varchar warehouse_name
        varchar city
    }

    PRODUCTS {
        int product_id PK
        varchar sku
        varchar product_name
        int category_id FK
        int supplier_id FK
        decimal unit_cost
        decimal selling_price
        int reorder_level
        boolean is_active
    }

    INVENTORY {
        int warehouse_id PK,FK
        int product_id PK,FK
        int quantity_on_hand
    }

    PURCHASE_ORDERS {
        int purchase_order_id PK
        int supplier_id FK
        int warehouse_id FK
        date order_date
        enum status
    }

    PURCHASE_ORDER_ITEMS {
        int purchase_order_id PK,FK
        int product_id PK,FK
        int quantity
        decimal unit_cost
    }

    SALES_ORDERS {
        int sales_order_id PK
        varchar customer_name
        int warehouse_id FK
        date order_date
        enum status
    }

    SALES_ORDER_ITEMS {
        int sales_order_id PK,FK
        int product_id PK,FK
        int quantity
        decimal unit_price
    }

    STOCK_MOVEMENTS {
        bigint movement_id PK
        int warehouse_id FK
        int product_id FK
        enum movement_type
        int quantity_change
        varchar reference_type
        int reference_id
        timestamp movement_time
    }
```

### Key Relationships

- One supplier can supply multiple products.
- One category can contain multiple products.
- One warehouse can store multiple products.
- One product can be stored in multiple warehouses.
- One purchase order can contain multiple products.
- One sales order can contain multiple products.
- Each product and warehouse can have multiple stock movement records.

**Composite Primary Keys:** The `inventory`, `purchase_order_items`, and `sales_order_items` tables use composite primary keys to uniquely identify product records within their respective warehouse or order.

---

## Key SQL Concepts Implemented

### 1. Database Design and Constraints

- Created 10 relational tables.
- Implemented primary keys and foreign keys.
- Used composite primary keys.
- Applied `NOT NULL`, `UNIQUE`, `DEFAULT`, and `CHECK` constraints.
- Used `ENUM` to restrict valid order and movement statuses.
- Used `AUTO_INCREMENT` for automatically generated identifiers.

### 2. Stored Procedures

Implemented two stored procedures to automate inventory operations.

**`receive_purchase_order()`**

- Accepts a purchase order ID.
- Checks whether the purchase order is pending.
- Retrieves products and quantities using a cursor.
- Adds received quantities to warehouse inventory.
- Records each purchase in the `stock_movements` table.
- Updates the purchase order status to `RECEIVED`.

**`complete_sales_order()`**

- Accepts a sales order ID.
- Checks whether the sales order is pending.
- Validates stock availability for all products.
- Prevents order completion if sufficient stock is unavailable.
- Deducts sold quantities from inventory.
- Records sales-related stock movements.
- Updates the sales order status to `COMPLETED`.

Both procedures use transactions and row locking to coordinate their operations.

### 3. Triggers

Implemented the trigger:

**`trg_inventory_no_negative_update`**

- Executes before an inventory update.
- Checks whether the new inventory quantity is negative.
- Raises a custom SQL error if the quantity is below zero.
- Helps enforce inventory data integrity.

### 4. Reporting Views

**`vw_inventory_status`**

Provides an overview of inventory across warehouses, including:

- Warehouse name.
- Product name and SKU.
- Product category.
- Available quantity.
- Reorder level.
- Stock status.
- Inventory cost value.

Stock status is classified into:

- `OUT OF STOCK`
- `LOW STOCK`
- `IN STOCK`

**`vw_sales_summary`**

Provides sales reporting information, including:

- Sales order ID.
- Order date.
- Customer name.
- Warehouse name.
- Total units sold.
- Total order revenue.

Only completed sales orders are included in this view.

### 5. Indexing and Query Optimization

Implemented indexes to improve query performance:

- `idx_products_category`
- `idx_products_supplier`
- `idx_sales_date_status`
- `idx_purchase_date_status`
- `idx_sales_items_product`
- `idx_movement_product_time`

Used the `EXPLAIN` statement to inspect query execution plans and understand index usage.

---

## Business Analysis and SQL Queries

The project includes business-oriented queries to extract meaningful insights from the database.

| No. | Business Question | SQL Concepts Used |
|---|---|---|
| 1 | Identify products below their reorder level. | Views, WHERE |
| 2 | Calculate total inventory value by warehouse. | SUM, GROUP BY |
| 3 | Analyze revenue generated by each product. | JOIN, SUM, GROUP BY |
| 4 | Find the top 3 products by revenue in each category. | CTE, DENSE_RANK |
| 5 | Calculate total purchase spending by supplier. | JOIN, SUM, GROUP BY |
| 6 | Generate a stock movement audit trail. | Multiple JOINs, ORDER BY |
| 7 | Identify products with no sales in completed orders. | LEFT JOIN, HAVING |

### Example: Products Below Reorder Level

```sql
SELECT *
FROM vw_inventory_status
WHERE stock_status IN ('LOW STOCK', 'OUT OF STOCK')
ORDER BY quantity_on_hand;
```

**Business Purpose:** Helps inventory managers identify products that require replenishment and reduce the risk of stockouts.

### Example: Total Inventory Value by Warehouse

```sql
SELECT
    warehouse_name,
    SUM(inventory_cost_value) AS total_inventory_value
FROM vw_inventory_status
GROUP BY warehouse_name
ORDER BY total_inventory_value DESC;
```

**Business Purpose:** Helps management understand how much capital is invested in inventory at each warehouse.

### Example: Revenue by Product

```sql
SELECT
    p.product_name,
    SUM(soi.quantity) AS units_sold,
    SUM(soi.quantity * soi.unit_price) AS revenue
FROM sales_orders so
JOIN sales_order_items soi
    ON so.sales_order_id = soi.sales_order_id
JOIN products p
    ON p.product_id = soi.product_id
WHERE so.status = 'COMPLETED'
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC;
```

**Business Purpose:** Identifies products contributing the most to sales revenue.

### Example: Top 3 Products by Revenue in Each Category

```sql
WITH product_revenue AS (
    SELECT
        c.category_name,
        p.product_id,
        p.product_name,
        SUM(soi.quantity * soi.unit_price) AS revenue
    FROM sales_orders so
    JOIN sales_order_items soi
        ON so.sales_order_id = soi.sales_order_id
    JOIN products p
        ON p.product_id = soi.product_id
    JOIN categories c
        ON c.category_id = p.category_id
    WHERE so.status = 'COMPLETED'
    GROUP BY
        c.category_name,
        p.product_id,
        p.product_name
),
ranked_products AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY category_name
            ORDER BY revenue DESC
        ) AS revenue_rank
    FROM product_revenue
)
SELECT *
FROM ranked_products
WHERE revenue_rank <= 3
ORDER BY category_name, revenue_rank;
```

**Business Purpose:** Helps management identify the highest revenue-generating products within each category.

---

## Sample Database Information

The project includes sample records to demonstrate the database functionality.

| Entity | Sample Records |
|---|---:|
| Suppliers | 4 |
| Categories | 4 |
| Warehouses | 3 |
| Products | 10 |
| Inventory | 20 |
| Purchase Orders | 3 |
| Purchase Order Items | 7 |
| Sales Orders | 5 |
| Sales Order Items | 9 |

The database includes sample purchase and sales orders with different statuses, allowing the implementation of inventory workflows and analytical queries.

---

## How to Run the Project

### Prerequisites

- MySQL Server 8.0 or later.
- MySQL Workbench or another MySQL client.

### Installation Steps

**Step 1: Clone the Repository**

```bash
git clone https://github.com/YOUR_USERNAME/inventory-management-system.git
```

**Step 2: Navigate to the Project Folder**

```bash
cd inventory-management-system
```

**Step 3: Open the SQL File**

Open the project SQL script in MySQL Workbench.

**Step 4: Execute the Script**

Run the SQL script to:

1. Create the database.
2. Create all 10 tables.
3. Insert sample data.
4. Create the trigger.
5. Create stored procedures.
6. Create reporting views.
7. Execute business analysis queries.
8. Create performance indexes.

**Step 5: Verify the Database**

```sql
USE inventory_management;

SHOW TABLES;

SELECT * FROM products;
SELECT * FROM inventory;
SELECT * FROM purchase_orders;
SELECT * FROM sales_orders;

SELECT * FROM vw_inventory_status;
SELECT * FROM vw_sales_summary;
```

---

## Business Value

This project demonstrates how SQL can be used to solve practical inventory management problems.

- **Better inventory visibility:** Monitor stock availability across multiple warehouses.
- **Reduced stockout risk:** Identify products that fall below reorder thresholds.
- **Automated operations:** Process purchase and sales orders through stored procedures.
- **Data integrity:** Apply constraints and triggers to prevent invalid inventory updates.
- **Improved reporting:** Generate inventory and sales summaries using views.
- **Auditability:** Maintain a record of stock movements.
- **Business insights:** Identify product revenue, supplier spending, and products without completed sales.

---

## Future Enhancements

The following improvements could extend the project:

1. Develop a Power BI dashboard for inventory and sales analysis.
2. Add customer and employee master tables.
3. Implement automated reorder recommendations.
4. Add scheduled inventory reports.
5. Create a dedicated audit and error-handling mechanism for stored procedures.
6. Introduce role-based access control for warehouse managers and administrators.
7. Add supplier performance analysis.
8. Implement automated alerts for low-stock products.


## Conclusion

The Inventory Management System demonstrates the practical application of MySQL and relational database management concepts in a real-world business scenario.

By combining database normalization, relational relationships, constraints, stored procedures, triggers, views, indexing, and analytical SQL queries, the project provides a structured approach to managing inventory operations across multiple warehouses.

It also demonstrates how database systems can support operational efficiency, data integrity, inventory monitoring, and data-driven business decisions.


