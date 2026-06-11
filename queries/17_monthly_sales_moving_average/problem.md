# Monthly Sales Moving Average

## Business Request

The business wants to review sales performance over time.

The goal is to generate a monthly sales report that shows total sales for each month, cumulative sales over time, and a six-month moving average of monthly sales.

This type of report helps stakeholders understand sales trends, long-term growth, and short-term fluctuations.

## Stakeholder Message

Hi again,

We have one final request for you.

Can you help us generate a report that shows the total sales for each month, as well as the cumulative sum of sales and the six-month moving average of sales?

Thanks for all your help over the past month!

Mandy

## Objective

Return a monthly sales summary with:

* Month number
* Month name
* Total monthly sales
* Cumulative sales
* Six-month moving average of sales

The report should be sorted chronologically by month.

## Tables Used

### `orders`

Contains transaction-level order data.

Relevant columns:

| Column           | Description                   |
| ---------------- | ----------------------------- |
| `order_id`       | Order identifier              |
| `transaction_id` | Unique transaction identifier |
| `customer_id`    | Customer identifier           |
| `product_id`     | Product purchased             |
| `order_date`     | Date of the order             |
| `units`          | Number of units purchased     |

### `products`

Contains product-level reference data.

Relevant columns:

| Column         | Description                                   |
| -------------- | --------------------------------------------- |
| `product_id`   | Unique product identifier                     |
| `product_name` | Product name                                  |
| `unit_price`   | Selling price per unit                        |
| `factory`      | Factory responsible for producing the product |

## Expected Output

The output should include one row per month.

Suggested output columns:

| Column                     | Description                                                           |
| -------------------------- | --------------------------------------------------------------------- |
| `month_number`             | Numeric month value used for chronological sorting                    |
| `month_name`               | Readable month name                                                   |
| `monthly_sales`            | Total sales generated during the month                                |
| `cumulative_sales`         | Running total of sales through that month                             |
| `six_month_moving_average` | Average monthly sales over the current month and previous five months |

## SQL Concepts Used

* Common Table Expressions
* `JOIN`
* Date extraction
* `EXTRACT()`
* `TO_CHAR()`
* Aggregation
* `SUM()`
* Window functions
* Cumulative sum
* Moving average
* Rolling window frame

## Why This Matters

This report helps the business understand sales performance over time.

It can support:

* Monthly sales reporting
* Trend analysis
* Business performance reviews
* Revenue forecasting
* Seasonality analysis
* Executive dashboards
* Sales planning
