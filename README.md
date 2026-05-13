# IPL Match Analysis — SQL Project

## Objective
Analyzed 12 seasons of IPL data (2008–2020) using SQL to uncover
team performance trends, player statistics, and venue insights.

## Dataset
- Source: Kaggle — IPL Complete Dataset (2008–2020)
- Tables: matches (~800 rows), deliveries (~179,000 rows)

## Tools
- SQLite, Python (csv + sqlite3), VS Code

## Queries Covered
- Aggregations (GROUP BY, HAVING, COUNT, SUM, ROUND)
- Conditional logic (CASE WHEN)
- Joins (matches + deliveries)
- Subqueries
- Window functions (RANK, PARTITION BY)

## Key Findings
- Mumbai Indians have the highest win count across all seasons
- Field-first decisions win more matches at most venues
- Window functions reveal the top 3 run-scorers per season