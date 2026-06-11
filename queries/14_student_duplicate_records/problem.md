# Student Duplicate Records

## Business Request

The school administration team noticed that one or more students may appear multiple times in the student records table.

The goal is to generate a clean student report that removes duplicate student records while keeping one valid record for each student.

This type of request is common in data cleaning and reporting because duplicate records can lead to inaccurate counts, repeated communications, and unreliable analysis.

## Stakeholder Message

Good morning!

We've learned that there's a student who's showing up multiple times in our student records.

Can you generate a report of the students and their emails, and exclude the duplicate student record?

Thank you!

Stu

## Objective

Return a cleaned list of students and emails while excluding duplicate records.

A duplicate student record is identified by matching:

* Student name
* Email address

If the same student name and email appear more than once, only the first record should be kept.

## Tables Used

### `students`

Contains student-level information.

Relevant columns:

| Column         | Description                      |
| -------------- | -------------------------------- |
| `id`           | Unique student record identifier |
| `student_name` | Student's full name              |
| `email`        | Student's email address          |
| `grade_level`  | Student's grade level            |

## Expected Output

The output should include one row per unique student.

Suggested output columns:

| Column         | Description                                |
| -------------- | ------------------------------------------ |
| `id`           | Student record ID kept in the clean report |
| `student_name` | Student's full name                        |
| `email`        | Student's email address                    |

## SQL Concepts Used

* Common Table Expression
* Window function
* `ROW_NUMBER()`
* `PARTITION BY`
* `ORDER BY`
* Duplicate detection
* Data cleaning

## Why This Matters

Duplicate student records can create problems in reporting and operations.

They can cause:

* Inflated student counts
* Duplicate emails or communications
* Incorrect academic reporting
* Confusing student history
* Errors in downstream analysis

This query creates a clean version of the student list while preserving one record per student.
