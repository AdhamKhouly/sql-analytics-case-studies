# Schema Folder

This folder contains database setup notes and schema documentation for the SQL analytics case studies.

The goal of this folder is to explain the structure of the database used throughout the project, including the main tables, relationships, and assumptions behind the queries.

## Contents

| File                           | Purpose                                                               |
| ------------------------------ | --------------------------------------------------------------------- |
| `create_tables.sql`            | Optional SQL script for creating a small mock version of the database |
| `entity_relationship_notes.md` | Explanation of the relationships between the main tables              |

## Important Note

The original course database and setup script may belong to the course provider.

For that reason, this repository should avoid redistributing proprietary course materials unless permission is explicitly granted.

The `create_tables.sql` file in this repository should either be:

1. A fully original mock schema created from scratch, or
2. Excluded if you are only documenting queries based on the course database.

## Recommended Use

Use this folder to help viewers understand:

* What tables the SQL queries are based on
* How the tables connect to each other
* What assumptions were made while writing the queries
* How someone could recreate a similar practice database

## Database Platform

The queries in this repository were written for:

* PostgreSQL
* pgAdmin 4
