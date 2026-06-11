# Explanation

## Query Purpose

This query identifies orders with a total value greater than $200.

The sales director also wants to know the total number of orders that meet this condition.

The final result shows each qualifying order and repeats the total count of qualifying orders beside each row.

---

# Step-by-Step Logic

## 1. Join orders to products

```sql id="3zdd4u"
FROM orders AS o
INNER JOIN products AS p
    ON o.product_id = p.product_id
```

The `orders` table contains the number of units purchased.

The `products` table contains the unit price.

To calculate order value, the query needs both tables.

The join connects each order transaction to its product details using `product_id`.

---

## 2. Calculate total value per order

```sql id="joxxoc"
WITH order_totals AS (
    SELECT
        o.order_id,
        SUM(o.units * p.unit_price) AS total_order_value
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
    GROUP BY
        o.order_id
)
```

This CTE calculates the total value of each order.

The calculation is:

```sql id="r3r1s8"
o.units * p.unit_price
```

This gives the sales value for one transaction line.

Then `SUM()` adds all transaction lines together for the same order.

This is necessary because one order can contain multiple products.

The result is one row per `order_id`.

---

## 3. Filter for orders over $200

```sql id="lwf6mb"
large_orders AS (
    SELECT
        order_id,
        total_order_value
    FROM order_totals
    WHERE total_order_value > 200
)
```

The second CTE keeps only orders where the total order value is greater than $200.

This separates the calculation step from the filtering step, which makes the query easier to read.

---

## 4. Count the number of qualifying orders

```sql id="i5h60g"
COUNT(*) OVER () AS number_of_orders_over_200
```

This window function counts all rows in the final `large_orders` result.

Because the `OVER ()` clause is empty, the count is calculated across the entire result set.

The count is repeated on every row.

This is useful because the stakeholder asked for both:

1. The list of orders over $200
2. The total number of orders over $200

Using `COUNT(*) OVER ()` allows both pieces of information to appear in one query result.

---

## 5. Round the total order value

```sql id="4n4ix9"
ROUND(total_order_value, 2) AS total_order_value
```

The total order value is rounded to two decimal places.

This makes the output cleaner and easier to read as a money-related value.

---

## 6. Sort the largest orders first

```sql id="8y7rp2"
ORDER BY
    total_order_value DESC,
    order_id;
```

The report is sorted from highest order value to lowest order value.

This makes the biggest orders appear at the top.

---

# Final Output

The query returns:

| Column                      | Meaning                                                |
| --------------------------- | ------------------------------------------------------ |
| `order_id`                  | Unique order identifier                                |
| `total_order_value`         | Total value of the order                               |
| `number_of_orders_over_200` | Count of all orders with total value greater than $200 |

---

# Why This Is a Good Analytics Query

This query is useful because it combines three common analytics steps:

1. Joining transaction data to reference data
2. Aggregating transaction lines into order-level totals
3. Filtering and counting qualifying records

In real business reporting, this pattern is very common.

It can be used for:

* Large order reports
* Revenue threshold analysis
* VIP customer detection
* Sales dashboards
* Order value segmentation

---

# Why Use CTEs?

CTEs make the logic easier to follow.

The first CTE calculates total order value.

The second CTE filters for large orders.

The final query displays the results and adds the total count.

This structure is clearer than putting all logic into one large nested query.

---

# Alternative Approach Without a Second CTE

The query can also be written with one CTE and a window function after filtering:

```sql id="r832g5"
WITH order_totals AS (
    SELECT
        o.order_id,
        SUM(o.units * p.unit_price) AS total_order_value
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
    GROUP BY
        o.order_id
)

SELECT
    order_id,
    ROUND(total_order_value, 2) AS total_order_value,
    COUNT(*) OVER () AS number_of_orders_over_200
FROM order_totals
WHERE total_order_value > 200
ORDER BY
    total_order_value DESC,
    order_id;
```

This version is shorter and also works well.

The main solution uses two CTEs because it makes the business logic very explicit.

---

# Important Note

The threshold is strictly greater than $200.

That means an order with a total value of exactly $200 would not be included.

If the stakeholder wanted to include orders equal to $200, the condition would be changed from:

```sql id="537leq"
WHERE total_order_value > 200
```

to:

```sql id="06onzg"
WHERE total_order_value >= 200
```
