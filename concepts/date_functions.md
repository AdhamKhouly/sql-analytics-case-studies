# Date Functions

## Why Date Functions Matter

Date functions are used to filter, transform, and analyze time-based data.

In analytics work, dates are important because many business questions depend on time periods.

Examples:

* Which orders happened in Q2 2024?
* What is the ship date if shipping happens two days after the order date?
* What were total sales by month?
* How did sales change over time?
* What is the moving average of monthly sales?

In this project, date logic is used for quarterly filtering, calculated dates, customer order sequencing, and monthly sales reporting.

---

# Date Filtering

## Recommended Pattern

A strong way to filter dates is to use an inclusive start date and an exclusive end date.

Example:

```sql
WHERE order_date >= DATE '2024-04-01'
  AND order_date < DATE '2024-07-01'
```

This returns all orders from Q2 2024.

Q2 2024 includes:

```text
April 1, 2024 through June 30, 2024
```

The condition means:

* Include orders on or after April 1, 2024
* Exclude orders on or after July 1, 2024

---

# Why Use an Exclusive Upper Bound?

The exclusive upper bound pattern is usually safer than using `BETWEEN`.

Less ideal:

```sql
WHERE order_date BETWEEN DATE '2024-04-01' AND DATE '2024-06-30'
```

Better:

```sql
WHERE order_date >= DATE '2024-04-01'
  AND order_date < DATE '2024-07-01'
```

The second version works better when `order_date` is a timestamp.

For example, if an order date is:

```text
2024-06-30 18:45:00
```

then this condition still includes it:

```sql
order_date < DATE '2024-07-01'
```

This is why the exclusive upper bound pattern is commonly used in production-style SQL.

---

# Filtering Q2 2024 Orders

Q2 2024 includes April, May, and June.

```sql
SELECT
    order_id,
    transaction_id,
    customer_id,
    product_id,
    order_date,
    units
FROM orders
WHERE order_date >= DATE '2024-04-01'
  AND order_date < DATE '2024-07-01'
ORDER BY
    order_date,
    order_id,
    transaction_id;
```

This returns all orders from the second quarter of 2024.

---

# Adding Days to a Date

PostgreSQL uses `INTERVAL` for date arithmetic.

Example:

```sql
order_date + INTERVAL '2 days' AS ship_date
```

This creates a calculated date two days after the order date.

Example output:

| order_date | ship_date  |
| ---------- | ---------- |
| 2024-04-01 | 2024-04-03 |
| 2024-06-29 | 2024-07-01 |

This is useful when stakeholders ask for estimated shipping dates, due dates, follow-up dates, or other rule-based dates.

---

# Keeping the Result as a Date

In PostgreSQL, adding an interval to a date may return a timestamp.

Example:

```sql
order_date + INTERVAL '2 days' AS ship_date
```

If the output should stay as a date without a time component, cast it back to a date:

```sql
(order_date + INTERVAL '2 days')::date AS ship_date
```

This is useful for cleaner reporting output.

---

# Extracting Date Parts

`EXTRACT()` is used to pull a specific part from a date.

## Extract Month

```sql
EXTRACT(MONTH FROM order_date) AS month_number
```

Example:

| order_date | month_number |
| ---------- | -----------: |
| 2024-01-15 |            1 |
| 2024-06-10 |            6 |
| 2024-12-03 |           12 |

The month number is useful for sorting reports chronologically.

---

## Extract Year

```sql
EXTRACT(YEAR FROM order_date) AS sales_year
```

Example:

| order_date | sales_year |
| ---------- | ---------: |
| 2023-11-20 |       2023 |
| 2024-02-10 |       2024 |
| 2025-07-01 |       2025 |

The year is important when the dataset contains more than one year of data.

---

## Extract Quarter

```sql
EXTRACT(QUARTER FROM order_date) AS sales_quarter
```

Example:

| order_date | sales_quarter |
| ---------- | ------------: |
| 2024-01-15 |             1 |
| 2024-04-20 |             2 |
| 2024-09-10 |             3 |
| 2024-12-05 |             4 |

This can be useful for quarterly reporting.

---

# Filtering With `EXTRACT()`

Another way to filter for Q2 2024 is:

```sql
WHERE EXTRACT(QUARTER FROM order_date) = 2
  AND EXTRACT(YEAR FROM order_date) = 2024
```

This works and directly matches the phrase “Q2 2024.”

However, for production-style SQL, a date range is usually better:

