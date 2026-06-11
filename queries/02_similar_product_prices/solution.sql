```sql
/*
    Case Study 02: Similar Product Prices

    Business Question:
    Which products are within $0.25 of each other in unit price?

    Goal:
    Compare every product against every other product and return
    unique product pairs where the price difference is less than
    or equal to $0.25.

    SQL Concepts:
    - Self join
    - Table aliases
    - ABS() function
    - Pairwise comparison
    - Duplicate-pair prevention
*/

SELECT
    p1.product_name AS product_1_name,
    p2.product_name AS product_2_name,
    p1.unit_price AS product_1_price,
    p2.unit_price AS product_2_price,
    ABS(p1.unit_price - p2.unit_price) AS price_difference
FROM products AS p1
INNER JOIN products AS p2
    ON p1.product_id < p2.product_id
WHERE ABS(p1.unit_price - p2.unit_price) <= 0.25
ORDER BY
    price_difference,
    product_1_name,
    product_2_name;
```
