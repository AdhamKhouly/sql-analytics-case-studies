# Explanation

## Query Purpose

This query shows how each customer's order quantity changes over time.

The stakeholder wants to compare each customer order with that customer's previous order.

The final report shows the current order units, the previous order units, and the difference between them.

---

# Important Business Logic

The `orders` table is transaction-level.

That means one order can contain multiple product rows.

For example:

| order_id | product_id | units |
| -------- | ---------- | ----: |
| 1001     | 1          |     5 |
| 1001     | 2          |     3 |

If we compare rows directly, we would compare product transactions instead of full orders.

To avoid that, the query first summarizes units at the order level.

For the example above, order `1001` would become:

| order_id | order_units |
| -------- | ----------: |
| 1001     |           8 |

This makes the order-to-order comparison more accurate.

---

# Step-by-Step Logic

## 1. Create order-level totals

```sql id="jhdiz7"
WITH order_units AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        SUM(units) AS order_units
    FROM orders
    GROUP BY
        customer_id,
        order_id,
        order_date
)
```

The first CTE groups the transaction-level data into one row per order.

`SUM(units)` calculates the total number of units in each order.

The query groups by:

* `customer_id`
* `order_id`
* `order_date`

This keeps the order tied to the correct customer and date.

---

## 2. Use `LAG()` to get the previous order units

```sql id="oj6bo1"
LAG(order_units) OVER (
    PARTITION BY customer_id
    ORDER BY order_date, order_id
) AS previous_order_units
```

`LAG()` looks at a previous row in the ordered result.

Here, it retrieves the previous order's unit total for the same customer.

`PARTITION BY customer_id` means each customer has their own order history.

`ORDER BY order_date, order_id` tells SQL how to arrange the orders chronologically.

The `order_id` is included as a secondary sort field in case a customer has more than one order on the same date.

---

## 3. Store customer order history in a second CTE

```sql id="yi0gct"
customer_order_history AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        order_units,
        LAG(order_units) OVER (
            PARTITION BY customer_id
            ORDER BY order_date, order_id
        ) AS previous_order_units
    FROM order_units
)
```

The second CTE adds the previous order value beside each current order.

This makes the final calculation easier to read.

---

## 4. Calculate the change in units

```sql id="qebvp6"
order_units - previous_order_units AS change_in_units
```

This subtracts the previous order units from the current order units.

If the result is positive, the customer ordered more units than before.

If the result is negative, the customer ordered fewer units than before.

If the result is zero, the customer ordered the same number of units as the previous order.

If the result is `NULL`, it means this is the customer's first order, so there is no previous order to compare against.

---

## 5. Sort the final result

```sql id="v31k72"
ORDER BY
    customer_id,
    order_date,
    order_id;
```

The output is sorted by customer and order date.

This makes it easy to read each customer's order history in sequence.

---

# Final Output

The query returns:

| Column                 | Meaning                                                         |
| ---------------------- | --------------------------------------------------------------- |
| `customer_id`          | Customer identifier                                             |
| `order_id`             | Order identifier                                                |
| `order_date`           | Date of the order                                               |
| `order_units`          | Total units in the current order                                |
| `previous_order_units` | Total units in the customer's previous order                    |
| `change_in_units`      | Difference between current order units and previous order units |

---

# How to Interpret the Results

Example:

| customer_id | order_id | order_units | previous_order_units | change_in_units |
| ----------- | -------: | ----------: | -------------------: | --------------: |
| C001        |     1001 |           8 |                 NULL |            NULL |
| C001        |     1004 |           6 |                    8 |              -2 |
| C001        |     1008 |          10 |                    6 |               4 |

Interpretation:

* Order `1001` is the customer's first order, so there is no previous order.
* Order `1004` had 2 fewer units than the previous order.
* Order `1008` had 4 more units than the previous order.

---

# Why This Is a Good Analytics Query

This query is useful because it turns raw order data into customer behavior insight.

It helps the business understand whether customers are increasing, decreasing, or maintaining their order volume over time.

This pattern can support:

* Customer retention analysis
* Repeat purchase behavior
* Growth or decline detection
* Account management reporting
* Customer segmentation
* Churn risk investigation

---

# Why `LAG()` Is Useful Here

`LAG()` is designed for comparing a row with a previous row.

Without `LAG()`, comparing each order to the previous order would require a more complicated self join.

The window function solution is cleaner, easier to read, and better for time-based customer analysis.

---

# Alternative Version Without Order-Level Aggregation

If each row in the `orders` table already represented one complete order, the query could be simpler:

```sql id="baeuq9"
SELECT
    order_id,
    customer_id,
    order_date,
    units,
    LAG(units) OVER (
        PARTITION BY customer_id
        ORDER BY order_date
    ) AS previous_units,
    units - LAG(units) OVER (
        PARTITION BY customer_id
        ORDER BY order_date
    ) AS change_in_units
FROM orders
ORDER BY
    customer_id,
    order_date;
```

However, for this project, the safer solution first aggregates units at the order level because the `orders` table contains transaction-level records.

---

# Important Note

The first order for each customer will have `NULL` for both:

* `previous_order_units`
* `change_in_units`

This is expected because there is no earlier order to compare against.
