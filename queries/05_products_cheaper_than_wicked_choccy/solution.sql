```sql id="8cqoj3"
/*
    Case Study 05: Products Cheaper Than Wicked Choccy's

    Business Question:
    Which products have a unit price lower than every product
    currently produced by Wicked Choccy's?

    Goal:
    Identify products that are cheaper than the lowest-priced product
    produced by Wicked Choccy's, while also showing the factory that
    currently produces each product.

    SQL Concepts:
    - CTE
    - MIN()
    - Comparison filtering
    - LIKE
    - Business rule translation
*/

WITH wicked_choccy_price_threshold AS (
    SELECT
        MIN(unit_price) AS lowest_wicked_choccy_price
    FROM products
    WHERE factory LIKE 'Wicked Choccy%'
)

SELECT
    p.product_id,
    p.product_name,
    p.factory AS current_factory,
    p.unit_price,
    w.lowest_wicked_choccy_price
FROM products AS p
CROSS JOIN wicked_choccy_price_threshold AS w
WHERE p.factory NOT LIKE 'Wicked Choccy%'
  AND p.unit_price < w.lowest_wicked_choccy_price
ORDER BY
    p.unit_price,
    p.product_name;
```
