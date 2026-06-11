```sql
/*
    Case Study 01: Data Quality Check - Missing Products

    Business Question:
    Which products exist in one table but not the other?

    Goal:
    Compare the products and orders tables to identify product IDs
    that are missing from either side of the relationship.

    SQL Concepts:
    - FULL JOIN
    - NULL filtering
    - CASE expression
    - Data quality validation
*/

SELECT DISTINCT
    p.product_id AS product_id_in_products,
    p.product_name,
    o.product_id AS product_id_in_orders,
    CASE
        WHEN p.product_id IS NULL THEN 'Product appears in orders but is missing from products'
        WHEN o.product_id IS NULL THEN 'Product exists in products but has no matching order'
    END AS issue_type
FROM products AS p
FULL JOIN orders AS o
    ON p.product_id = o.product_id
WHERE p.product_id IS NULL
   OR o.product_id IS NULL
ORDER BY
    issue_type,
    product_id_in_products,
    product_id_in_orders;
```
