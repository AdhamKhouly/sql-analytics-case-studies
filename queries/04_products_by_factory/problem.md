s# Products by Factory

## Business Request

The inventory management team wants to review which products are produced by each factory.

The goal is to return a list of factories, the products produced by each factory, and the total number of products produced by that factory.

This type of report helps the business understand factory responsibilities, product distribution, and production concentration.

## Stakeholder Message

Hello,

Our inventory management team would like to review the products produced by each factory.

Can you give me a list of our factories, along with the names of the products they produce and the number of products they produce?

Thanks!

Mandy

## Objective

Return a product-level report that includes:

* Factory name
* Product ID
* Product name
* Number of products produced by that factory

Each product should appear as its own row, while the factory-level product count should appear beside each product.

## Tables Used

### `products`

Contains product-level information.

Relevant columns:

| Column         | Description                                   |
| -------------- | --------------------------------------------- |
| `product_id`   | Unique product identifier                     |
| `product_name` | Name of the product                           |
| `unit_price`   | Selling price per unit                        |
| `factory`      | Factory responsible for producing the product |

## Expected Output

The output should include one row per product.

Suggested output columns:

| Column                          | Description                                           |
| ------------------------------- | ----------------------------------------------------- |
| `factory`                       | Factory responsible for producing the product         |
| `product_id`                    | Unique product identifier                             |
| `product_name`                  | Name of the product                                   |
| `number_of_products_by_factory` | Total number of products produced by the same factory |

## SQL Concepts Used

* Window function
* `COUNT() OVER`
* `PARTITION BY`
* Factory-level aggregation
* Product-level reporting

## Why This Matters

This report helps the inventory management team understand how production is distributed across factories.

It can support:

* Factory workload analysis
* Product ownership reviews
* Inventory planning
* Production capacity decisions
* Identifying factories with high or low product variety
