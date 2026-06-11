# Data Dictionary

This document describes the main tables and fields used across the SQL analytics case studies.

The exact schema may vary depending on the database setup, but the case studies are based on the following table structures.

---

# Candy Business Dataset

## `products`

The `products` table contains product-level information for the candy business.

| Column         | Description                                   |
| -------------- | --------------------------------------------- |
| `product_id`   | Unique identifier for each product            |
| `product_name` | Name of the product                           |
| `unit_price`   | Selling price per unit                        |
| `factory`      | Factory responsible for producing the product |

### Example Use Cases

This table is used to answer questions such as:

* Which products are missing from the orders table?
* Which products are within $0.25 of each other in price?
* How does each product's price compare to the average price?
* How many products does each factory produce?
* Which products are cheaper than all products from a specific factory?

---

## `orders`

The `orders` table contains transaction-level order information.

| Column           | Description                         |
| ---------------- | ----------------------------------- |
| `order_id`       | Unique identifier for each order    |
| `customer_id`    | Unique identifier for each customer |
| `product_id`     | Product purchased in the order      |
| `transaction_id` | Unique transaction-level identifier |
| `order_date`     | Date the order was placed           |
| `units`          | Number of units purchased           |

### Example Use Cases

This table is used to answer questions such as:

* Which products appear in orders?
* What is the total value of each order?
* What is each customer's transaction number?
* Which products are most popular within each order?
* How did customer order quantities change over time?
* Which customers are in the top 1% by spending?
* How many customers fall into each spending bracket?
* What were the Q2 2024 orders?
* What is the monthly sales trend?

---

# Student Records Dataset

## `students`

The `students` table contains student-level information.

| Column         | Description                        |
| -------------- | ---------------------------------- |
| `id`           | Unique identifier for each student |
| `student_name` | Student's full name                |
| `email`        | Student's email address            |
| `grade_level`  | Student's grade level              |

### Example Use Cases

This table is used to answer questions such as:

* Which student records are duplicates?
* What is each student's highest grade?
* What is the average grade by grade level?

---

## `student_grades`

The `student_grades` table contains class-level grade records for students.

| Column        | Description                                      |
| ------------- | ------------------------------------------------ |
| `student_id`  | Identifier linking the grade record to a student |
| `department`  | Academic department of the class                 |
| `class_id`    | Unique identifier for the class                  |
| `final_grade` | Final grade received by the student              |

### Example Use Cases

This table is used to answer questions such as:

* What is each student's highest grade?
* Which class was the highest grade earned in?
* What is the average grade by department?
* What is the average grade by grade level and department?

---

# Relationship Notes

## Candy Dataset Relationships

### `products` to `orders`

The `products` and `orders` tables are connected through `product_id`.

```sql
products.product_id = orders.product_id
```

This relationship allows order records to be enriched with product names, prices, and factory details.

Example:

```sql
SELECT
    o.order_id,
    o.customer_id,
    p.product_name,
    p.unit_price,
    o.units,
    o.units * p.unit_price AS total_sales
FROM orders AS o
JOIN products AS p
    ON o.product_id = p.product_id;
```

---

## Student Dataset Relationships

### `students` to `student_grades`

The `students` and `student_grades` tables are connected through the student identifier.

```sql
students.id = student_grades.student_id
```

This relationship allows grade records to be enriched with student names, emails, and grade levels.

Example:

```sql
SELECT
    s.student_name,
    s.email,
    s.grade_level,
    sg.department,
    sg.class_id,
    sg.final_grade
FROM students AS s
JOIN student_grades AS sg
    ON s.id = sg.student_id;
```

---

# Derived Metrics Used in the Case Studies

## Total Order Value

Used to calculate how much each order is worth.

```sql
units * unit_price
```

## Total Customer Spending

Used to calculate how much each customer has spent overall.

```sql
SUM(units * unit_price)
```

## Price Deviation From Average

Used to compare each product's price against the overall average product price.

```sql
unit_price - AVG(unit_price)
```

## Customer Transaction Number

Used to assign each customer order a sequence number.

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY order_date, transaction_id
)
```

## Product Popularity Rank

Used to rank products within each order by units sold.

```sql
DENSE_RANK() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
)
```

## Change in Units From Previous Order

Used to compare a customer's current order quantity with their previous order quantity.

```sql
units - LAG(units) OVER (
    PARTITION BY customer_id
    ORDER BY order_date
)
```

## Cumulative Sales

Used to calculate running total sales over time.

```sql
SUM(total_sales) OVER (
    ORDER BY month_number
)
```

## Six-Month Moving Average

Used to smooth sales trends over time.

```sql
AVG(total_sales) OVER (
    ORDER BY month_number
    ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
)
```
