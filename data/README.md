# Data Folder

This folder documents the datasets used for the SQL analytics case studies in this repository.

The original exercises were completed using a PostgreSQL database in pgAdmin 4. The database included business-style tables such as orders, products, students, and student grades.

Because the original schema and dataset may come from a course-provided learning environment, this repository does not redistribute proprietary course data unless permission is explicitly granted.

Instead, this folder provides:

- A high-level description of the tables used
- A data dictionary explaining the main fields
- Notes about how the data was used in the SQL case studies

## Database Used

The SQL queries were written for PostgreSQL.

Recommended environment:

- PostgreSQL
- pgAdmin 4

## Main Subject Areas

The case studies use two main groups of tables:

### 1. Candy Business Dataset

Used for business analytics scenarios involving products, orders, customers, factories, pricing, and sales.

Example business questions:

- Which products exist in one table but not another?
- Which products have similar prices?
- Which orders are worth more than $200?
- Who are the top 1% of customers by spending?
- How have sales changed over time?

### 2. Student Records Dataset

Used for academic reporting scenarios involving students, grade levels, departments, classes, and final grades.

Example business questions:

- Which student records are duplicates?
- What is each student's highest grade?
- What is the average grade by department and grade level?

## Important Note About Data Ownership

The SQL solutions in this repository are my own work.

The original dataset and setup scripts may belong to the course provider. For that reason, this repository focuses on the SQL logic, explanations, and analytical approach rather than redistributing the full original dataset.

## How to Use This Repository

To reproduce the queries, you need a PostgreSQL database with tables similar to the ones documented in `data_dictionary.md`.

The main query files are located in the `queries/` folder.