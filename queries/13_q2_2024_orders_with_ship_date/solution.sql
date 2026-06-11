```sql
/*
    Case Study 13: Q2 2024 Orders With Ship Date

    Business Question:
    Which orders were placed in Q2 2024, and what would their ship date be
    if shipping happens two days after the order date?

    Goal:
    Filter orders to Q2 2024 and add a calculated ship_date column.

    SQL Concepts:
    - Date filtering
    - Date arithmetic
    - INTERVAL
    - Calculated columns
    - Exclusive upper-bound filtering
*/

SELECT
    order_id,
    transaction_id,
    customer_id,
    product_id,
    order_date,
    units,
    order_date + INTERVAL '2 days' AS ship_date
FROM orders
WHERE order_date >= DATE '2024-04-01'
  AND order_date < DATE '2024-07-01'
ORDER BY
    order_date,
    order_id,
    transaction_id;
```
