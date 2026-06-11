```sql
/*
    Case Study 07: Customer Transaction Number

    Business Question:
    What is the transaction number for each customer transaction?

    Goal:
    Add a sequential transaction number for each customer based on
    the order date and transaction ID.

    SQL Concepts:
    - ROW_NUMBER()
    - Window function
    - PARTITION BY
    - ORDER BY
    - Customer-level sequencing
*/

SELECT
    customer_id,
    order_id,
    order_date,
    transaction_id,
    ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY order_date, transaction_id
    ) AS transaction_number
FROM orders
ORDER BY
    customer_id,
    transaction_number;
```
