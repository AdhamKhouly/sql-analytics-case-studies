```sql
/*
    Case Study 03: Price Deviation From Average

    Business Question:
    How does each product's unit price compare to the average unit price?

    Goal:
    Return a list of products from most expensive to least expensive,
    along with the average unit price and each product's deviation
    from that average.

    SQL Concepts:
    - AVG() window function
    - Derived columns
    - Price comparison
    - Sorting
*/

SELECT
    product_id,
    product_name,
    unit_price,
    ROUND(AVG(unit_price) OVER (), 2) AS average_unit_price,
    ROUND(unit_price - AVG(unit_price) OVER (), 2) AS price_deviation_from_average
FROM products
ORDER BY unit_price DESC;
```
