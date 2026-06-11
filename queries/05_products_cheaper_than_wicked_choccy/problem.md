# Products Cheaper Than Wicked Choccy's

## Business Request

The operations team wants to identify lower-priced products that could potentially be produced by the Wicked Choccy's factory.

The goal is to find products whose unit price is lower than every product currently produced by Wicked Choccy's.

This type of analysis can help the business identify products that may be suitable for production transfer, factory capacity planning, or cost-based production review.

## Stakeholder Message

Hello,

Our Wicked Choccy's factory has some extra bandwidth, and we'd like to see if there are any lower priced products that they can help produce going forward.

Can you help us identify products that have a unit price less than the unit price of all products from Wicked Choccy's?

Please include which factory is currently producing them as well.

Thanks!

Mandy

## Objective

Return products where the product's unit price is less than the unit price of all products currently produced by Wicked Choccy's.

The output should include:

* Product ID
* Product name
* Current factory
* Unit price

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

The output should include one row per qualifying product.

Suggested output columns:

| Column                       | Description                                      |
| ---------------------------- | ------------------------------------------------ |
| `product_id`                 | Unique product identifier                        |
| `product_name`               | Name of the product                              |
| `current_factory`            | Factory currently producing the product          |
| `unit_price`                 | Product's unit price                             |
| `lowest_wicked_choccy_price` | Lowest unit price among Wicked Choccy's products |

## SQL Concepts Used

* Subquery
* `MIN()`
* Comparison filtering
* `LIKE`
* Common Table Expression
* Business rule translation

## Why This Matters

This query helps the business identify products that may fit within Wicked Choccy's lower-price production opportunity.

It can support:

* Factory capacity planning
* Production reassignment analysis
* Cost-based product review
* Operations planning
* Product portfolio analysis
