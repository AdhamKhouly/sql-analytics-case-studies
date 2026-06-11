```sql
/*
    SQL Analytics Case Studies
    Mock PostgreSQL Schema

    This script creates a small original mock database structure
    for practicing the SQL queries included in this repository.

    Note:
    The original learning database used for the exercises may come from
    a course-provided environment. This script is a simplified original
    version created for portfolio and practice purposes.
*/

-- ============================================================
-- Drop existing tables
-- ============================================================

DROP TABLE IF EXISTS student_grades;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;

-- ============================================================
-- Candy Business Dataset
-- ============================================================

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL,
    factory VARCHAR(100) NOT NULL
);

CREATE TABLE orders (
    transaction_id VARCHAR(20) PRIMARY KEY,
    order_id INTEGER NOT NULL,
    customer_id VARCHAR(20) NOT NULL,
    product_id INTEGER,
    order_date DATE NOT NULL,
    units INTEGER NOT NULL,

    CONSTRAINT fk_orders_products
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);

-- ============================================================
-- Student Records Dataset
-- ============================================================

CREATE TABLE students (
    id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    grade_level INTEGER NOT NULL
);

CREATE TABLE student_grades (
    grade_record_id SERIAL PRIMARY KEY,
    student_id INTEGER NOT NULL,
    department VARCHAR(50) NOT NULL,
    class_id VARCHAR(20) NOT NULL,
    final_grade NUMERIC(5, 2) NOT NULL,

    CONSTRAINT fk_student_grades_students
        FOREIGN KEY (student_id)
        REFERENCES students(id)
);

-- ============================================================
-- Optional Sample Data
-- ============================================================

INSERT INTO products (product_id, product_name, unit_price, factory)
VALUES
    (1, 'Chocolate Bar', 1.25, 'Factory A'),
    (2, 'Gummy Bears', 0.95, 'Factory B'),
    (3, 'Caramel Bites', 1.10, 'Factory A'),
    (4, 'Peanut Crunch', 1.75, 'Factory C'),
    (5, 'Mint Squares', 1.50, 'Wicked Choccy''s');

INSERT INTO orders (transaction_id, order_id, customer_id, product_id, order_date, units)
VALUES
    ('T001', 1001, 'C001', 1, '2024-01-15', 5),
    ('T002', 1001, 'C001', 2, '2024-01-15', 3),
    ('T003', 1002, 'C002', 3, '2024-02-10', 7),
    ('T004', 1003, 'C003', 4, '2024-03-05', 2),
    ('T005', 1004, 'C001', 5, '2024-04-20', 6),
    ('T006', 1005, 'C004', 2, '2024-05-12', 10),
    ('T007', 1006, 'C002', 1, '2024-06-01', 4),
    ('T008', 1007, 'C005', 3, '2024-07-18', 8);

INSERT INTO students (id, student_name, email, grade_level)
VALUES
    (1, 'Alex Carter', 'alex@example.com', 9),
    (2, 'Maya Lee', 'maya@example.com', 10),
    (3, 'Omar Hassan', 'omar@example.com', 11),
    (4, 'Sara Wilson', 'sara@example.com', 12);

INSERT INTO student_grades (student_id, department, class_id, final_grade)
VALUES
    (1, 'Math', 'MATH101', 92),
    (1, 'Science', 'SCI101', 88),
    (2, 'Humanities', 'HUM101', 95),
    (2, 'Math', 'MATH102', 89),
    (3, 'Science', 'SCI201', 91),
    (3, 'General', 'GEN201', 85),
    (4, 'Humanities', 'HUM301', 93),
    (4, 'Science', 'SCI301', 90);

-- ============================================================
-- Quick Validation Queries
-- ============================================================

SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM students;
SELECT * FROM student_grades;
```
