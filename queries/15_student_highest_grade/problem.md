# Student Highest Grade

## Business Request

The school administration team wants to create a report showing each student's highest grade for the semester.

The goal is to return each student, their highest final grade, and the class where that highest grade was earned.

This type of report helps the school understand student performance and identify each student's strongest class.

## Stakeholder Message

Hi again,

Can you create a report of each student with their highest grade for the semester, as well as which class it was in?

Thanks!

Stu

## Objective

Return each student's highest final grade for the semester.

The output should include:

* Student ID
* Student name
* Department
* Class ID
* Highest final grade

If a student has the same highest grade in more than one class, all tied classes should be returned.

## Tables Used

### `students`

Contains student-level information.

Relevant columns:

| Column         | Description               |
| -------------- | ------------------------- |
| `id`           | Unique student identifier |
| `student_name` | Student's full name       |
| `email`        | Student's email address   |
| `grade_level`  | Student's grade level     |

### `student_grades`

Contains class-level grade records.

Relevant columns:

| Column        | Description                                      |
| ------------- | ------------------------------------------------ |
| `student_id`  | Identifier linking the grade record to a student |
| `department`  | Academic department of the class                 |
| `class_id`    | Unique class identifier                          |
| `final_grade` | Final grade received by the student              |

## Expected Output

The output should include one row per student's highest-grade class.

Suggested output columns:

| Column         | Description                                   |
| -------------- | --------------------------------------------- |
| `student_id`   | Unique student identifier                     |
| `student_name` | Student's full name                           |
| `department`   | Department where the highest grade was earned |
| `class_id`     | Class where the highest grade was earned      |
| `final_grade`  | Student's highest final grade                 |

## SQL Concepts Used

* Common Table Expression
* `JOIN`
* Window function
* `DENSE_RANK()`
* `PARTITION BY`
* `ORDER BY`
* Filtering ranked results
* Handling ties

## Why This Matters

This report helps identify each student's strongest academic performance during the semester.

It can support:

* Academic performance reporting
* Student advising
* Recognition programs
* Department-level analysis
* Student progress reviews
* Transcript or semester summaries
