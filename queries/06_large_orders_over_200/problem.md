# Large Orders Over $200

## Business Request

The sales director wants a report of the company's largest orders.

The goal is to return all orders with a total order value greater than $200 and include the total number of orders that meet that condition.

This type of analysis helps sales leadership identify high-value orders and understand how many large orders exist in the dataset.

## Stakeholder Message

Hello,

The sales director wants a list of our biggest orders.

In addition to sending over a list of all the orders over $200, could you also tell him the number of orders over $200?

Thanks!

Mandy

## Objective

Return all orders where the total order value is greater than $200.

The report should include:

* Order ID
* Total order value
* Total number of orders over $200

## Tables Used

### `orders`

Contains transaction-level order data.

Relevant columns:

| Column           | Description               |
| ---------------- | ------------------------- |
| `order_id`       | Order identifier          |
| `transaction_id` | Transaction identifier    |
| `customer_id`    | Customer identifier       |
| `product_id`     | Product purchased         |
| `order_date`     | Date of the order         |
| `units`          | Number of units purchased |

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

The output should include one row per order over $200.

Suggested output columns:

| Column                      | Description                                                |
| --------------------------- | ---------------------------------------------------------- |
| `order_id`                  | Unique order identifier                                    |
| `total_order_value`         | Total value of the order                                   |
| `number_of_orders_over_200` | Count of all orders whose total value is greater than $200 |

## SQL Concepts Used

* `JOIN`
* Common Table Expressions
* Aggregation
* `SUM()`
* `GROUP BY`
* Window function
* `COUNT() OVER ()`
* Filtering aggregated results

## Why This Matters

This query helps the sales team identify high-value orders.

It can support:

* Sales performance analysis
* High-value customer review
* Revenue concentration analysis
* Customer segmentation
* Order size reporting
* Sales leadership dashboards
