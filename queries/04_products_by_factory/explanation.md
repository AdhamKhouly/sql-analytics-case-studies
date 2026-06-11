# Explanation

## Query Purpose

This query creates a report showing each factory, the products it produces, and the number of products produced by that factory.

The inventory management team needs both product-level detail and factory-level summary information.

A normal `GROUP BY` query would return one row per factory, but it would not easily show every product name beside the factory count.

That is why this solution uses a window function.

---

# Step-by-Step Logic

## 1. Select factory and product details

```sql
SELECT
    factory,
    product_id,
    product_name
```

The query starts by selecting the fields needed for the report.

Each row represents one product.

---

## 2. Count products within each factory

```sql
COUNT(*) OVER (
    PARTITION BY factory
) AS number_of_products_by_factory
```

This is the main part of the query.

`COUNT(*)` counts rows.

`OVER (...)` turns the count into a window function.

`PARTITION BY factory` tells SQL to calculate the count separately for each factory.

This means every product row keeps its detail, while also showing the total number of products made by that product's factory.

For example, if Factory A produces 3 products, each of those 3 product rows will show:

```text
number_of_products_by_factory = 3
```

---

## 3. Sort the report

```sql
ORDER BY
    factory,
    product_name;
```

The output is sorted first by factory, then by product name.

This makes the report easier to read because products from the same factory appear together.

---

# Final Output

The query returns:

| Column                          | Meaning                                               |
| ------------------------------- | ----------------------------------------------------- |
| `factory`                       | Factory responsible for producing the product         |
| `product_id`                    | Unique product identifier                             |
| `product_name`                  | Product name                                          |
| `number_of_products_by_factory` | Total number of products produced by the same factory |

---

# Why This Is a Good Analytics Query

This query is useful because it combines detailed and summarized information in one result.

In real analytics work, stakeholders often want to see both:

1. The individual records
2. The group-level totals

A window function is ideal for this because it avoids collapsing the data into one row per group.

This report can help the business answer questions such as:

* Which factories produce the most products?
* Which factories have fewer products?
* Which products belong to each factory?
* Is product production concentrated in only a few factories?

---

# Why Not Just Use `GROUP BY`?

A `GROUP BY` query can count products by factory:

```sql
SELECT
    factory,
    COUNT(*) AS number_of_products
FROM products
GROUP BY factory;
```

However, this only returns one row per factory.

It does not include each product name.

The stakeholder asked for the factories, the names of the products they produce, and the number of products they produce.

That means we need product-level rows plus factory-level counts.

The window function version is better for that requirement.

---

# Alternative Approach Using a CTE

The same result can also be created by first counting products by factory in a CTE, then joining the count back to the product table.

```sql
WITH product_counts AS (
    SELECT
        factory,
        COUNT(*) AS number_of_products_by_factory
    FROM products
    GROUP BY factory
)

SELECT
    p.factory,
    p.product_id,
    p.product_name,
    pc.number_of_products_by_factory
FROM products AS p
JOIN product_counts AS pc
    ON p.factory = pc.factory
ORDER BY
    p.factory,
    p.product_name;
```

This approach also works, but the window function solution is shorter and cleaner for this case.
