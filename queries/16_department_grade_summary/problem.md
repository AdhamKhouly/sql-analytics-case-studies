# Department Grade Summary

## Business Request

The school administration team wants a summary table showing average final grades by student grade level and academic department.

The goal is to create a report where each row represents a student standing, such as Freshman, Sophomore, Junior, or Senior, and each department appears as a separate column.

This type of report helps the school compare academic performance across grade levels and departments.

## Stakeholder Message

Hello,

Can you help us create a summary table that shows the average grade for each department and grade level?

Thanks for all your help this week!

Stu

## Objective

Return a summary table showing the average final grade by grade level and department.

The output should include:

* Student standing
* Average grade for General
* Average grade for Math
* Average grade for Humanities
* Average grade for Science

## Tables Used

### `students`

Contains student-level information.

Relevant columns:

| Column         | Description               |
| -------------- | ------------------------- |
| `id`           | Unique student identifier |
| `student_name` | Student's full name       |
| `email`        | Student's email address   |
| `grade_level`  | Numeric grade level       |

### `student_grades`

Contains class-level grade records.

Relevant columns:

| Column        | Description                                      |
| ------------- | ------------------------------------------------ |
| `student_id`  | Identifier linking the grade record to a student |
| `department`  | Academic department of the class                 |
| `class_id`    | Unique class identifier                          |
| `final_grade` | Final grade received by the student              |

## Grade Level Mapping

The numeric grade levels should be converted into readable student standings.

| Grade Level | Standing  |
| ----------: | --------- |
|           9 | Freshman  |
|          10 | Sophomore |
|          11 | Junior    |
|          12 | Senior    |

## Expected Output

The output should include one row per student standing.

Suggested output columns:

| Column       | Description                                |
| ------------ | ------------------------------------------ |
| `standing`   | Student standing based on grade level      |
| `general`    | Average final grade for General classes    |
| `math`       | Average final grade for Math classes       |
| `humanities` | Average final grade for Humanities classes |
| `science`    | Average final grade for Science classes    |

## SQL Concepts Used

* Common Table Expression
* `JOIN`
* `CASE`
* Conditional aggregation
* `AVG()`
* `ROUND()`
* `COALESCE()`
* `GROUP BY`
* Pivot-style reporting

## Why This Matters

This report helps school administrators compare academic performance across departments and grade levels.

It can support:

* Academic performance analysis
* Department-level reporting
* Grade-level comparison
* Curriculum review
* Student support planning
* Administrative dashboards
