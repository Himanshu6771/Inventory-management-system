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

