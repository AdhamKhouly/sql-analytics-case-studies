# Explanation

## Query Purpose

This query compares each product's unit price against the overall average unit price.

The product team wants to review prices and identify how far each product is above or below the average.

The final result shows every product, its price, the average product price, and the difference between the two.

---

# Step-by-Step Logic

## 1. Select the product details

```sql
SELECT
    product_id,
    product_name,
    unit_price
```

The query starts by selecting the product fields needed for the report.

These columns identify each product and show its current unit price.

---

## 2. Calculate the average unit price

```sql
ROUND(AVG(unit_price) OVER (), 2) AS average_unit_price
```

This calculates the average unit price across all products.

The `AVG()` function calculates the average.

The `OVER ()` clause makes it a window function.

Because the parentheses are empty, the average is calculated across the entire table.

That means every product row keeps its detail, while also showing the overall average price.

The `ROUND(..., 2)` function rounds the result to two decimal places.

---

## 3. Calculate the price deviation from average

```sql
ROUND(unit_price - AVG(unit_price) OVER (), 2) AS price_deviation_from_average
```

This subtracts the average unit price from each product's unit price.

The result tells us how far each product is from the average.

If the value is positive, the product is priced above average.

If the value is negative, the product is priced below average.

If the value is zero, the product is exactly equal to the average price.

---

## 4. Sort products from most expensive to least expensive

```sql
ORDER BY unit_price DESC;
```

The results are sorted by `unit_price` in descending order.

This places the most expensive products at the top of the report.

---

# Final Output

The query returns:

| Column                         | Meaning                                                |
| ------------------------------ | ------------------------------------------------------ |
| `product_id`                   | Unique product identifier                              |
| `product_name`                 | Product name                                           |
| `unit_price`                   | Product's current unit price                           |
| `average_unit_price`           | Average unit price across all products                 |
| `price_deviation_from_average` | Difference between the product price and average price |

---

# How to Interpret the Results

Example interpretation:

| Product   | Unit Price | Average Unit Price | Deviation |
| --------- | ---------: | -----------------: | --------: |
| Product A |       2.00 |               1.50 |      0.50 |
| Product B |       1.00 |               1.50 |     -0.50 |

Product A is $0.50 above the average.

Product B is $0.50 below the average.

This helps the product team quickly identify pricing outliers.

---

# Why This Is a Good Analytics Query

This query is useful because it combines row-level product detail with an overall benchmark.

In real business analytics work, this type of comparison is common.

It can support:

* Pricing reviews
* Product strategy
* Margin analysis
* Discount planning
* Product tiering
* Outlier detection

---

# Why a Window Function Is Useful Here

This problem can also be solved with a subquery.

However, using a window function is cleaner because it allows the query to keep every product row while calculating the overall average in the same result set.

The window function version is readable, reusable, and easy to extend.

For example, the same pattern could later be adjusted to compare each product to the average price within its factory.

---

# Alternative Approach Using a Subquery

```sql
SELECT
    product_id,
    product_name,
    unit_price,
    ROUND((SELECT AVG(unit_price) FROM products), 2) AS average_unit_price,
    ROUND(unit_price - (SELECT AVG(unit_price) FROM products), 2) AS price_deviation_from_average
FROM products
ORDER BY unit_price DESC;
```

This version also works, but it repeats the average calculation.

The main solution uses a window function because it is more elegant and easier to expand.
