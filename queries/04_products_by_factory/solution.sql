```sql
/*
    Case Study 04: Products by Factory

    Business Question:
    Which products are produced by each factory, and how many products
    does each factory produce?

    Goal:
    Return each product with its factory and the total number of products
    produced by that factory.

    SQL Concepts:
    - Window function
    - COUNT() OVER
    - PARTITION BY
    - Product-level detail with factory-level summary
*/

SELECT
    factory,
    product_id,
    product_name,
    COUNT(*) OVER (
        PARTITION BY factory
    ) AS number_of_products_by_factory
FROM products
ORDER BY
    factory,
    product_name;
```
