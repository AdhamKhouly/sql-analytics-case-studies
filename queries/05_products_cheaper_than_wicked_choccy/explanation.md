# Explanation

## Query Purpose

This query identifies products that are cheaper than every product currently produced by Wicked Choccy's.

The business wants to know whether Wicked Choccy's could potentially help produce lower-priced products going forward.

To answer that, the query compares each non-Wicked Choccy's product against the lowest unit price from Wicked Choccy's.

If a product is cheaper than the lowest Wicked Choccy's product, then it is cheaper than all Wicked Choccy's products.

---

# Step-by-Step Logic

## 1. Create the Wicked Choccy's price threshold

```sql id="ukth23"
WITH wicked_choccy_price_threshold AS (
    SELECT
        MIN(unit_price) AS lowest_wicked_choccy_price
    FROM products
    WHERE factory LIKE 'Wicked Choccy%'
)
```

This CTE finds the lowest unit price among products produced by Wicked Choccy's.

The stakeholder asked for products with a price less than all Wicked Choccy's products.

That condition can be simplified as:

```text id="x2gkt7"
Product price < lowest Wicked Choccy's product price
```

So instead of comparing each product against every Wicked Choccy's product, the query finds the minimum Wicked Choccy's price once and uses it as the threshold.

---

## 2. Select products from the main products table

```sql id="8p1ptk"
SELECT
    p.product_id,
    p.product_name,
    p.factory AS current_factory,
    p.unit_price,
    w.lowest_wicked_choccy_price
FROM products AS p
```

This part returns the product details needed for the report.

The `factory` column is renamed to `current_factory` so the output is clearer for business users.

---

## 3. Attach the threshold to every product row

```sql id="ro5lyq"
CROSS JOIN wicked_choccy_price_threshold AS w
```

The CTE returns one value: the lowest Wicked Choccy's unit price.

A `CROSS JOIN` is used to attach that single threshold value to every product row.

This makes it easy to compare each product's unit price against the Wicked Choccy's threshold.

---

## 4. Exclude Wicked Choccy's own products

```sql id="ddjn8l"
WHERE p.factory NOT LIKE 'Wicked Choccy%'
```

The goal is to identify other products that Wicked Choccy's may help produce.

So the query excludes products that are already produced by Wicked Choccy's.

---

## 5. Keep only products cheaper than all Wicked Choccy's products

```sql id="zaa3dm"
AND p.unit_price < w.lowest_wicked_choccy_price
```

This condition returns only products whose unit price is below the lowest Wicked Choccy's price.

Because the product is cheaper than the minimum Wicked Choccy's price, it is automatically cheaper than every Wicked Choccy's product.

---

## 6. Sort the results

```sql id="o1r3p2"
ORDER BY
    p.unit_price,
    p.product_name;
```

The output is sorted from lowest price to highest price.

This helps the operations team quickly see the cheapest products first.

---

# Final Output

The query returns:

| Column                       | Meaning                                          |
| ---------------------------- | ------------------------------------------------ |
| `product_id`                 | Unique product identifier                        |
| `product_name`               | Product name                                     |
| `current_factory`            | Factory currently producing the product          |
| `unit_price`                 | Product's unit price                             |
| `lowest_wicked_choccy_price` | Lowest unit price among Wicked Choccy's products |

---

# Why This Is a Good Analytics Query

This query is useful because it translates a business phrase into SQL logic.

The stakeholder says:

```text id="904k8e"
less than the unit price of all products from Wicked Choccy's
```

In SQL terms, that means:

```text id="jmyf0m"
less than the minimum Wicked Choccy's unit price
```

That is a strong example of simplifying business logic before writing the query.

This query can support:

* Operations planning
* Factory utilization analysis
* Product transfer discussions
* Cost-based production review
* Factory workload decisions

---

# Alternative Approach Using `ALL`

The same logic can also be written using the `ALL` operator:

```sql id="f360bs"
SELECT
    product_id,
    product_name,
    factory AS current_factory,
    unit_price
FROM products
WHERE factory NOT LIKE 'Wicked Choccy%'
  AND unit_price < ALL (
      SELECT unit_price
      FROM products
      WHERE factory LIKE 'Wicked Choccy%'
  )
ORDER BY
    unit_price,
    product_name;
```

This version directly matches the stakeholder wording.

It asks SQL to return products where the unit price is less than all unit prices returned by the subquery.

However, the main solution uses a CTE with `MIN()` because it is easier to read, easier to explain, and clearer for portfolio presentation.

---

# Edge Case Note

If there are no products from Wicked Choccy's in the table, the CTE will return `NULL`.

In that case, the comparison:

```sql id="th1eo5"
p.unit_price < w.lowest_wicked_choccy_price
```

will not return any rows.

That behavior is acceptable for this analysis because there would be no Wicked Choccy's benchmark to compare against.
