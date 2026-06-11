# Customer Order Change Over Time

## Business Request

The customer engagement team wants to understand how customer orders have changed over time.

The goal is to create a report showing each customer's orders, the number of units in each order, and the change in units compared with that customer's previous order.

This type of analysis helps the business understand customer behavior, repeat purchasing patterns, and whether customers are ordering more or fewer units over time.

## Stakeholder Message

Hello,

We'd like to look into how orders have changed over time for each customer.

Could you produce a table that contains info about each customer and their orders, the number of units in each order, and the change in units from order to order?

Thanks!

Mandy

## Objective

Return each customer's order history with a field showing the change in units from the previous order.

The output should include:

* Customer ID
* Order ID
* Order date
* Units in the current order
* Units in the previous order
* Change in units from the previous order

## Tables Used

### `orders`

Contains transaction-level order data.

Relevant columns:

| Column           | Description                   |
| ---------------- | ----------------------------- |
| `customer_id`    | Unique customer identifier    |
| `order_id`       | Order identifier              |
| `order_date`     | Date the order was placed     |
| `units`          | Number of units purchased     |
| `transaction_id` | Unique transaction identifier |
| `product_id`     | Product purchased             |

## Important Assumption

The `orders` table is transaction-level, meaning one order can contain multiple product rows.

To analyze order-to-order changes correctly, the query first summarizes units at the order level.

This prevents the report from comparing individual product transaction rows instead of full customer orders.

## Expected Output

The output should include one row per customer order.

Suggested output columns:

| Column                 | Description                                                     |
| ---------------------- | --------------------------------------------------------------- |
| `customer_id`          | Customer identifier                                             |
| `order_id`             | Order identifier                                                |
| `order_date`           | Date of the order                                               |
| `order_units`          | Total units in the current order                                |
| `previous_order_units` | Total units in the customer's previous order                    |
| `change_in_units`      | Difference between current order units and previous order units |

## SQL Concepts Used

* Common Table Expressions
* Aggregation
* `SUM()`
* `GROUP BY`
* Window function
* `LAG()`
* `PARTITION BY`
* `ORDER BY`
* Customer-level time-series analysis

## Why This Matters

Tracking order changes over time helps the business understand customer behavior.

This analysis can support:

* Repeat purchase analysis
* Customer engagement strategy
* Churn risk investigation
* Customer growth analysis
* Order volume trend reporting
* Retention campaign targeting
