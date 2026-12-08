# College On-Duty (OD) & Attendance Analytics Database

A normalized relational database schema and SQL analytics suite designed to track student On-Duty (OD) applications, faculty approvals, date-conflict validation, and department-level participation metrics.

## Files
- `schema.sql` — Normalized 3NF table definitions (`departments`, `students`, `faculty`, `od_requests`), primary/foreign keys, check constraints, composite indexes, and sample dataset.
- `queries.sql` — Analytical and operational SQL queries covering multi-table joins, aggregations, Common Table Expressions (CTEs), window functions (`DENSE_RANK`), self-joins for overlap detection, and audit views.