```sql
WHERE order_date >= DATE '2024-04-01'
  AND order_date < DATE '2024-07-01'
```

The date range approach is clearer, safer for timestamps, and often more efficient.

---

# Creating Month Names

`TO_CHAR()` is used to format dates as text.

Example:

```sql
TO_CHAR(order_date, 'FMMonth') AS month_name
```

This returns the readable month name.

Example:

| order_date | month_name |
| ---------- | ---------- |
| 2024-01-15 | January    |
| 2024-06-10 | June       |
| 2024-12-03 | December   |

The `FM` prefix removes extra padding spaces that PostgreSQL may add to month names.

Without `FM`, PostgreSQL may return padded month names like:

```text
January  
February 
March    
```

Using `FMMonth` keeps the output cleaner.

---

# Grouping by Month

If the dataset contains only one year, grouping by month number may be enough.

```sql
SELECT
    EXTRACT(MONTH FROM order_date) AS month_number,
    TO_CHAR(order_date, 'FMMonth') AS month_name,
    SUM(units) AS total_units
FROM orders
GROUP BY
    EXTRACT(MONTH FROM order_date),
    TO_CHAR(order_date, 'FMMonth')
ORDER BY
    month_number;
```

This creates one row per month.

---

# Multi-Year Safe Grouping

If the dataset contains multiple years, include the year.

```sql
SELECT
    EXTRACT(YEAR FROM order_date) AS sales_year,
    EXTRACT(MONTH FROM order_date) AS month_number,
    TO_CHAR(order_date, 'FMMonth') AS month_name,
    SUM(units) AS total_units
FROM orders
GROUP BY
    EXTRACT(YEAR FROM order_date),
    EXTRACT(MONTH FROM order_date),
    TO_CHAR(order_date, 'FMMonth')
ORDER BY
    sales_year,
    month_number;
```

This prevents months from different years from being combined.

For example, without the year, January 2023 and January 2024 would be grouped together.

That is usually wrong for sales reporting.

---

# Best Production Pattern: `DATE_TRUNC()`

`DATE_TRUNC()` is often the best way to group dates by month.

Example:

```sql
DATE_TRUNC('month', order_date)::date AS sales_month
```

This returns the first day of the month.

Example:

| order_date | sales_month |
| ---------- | ----------- |
| 2024-01-15 | 2024-01-01  |
| 2024-01-28 | 2024-01-01  |
| 2024-02-10 | 2024-02-01  |

Then you can group by `sales_month`.

```sql
SELECT
    DATE_TRUNC('month', order_date)::date AS sales_month,
    SUM(units) AS total_units
FROM orders
GROUP BY
    DATE_TRUNC('month', order_date)::date
ORDER BY
    sales_month;
```

This approach is clean because `sales_month` is still a real date.

It also works naturally across multiple years.

---

# Project Example: Q2 Orders With Ship Date

```sql
SELECT
    order_id,
    transaction_id,
    customer_id,
    product_id,
    order_date,
    units,
    (order_date + INTERVAL '2 days')::date AS ship_date
FROM orders
WHERE order_date >= DATE '2024-04-01'
  AND order_date < DATE '2024-07-01'
ORDER BY
    order_date,
    order_id,
    transaction_id;
```

This query:

1. Filters orders to Q2 2024
2. Adds a ship date two days after the order date
3. Sorts the output chronologically

---

# Project Example: Monthly Sales

```sql
SELECT
    EXTRACT(MONTH FROM o.order_date) AS month_number,
    TO_CHAR(o.order_date, 'FMMonth') AS month_name,
    SUM(o.units * p.unit_price) AS monthly_sales
FROM orders AS o
INNER JOIN products AS p
    ON o.product_id = p.product_id
GROUP BY
    EXTRACT(MONTH FROM o.order_date),
    TO_CHAR(o.order_date, 'FMMonth')
ORDER BY
    month_number;
```

This query summarizes sales by month.

It uses:

* `EXTRACT()` to get the month number
* `TO_CHAR()` to create a readable month name
* `SUM()` to calculate monthly sales

---

# Project Example: Multi-Year Monthly Sales

```sql
SELECT
    DATE_TRUNC('month', o.order_date)::date AS sales_month,
    TO_CHAR(DATE_TRUNC('month', o.order_date), 'FMMonth') AS month_name,
    SUM(o.units * p.unit_price) AS monthly_sales
FROM orders AS o
INNER JOIN products AS p
    ON o.product_id = p.product_id
GROUP BY
    DATE_TRUNC('month', o.order_date)::date,
    TO_CHAR(DATE_TRUNC('month', o.order_date), 'FMMonth')
ORDER BY
    sales_month;
```

