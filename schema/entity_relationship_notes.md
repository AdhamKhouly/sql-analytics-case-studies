# Entity Relationship Notes

This document explains the main table relationships used in the SQL analytics case studies.

The repository uses two simplified subject areas:

1. Candy business analytics
2. Student records analytics

---

# 1. Candy Business Dataset

The candy business dataset is designed for analyzing products, orders, customers, factories, pricing, and sales.

## Tables

### `products`

The `products` table stores product-level information.

Each row represents one product.

Important fields:

| Column         | Meaning                           |
| -------------- | --------------------------------- |
| `product_id`   | Unique product identifier         |
| `product_name` | Name of the candy product         |
| `unit_price`   | Price per unit                    |
| `factory`      | Factory that produces the product |

---

### `orders`

The `orders` table stores transaction-level order records.

Each row represents one product transaction inside an order.

Important fields:

| Column           | Meaning                       |
| ---------------- | ----------------------------- |
| `transaction_id` | Unique transaction identifier |
| `order_id`       | Order identifier              |
| `customer_id`    | Customer identifier           |
| `product_id`     | Product purchased             |
| `order_date`     | Date of the order             |
| `units`          | Number of units purchased     |

---

## Relationship: `products` to `orders`

The main relationship is:

```sql
products.product_id = orders.product_id
```

This is a one-to-many relationship.

One product can appear in many order transactions.

Example:

```text
products.product_id 1
        ↓
orders.product_id 1
orders.product_id 1
orders.product_id 1
```

This relationship allows the queries to combine order activity with product details such as product name, unit price, and factory.

---

## Business Questions Supported

This relationship supports questions such as:

* Which products were ordered?
* Which products are missing from the orders table?
* What is the total value of each order?
* How much has each customer spent?
* Which products are most popular within each order?
* Which factories produce the most products?
* How have sales changed over time?

---

## Key Calculations

### Total Sales Per Transaction

```sql
orders.units * products.unit_price
```

### Total Order Value

```sql
SUM(orders.units * products.unit_price)
```

Grouped by:

```sql
orders.order_id
```

### Total Customer Spending

```sql
SUM(orders.units * products.unit_price)
```

Grouped by:

```sql
orders.customer_id
```

---

# 2. Student Records Dataset

The student records dataset is designed for academic reporting and student performance analysis.

## Tables

### `students`

The `students` table stores student-level information.

Each row represents one student.

Important fields:

| Column         | Meaning                        |
| -------------- | ------------------------------ |
| `id`           | Unique student identifier      |
| `student_name` | Student's full name            |
| `email`        | Student email address          |
| `grade_level`  | Student's academic grade level |

---

### `student_grades`

The `student_grades` table stores grade records.

Each row represents one student's grade in one class.

Important fields:

| Column            | Meaning                           |
| ----------------- | --------------------------------- |
| `grade_record_id` | Unique grade record identifier    |
| `student_id`      | Student identifier                |
| `department`      | Academic department               |
| `class_id`        | Class identifier                  |
| `final_grade`     | Final grade earned by the student |

---

## Relationship: `students` to `student_grades`

The main relationship is:

```sql
students.id = student_grades.student_id
```

This is a one-to-many relationship.

One student can have many grade records.

Example:

```text
students.id 1
      ↓
student_grades.student_id 1
student_grades.student_id 1
student_grades.student_id 1
```

This relationship allows the queries to combine student information with academic performance data.

---

## Business Questions Supported

This relationship supports questions such as:

* Which student records are duplicates?
* What is each student's highest grade?
* Which class was each student's highest grade in?
* What is the average grade by department?
* What is the average grade by grade level and department?

---

# Relationship Summary

| Dataset         | Table 1    | Table 2          | Join Key          | Relationship                           |
| --------------- | ---------- | ---------------- | ----------------- | -------------------------------------- |
| Candy Business  | `products` | `orders`         | `product_id`      | One product to many order transactions |
| Student Records | `students` | `student_grades` | `id = student_id` | One student to many grade records      |

---

# Notes About Query Design

## Why Joins Are Important

Most business questions require combining information from multiple tables.

For example, the `orders` table contains `product_id`, but it does not contain the product name or unit price. To calculate sales value, the query needs to join `orders` with `products`.

## Why Window Functions Are Used

Window functions are used when the query needs row-level detail and group-level logic at the same time.

Examples include:

* Ranking products within each order
* Assigning transaction numbers to each customer
* Calculating previous order quantities
* Calculating cumulative sales
* Calculating moving averages

## Why CTEs Are Used

Common Table Expressions make multi-step logic easier to read.

They are especially useful for:

* Breaking complex queries into smaller steps
* Ranking records before filtering
* Calculating totals before applying conditions
* Creating reusable intermediate result sets

## Why Recursive CTEs Are Used

Recursive CTEs are used when the query needs to generate a sequence.

In this project, a recursive CTE is used to create customer spending brackets such as:

```text
$0 - $10
$10 - $20
$20 - $30
```

This makes the query flexible because the number of brackets can expand based on the maximum customer spending amount.
