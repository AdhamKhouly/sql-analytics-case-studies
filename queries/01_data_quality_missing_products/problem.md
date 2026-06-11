# Data Quality Check: Missing Products

## Business Request

The business noticed a discrepancy between the `orders` and `products` tables in the candy database.

The goal is to identify products that exist in one table but not the other.

This type of request is common in analytics work because mismatches between transactional tables and reference tables can cause reporting errors, missing product details, incorrect sales calculations, and unreliable dashboards.

## Stakeholder Message

Hi there,

We've learned that there's a discrepancy between our orders and products tables in the candy database.

Could you use your JOIN knowledge to figure out which products exist in one table, but not the other?

Thanks, and Happy Halloween!

Mandy

## Objective

Return a list of records where:

* A product exists in the `products` table but does not appear in the `orders` table
* A product appears in the `orders` table but does not exist in the `products` table

## Tables Used

### `products`

Contains product-level reference data.

Relevant columns:

| Column         | Description                   |
| -------------- | ----------------------------- |
| `product_id`   | Unique product identifier     |
| `product_name` | Name of the product           |
| `unit_price`   | Product price                 |
| `factory`      | Factory producing the product |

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

## Expected Output

The output should show product records where the product identifier is missing from one side of the relationship.

Suggested output columns:

| Column                   | Description                            |
| ------------------------ | -------------------------------------- |
| `product_id_in_products` | Product ID from the `products` table   |
| `product_name`           | Product name from the `products` table |
| `product_id_in_orders`   | Product ID from the `orders` table     |
| `issue_type`             | Description of the mismatch            |

## SQL Concepts Used

* `FULL JOIN`
* `NULL` filtering
* Data quality validation
* Table reconciliation
* Reference table vs. transaction table comparison

## Why This Matters

A product mismatch can create several problems:

* Orders may not connect to product details
* Product sales may be underreported
* Dashboards may show missing or incorrect product names
* Revenue calculations may fail if product prices are missing
* Inventory and product teams may make decisions using incomplete data

This query helps identify those issues before they affect reporting.
