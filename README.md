# Inventory Management System using MySQL

## Project overview
A relational inventory management database for a retail business. It tracks suppliers, products, warehouses, inventory, purchase orders, sales orders and stock movements.

## Business objectives
- Centralize inventory data across warehouses.
- Track stock availability and reorder thresholds.
- Record purchases and sales.
- Automate stock changes when orders are received or completed.
- Maintain an auditable stock movement history.
- Produce operational and management reports.

## Technology
- MySQL 8.0+
- MySQL Workbench
- SQL (DDL, DML, joins, CTEs, window functions)
- Stored procedures, triggers, views, indexes and transactions

## Database entities
- `suppliers`, `categories`, `warehouses`, `products`
- `inventory`
- `purchase_orders`, `purchase_order_items`
- `sales_orders`, `sales_order_items`
- `stock_movements`

## Implementation highlights
1. Relational schema with primary keys, foreign keys, unique constraints and CHECK constraints.
2. Composite key on inventory to represent product stock per warehouse.
3. Stored procedure `receive_purchase_order` adds received quantities to stock and logs movements in a transaction.
4. Stored procedure `complete_sales_order` validates stock, deducts quantities and logs movements in a transaction.
5. Trigger prevents an inventory update from creating negative stock.
6. Views provide inventory status and completed sales summaries.
7. Analytical queries identify low-stock products, inventory value, product revenue, category rankings and supplier purchase spend.
8. Indexes support common joins and date/status filtering; use `EXPLAIN` to inspect query plans.

## How to run
1. Install MySQL 8.0 or later and open MySQL Workbench.
2. Open `inventory_management.sql`.
3. Execute the script from top to bottom.
4. Refresh the Schemas panel and select `inventory_management`.
5. Run the reporting queries in section 6.
6. Test automation by running `CALL receive_purchase_order(3);` and `CALL complete_sales_order(4);` separately. Note: these change sample data, so rerun the script to reset the project.

## Suggested validation tests
- Query `vw_inventory_status` to identify low-stock products.
- Run `CALL receive_purchase_order(3);` and verify stock increased.
- Run `CALL complete_sales_order(4);` and verify stock decreased.
- Try completing a sales order with insufficient stock and confirm it is rejected.
- Inspect `stock_movements` to verify the audit trail.
- Run `EXPLAIN` on the revenue query and compare plans before and after adding relevant indexes.

## Important design note
This is a portfolio/demo system, not a production-ready inventory platform. For production, add stronger error handling and rollback handlers to stored procedures, concurrency-safe row locking for stock validation, authentication/authorization, automated tests, and a controlled process for order cancellation and returns.

## Resume description
**Inventory Management System | MySQL**
- Designed a normalized relational database to manage products, suppliers, warehouses, purchase orders and sales transactions.
- Implemented stored procedures and transactional workflows to automate stock receipt and sales fulfilment.
- Enforced data integrity using primary/foreign keys, CHECK constraints and triggers to prevent negative inventory.
- Developed SQL views and analytical queries for low-stock monitoring, inventory valuation, supplier spend and product revenue.
- Applied indexing and used EXPLAIN to inspect query execution plans.

Only claim features you have personally run and validated.
