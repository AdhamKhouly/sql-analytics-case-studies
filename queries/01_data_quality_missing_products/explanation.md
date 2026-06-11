# Explanation

## Query Purpose

This query checks for mismatches between the `products` and `orders` tables.

The `products` table acts like a product reference table. It stores details such as product name, price, and factory.

The `orders` table stores transaction activity. It shows which products were purchased.

For reporting to work correctly, product IDs in the `orders` table should match product IDs in the `products` table.

This query identifies cases where that relationship breaks.

---

# Step-by-Step Logic

## 1. Start from the `products` table

```sql
FROM products AS p
```

The query starts with the product reference table and gives it the alias `p`.

---

## 2. Use a `FULL JOIN` with the `orders` table

```sql
FULL JOIN orders AS o
    ON p.product_id = o.product_id
```

A `FULL JOIN` keeps all records from both tables.

This is important because the goal is to find mismatches in both directions:

1. Products that exist in `products` but not in `orders`
2. Products that appear in `orders` but not in `products`

A `LEFT JOIN` would only find products from the `products` table with no matching order.

A `RIGHT JOIN` would only find products from the `orders` table with no matching product record.

A `FULL JOIN` captures both cases.

---

## 3. Filter for missing matches

```sql
WHERE p.product_id IS NULL
   OR o.product_id IS NULL
```

This condition keeps only rows where one side of the join is missing.

If `p.product_id IS NULL`, that means the product appears in the `orders` table but does not exist in the `products` table.

If `o.product_id IS NULL`, that means the product exists in the `products` table but does not appear in the `orders` table.

---

## 4. Add a readable issue label

```sql
CASE
    WHEN p.product_id IS NULL THEN 'Product appears in orders but is missing from products'
    WHEN o.product_id IS NULL THEN 'Product exists in products but has no matching order'
END AS issue_type
```

The `CASE` statement turns the technical mismatch into a business-readable label.

This makes the output easier for non-technical stakeholders to understand.

---

## 5. Use `DISTINCT`

```sql
SELECT DISTINCT
```

The `orders` table can contain multiple transactions for the same product.

Without `DISTINCT`, the same product mismatch could appear more than once.

Using `DISTINCT` keeps the output clean and avoids duplicate mismatch records.

---

# Final Output

The query returns:

| Column                   | Meaning                                |
| ------------------------ | -------------------------------------- |
| `product_id_in_products` | Product ID from the `products` table   |
| `product_name`           | Product name from the `products` table |
| `product_id_in_orders`   | Product ID from the `orders` table     |
| `issue_type`             | Explanation of the mismatch            |

---

# Why This Is a Good Data Quality Query

This query is useful because it checks whether two related tables are aligned.

In real analytics work, this type of issue can cause:

* Missing product names in reports
* Incorrect revenue calculations
* Broken joins in dashboards
* Incomplete order analysis
* Confusion between product and sales teams

By identifying mismatched product IDs, the business can fix the underlying data issue before it affects reporting.

---

# Alternative Approach

If the business only wanted products that exist in `products` but have never been ordered, a `LEFT JOIN` would be enough:

```sql
SELECT DISTINCT
    p.product_id,
    p.product_name
FROM products AS p
LEFT JOIN orders AS o
    ON p.product_id = o.product_id
WHERE o.product_id IS NULL;
```

However, this would not find products that appear in `orders` but are missing from `products`.

That is why the main solution uses a `FULL JOIN`.
