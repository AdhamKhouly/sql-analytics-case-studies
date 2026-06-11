# Explanation

## Query Purpose

This query identifies product pairs that are close in price.

The marketing team wants to know which products are within $0.25 of each other. To answer that, the query compares each product against the other products in the same `products` table.

Because the comparison happens within the same table, this query uses a self join.

---

# Step-by-Step Logic

## 1. Start from the `products` table twice

```sql
FROM products AS p1
INNER JOIN products AS p2
```

The query uses the `products` table two times.

The first copy is given the alias `p1`.

The second copy is given the alias `p2`.

This allows each product to be compared against another product.

---

## 2. Prevent duplicate and reversed pairs

```sql
ON p1.product_id < p2.product_id
```

This condition is very important.

It prevents the query from returning the same pair twice.

For example, without this condition, the query could return both:

```text
Chocolate Bar | Gummy Bears
Gummy Bears  | Chocolate Bar
```

Those are the same pair, just reversed.

Using `p1.product_id < p2.product_id` also prevents a product from being compared with itself.

For example, it avoids:

```text
Chocolate Bar | Chocolate Bar
```

This keeps the output clean and meaningful.

---

## 3. Calculate the price difference

```sql
ABS(p1.unit_price - p2.unit_price) AS price_difference
```

The query subtracts one product price from the other.

The `ABS()` function returns the absolute value, so the difference is always positive.

For example:

```text
1.25 - 1.10 = 0.15
1.10 - 1.25 = -0.15
ABS(-0.15) = 0.15
```

This makes the comparison easier because the order of the products does not matter.

---

## 4. Keep only products within $0.25

```sql
WHERE ABS(p1.unit_price - p2.unit_price) <= 0.25
```

This filters the results to only show product pairs where the unit price difference is less than or equal to $0.25.

That means both of these examples would qualify:

```text
Difference = 0.10
Difference = 0.25
```

But this would not qualify:

```text
Difference = 0.30
```

---

## 5. Sort the output

```sql
ORDER BY
    price_difference,
    product_1_name,
    product_2_name;
```

The query sorts the results by the smallest price difference first.

This makes the most similar product pairs appear at the top.

---

# Final Output

The query returns:

| Column             | Meaning                                 |
| ------------------ | --------------------------------------- |
| `product_1_name`   | Name of the first product               |
| `product_2_name`   | Name of the second product              |
| `product_1_price`  | Unit price of the first product         |
| `product_2_price`  | Unit price of the second product        |
| `price_difference` | Absolute difference between both prices |

---

# Why This Is a Good Analytics Query

This query is useful because it turns a product pricing table into a comparison analysis.

In real analytics work, this can support:

* Pricing reviews
* Competitive product analysis
* Product bundling
* Discount strategy
* Product category analysis

It also demonstrates a strong SQL pattern: using a self join to compare rows within the same table.

---

# Alternative Approach

The same logic can also be written using a `CROSS JOIN`:

```sql
SELECT
    p1.product_name AS product_1_name,
    p2.product_name AS product_2_name,
    p1.unit_price AS product_1_price,
    p2.unit_price AS product_2_price,
    ABS(p1.unit_price - p2.unit_price) AS price_difference
FROM products AS p1
CROSS JOIN products AS p2
WHERE p1.product_id < p2.product_id
  AND ABS(p1.unit_price - p2.unit_price) <= 0.25
ORDER BY
    price_difference,
    product_1_name,
    product_2_name;
```

This works because a `CROSS JOIN` creates every possible product combination, and the `WHERE` clause filters it down to unique valid pairs.

However, the main solution uses an `INNER JOIN` because the pair-matching condition is placed directly in the join logic.
