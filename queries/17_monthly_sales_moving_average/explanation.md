# Explanation

## Query Purpose

This query creates a monthly sales trend report.

The stakeholder wants to see:

1. Total sales for each month
2. Cumulative sales over time
3. Six-month moving average of sales

This helps the business understand both monthly performance and longer-term sales trends.

---

# Step-by-Step Logic

## 1. Join orders to products

```sql
FROM orders AS o
INNER JOIN products AS p
    ON o.product_id = p.product_id
```

The `orders` table contains the number of units sold.

The `products` table contains the unit price.

To calculate sales, the query needs both tables.

The join connects each order transaction to its product price using `product_id`.

---

## 2. Calculate sales for each transaction

```sql
o.units * p.unit_price AS transaction_sales
```

This calculates the sales value for each transaction row.

The formula is:

```text
transaction sales = units sold × unit price
```

For example:

| units | unit_price | transaction_sales |
| ----: | ---------: | ----------------: |
|     5 |       2.00 |             10.00 |
|     3 |       1.50 |              4.50 |

---

## 3. Extract the month number

```sql
EXTRACT(MONTH FROM o.order_date) AS month_number
```

This extracts the numeric month from the order date.

For example:

| order_date | month_number |
| ---------- | -----------: |
| 2024-01-15 |            1 |
| 2024-06-10 |            6 |
| 2024-12-03 |           12 |

The month number is useful for chronological sorting.

---

## 4. Create a readable month name

```sql
TO_CHAR(o.order_date, 'FMMonth') AS month_name
```

This converts the date into a readable month name.

The `FMMonth` format removes extra padding spaces that PostgreSQL may add to month names.

For example:

| order_date | month_name |
| ---------- | ---------- |
| 2024-01-15 | January    |
| 2024-06-10 | June       |

---

## 5. Store transaction-level sales in a CTE

```sql
WITH transaction_sales AS (
    SELECT
        EXTRACT(MONTH FROM o.order_date) AS month_number,
        TO_CHAR(o.order_date, 'FMMonth') AS month_name,
        o.units * p.unit_price AS transaction_sales
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
)
```

The first CTE creates a clean transaction-level sales table.

It contains:

* Month number
* Month name
* Transaction sales value

This makes the next aggregation step easier to read.

---

## 6. Aggregate sales by month

```sql
monthly_sales AS (
    SELECT
        month_number,
        month_name,
        SUM(transaction_sales) AS monthly_sales
    FROM transaction_sales
    GROUP BY
        month_number,
        month_name
)
```

The second CTE groups transaction sales into monthly totals.

`SUM(transaction_sales)` calculates total sales for each month.

The result is one row per month.

---

## 7. Calculate cumulative sales

```sql
SUM(monthly_sales) OVER (
    ORDER BY month_number
) AS cumulative_sales
```

This window function calculates the running total of sales over time.

Because the rows are ordered by `month_number`, each month adds its sales to all previous months.

Example:

| month    | monthly_sales | cumulative_sales |
| -------- | ------------: | ---------------: |
| January  |           100 |              100 |
| February |           150 |              250 |
| March    |           200 |              450 |

---

## 8. Calculate the six-month moving average

```sql
AVG(monthly_sales) OVER (
    ORDER BY month_number
    ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
) AS six_month_moving_average
```

This calculates the average monthly sales over a rolling six-month window.

The window includes:

* The current month
* The previous five months

That creates a six-month moving average.

For example, for June, the average includes:

```text
January, February, March, April, May, June
```

For July, the average includes:

```text
February, March, April, May, June, July
```

For the first few months, there are fewer than six previous months available, so the average is calculated using the available months.

---

## 9. Round numeric results

```sql
ROUND(monthly_sales, 2)
ROUND(SUM(monthly_sales) OVER (...), 2)
ROUND(AVG(monthly_sales) OVER (...), 2)
```

The sales values are rounded to two decimal places.

This makes the report cleaner and easier to read as currency-style values.

---

## 10. Sort the report chronologically

```sql
ORDER BY
    month_number;
```

The final result is sorted by numeric month.