This version is safer if the dataset has multiple years.

It avoids mixing the same month across different years.

---

# Ordering by Date

When working with dates, always sort by the actual date or numeric date part.

Good:

```sql
ORDER BY order_date
```

Good:

```sql
ORDER BY sales_year, month_number
```

Good:

```sql
ORDER BY sales_month
```

Less ideal:

```sql
ORDER BY month_name
```

Sorting by month name will sort alphabetically:

```text
April
August
December
February
```

That is not calendar order.

Use month number or a real month date for correct chronological sorting.

---

# Common Date Function Mistakes

## Mistake 1: Sorting by Month Name

Bad:

```sql
ORDER BY month_name;
```

This sorts alphabetically.

Good:

```sql
ORDER BY month_number;
```

or:

```sql
ORDER BY sales_month;
```

---

## Mistake 2: Grouping by Month Without Year

Bad for multi-year data:

```sql
SELECT
    EXTRACT(MONTH FROM order_date) AS month_number,
    SUM(units) AS total_units
FROM orders
GROUP BY
    EXTRACT(MONTH FROM order_date);
```

This combines January from every year.

Better:

```sql
SELECT
    EXTRACT(YEAR FROM order_date) AS sales_year,
    EXTRACT(MONTH FROM order_date) AS month_number,
    SUM(units) AS total_units
FROM orders
GROUP BY
    EXTRACT(YEAR FROM order_date),
    EXTRACT(MONTH FROM order_date);
```

Best for production-style reporting:

```sql
SELECT
    DATE_TRUNC('month', order_date)::date AS sales_month,
    SUM(units) AS total_units
FROM orders
GROUP BY
    DATE_TRUNC('month', order_date)::date
ORDER BY
    sales_month;
```

---

## Mistake 3: Using `BETWEEN` Carelessly With Timestamps

If `order_date` is a timestamp, this can miss records:

```sql
WHERE order_date BETWEEN DATE '2024-04-01' AND DATE '2024-06-30'
```

It may exclude orders on June 30 after midnight.

Better:

```sql
WHERE order_date >= DATE '2024-04-01'
  AND order_date < DATE '2024-07-01'
```

This includes the full day of June 30.

---

## Mistake 4: Forgetting to Cast a Calculated Date

If you want a clean date output, cast the result:

```sql
(order_date + INTERVAL '2 days')::date AS ship_date
```

This avoids returning a timestamp when only a date is needed.

---

# Date Function Best Practices

## 1. Use Date Ranges for Filtering

Good:

```sql
WHERE order_date >= DATE '2024-04-01'
  AND order_date < DATE '2024-07-01'
```

This is clear and safe.

---

## 2. Include Year When Needed

If the dataset spans more than one year, group by both year and month, or use `DATE_TRUNC()`.

---

## 3. Use `DATE_TRUNC()` for Time Series

`DATE_TRUNC()` is clean and reliable for monthly, quarterly, and yearly reporting.

Example:

```sql
DATE_TRUNC('month', order_date)::date AS sales_month
```

---

## 4. Use `INTERVAL` for Date Arithmetic

Example:

```sql
order_date + INTERVAL '2 days'
```

This is useful for calculated dates such as ship dates, due dates, or follow-up dates.

---

## 5. Sort Chronologically, Not Alphabetically

Use:

```sql
ORDER BY month_number
```

or:

```sql
ORDER BY sales_month
```

Do not rely on month names for sorting.

---

# Project Examples

Date functions are used in these case studies:

| Case Study                         | Date Logic                             |
| ---------------------------------- | -------------------------------------- |
| 07 Customer Transaction Number     | Orders transactions by date            |
| 10 Customer Order Change Over Time | Compares customer orders over time     |
| 13 Q2 2024 Orders With Ship Date   | Date filtering and interval arithmetic |
| 17 Monthly Sales Moving Average    | Month extraction and monthly reporting |

---

# Summary

Date functions help turn raw timestamps and dates into useful business reporting fields.

In this project, date logic is used to filter quarterly data, calculate ship dates, build customer order sequences, and create monthly sales trends.

The main ideas are:

```text
Use date ranges for filtering.
Use INTERVAL for date arithmetic.
Use EXTRACT or DATE_TRUNC for time grouping.
Use real dates or numeric month values for sorting.
```