This ensures the report appears in calendar order from January to December.

---

# Final Output

The query returns:

| Column                     | Meaning                                                       |
| -------------------------- | ------------------------------------------------------------- |
| `month_number`             | Numeric month value                                           |
| `month_name`               | Readable month name                                           |
| `monthly_sales`            | Total sales for that month                                    |
| `cumulative_sales`         | Running total of sales through that month                     |
| `six_month_moving_average` | Average sales over the current month and previous five months |

---

# How to Interpret the Results

Example:

| month_name | monthly_sales | cumulative_sales | six_month_moving_average |
| ---------- | ------------: | ---------------: | -----------------------: |
| January    |        100.00 |           100.00 |                   100.00 |
| February   |        150.00 |           250.00 |                   125.00 |
| March      |        200.00 |           450.00 |                   150.00 |
| April      |        180.00 |           630.00 |                   157.50 |
| May        |        220.00 |           850.00 |                   170.00 |
| June       |        300.00 |          1150.00 |                   191.67 |
| July       |        280.00 |          1430.00 |                   221.67 |

Interpretation:

* Monthly sales show the sales amount for each individual month.
* Cumulative sales show total sales accumulated over time.
* The six-month moving average smooths short-term changes and shows the broader trend.

---

# Why This Is a Good Analytics Query

This query is useful because it turns raw transaction data into a business-ready time-series report.

It demonstrates several important analytics skills:

* Joining transaction and product data
* Calculating sales values
* Aggregating by time period
* Creating cumulative metrics
* Creating moving averages
* Producing a trend report for stakeholders

This pattern is common in:

* Sales dashboards
* Revenue reports
* Forecasting preparation
* Executive reporting
* Business performance analysis
* Seasonality analysis

---

# Important Note About Years

This query groups sales by month number only.

That is fine if the dataset contains one year of data.

If the dataset contains multiple years, the query should also include the year to avoid combining January 2023, January 2024, and January 2025 into one row.

A multi-year version would use both year and month.

---

# Multi-Year Safe Version

```sql
WITH transaction_sales AS (
    SELECT
        EXTRACT(YEAR FROM o.order_date) AS sales_year,
        EXTRACT(MONTH FROM o.order_date) AS month_number,
        TO_CHAR(o.order_date, 'FMMonth') AS month_name,
        o.units * p.unit_price AS transaction_sales
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
),

monthly_sales AS (
    SELECT
        sales_year,
        month_number,
        month_name,
        SUM(transaction_sales) AS monthly_sales
    FROM transaction_sales
    GROUP BY
        sales_year,
        month_number,
        month_name
)

SELECT
    sales_year,
    month_number,
    month_name,
    ROUND(monthly_sales, 2) AS monthly_sales,
    ROUND(
        SUM(monthly_sales) OVER (
            ORDER BY sales_year, month_number
        ),
        2
    ) AS cumulative_sales,
    ROUND(
        AVG(monthly_sales) OVER (
            ORDER BY sales_year, month_number
            ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS six_month_moving_average
FROM monthly_sales
ORDER BY
    sales_year,
    month_number;
```

This version is safer for production-style reporting because it keeps months from different years separate.

---

# Alternative Version Using `DATE_TRUNC()`

Another strong approach is to group by the first day of each month.

```sql
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::date AS sales_month,
        SUM(o.units * p.unit_price) AS monthly_sales
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
    GROUP BY
        DATE_TRUNC('month', o.order_date)::date
)

SELECT
    sales_month,
    TO_CHAR(sales_month, 'FMMonth') AS month_name,
    ROUND(monthly_sales, 2) AS monthly_sales,
    ROUND(
        SUM(monthly_sales) OVER (
            ORDER BY sales_month
        ),
        2
    ) AS cumulative_sales,
    ROUND(
        AVG(monthly_sales) OVER (
            ORDER BY sales_month
            ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS six_month_moving_average
FROM monthly_sales
ORDER BY
    sales_month;
```

This is often the best production-style version because `sales_month` represents a real date and works naturally across multiple years.

The main solution is easier to follow for the project because it directly shows month number and month name.
