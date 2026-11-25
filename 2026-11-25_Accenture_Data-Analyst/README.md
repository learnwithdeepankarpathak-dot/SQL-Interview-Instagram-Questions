# Accenture SQL Interview Questions | Data Analyst (0 to 2 years)

**Posted:** 25 Nov 2026 &nbsp;|&nbsp; **Database:** SQL Server (T-SQL) &nbsp;|&nbsp; **Questions:** 4

These 4 questions were asked in an Accenture Data Analyst interview. Each one is solved the way interviewers want to hear it: the simple answer, the better answer and why, the traps, and the follow-up questions.

## Files

| File | What it is |
|---|---|
| [Accenture_SQL_Interview_Questions.pdf](Accenture_SQL_Interview_Questions.pdf) | 15-page solution guide: question, logic, solutions, traps, follow-ups, revision sheet |
| [Accenture_SQL_Interview_4Q.sql](Accenture_SQL_Interview_4Q.sql) | Runnable script: creates the tables and data, with every query and its expected result |

## Questions

| # | Question | Concepts |
|---|---|---|
| Q1 | Find the total order value for each city, highest first | GROUP BY, SUM, HAVING |
| Q2 | Find the students who scored more than their own class average | Correlated subquery, AVG() OVER (PARTITION BY) |
| Q3 | Find the players with the second highest runs in each team (cross question: 5th highest) | DENSE_RANK, ties, Nth highest |
| Q4 | Find the gym members who haven't visited in the last 3 months | NOT EXISTS, LEFT JOIN, date filters |

## How to practise

1. Open SQL Server Management Studio (SSMS).
2. Run the **SETUP** block at the top of `Accenture_SQL_Interview_4Q.sql`. It creates a `DWD_Accenture` database with all the tables.
3. Read a question in the PDF and write your own query first.
4. Compare your result with the expected output, then read the better way and the traps.

The gym visit dates are created relative to today, so the Q4 answer stays the same whenever you run the script.

---

Need career guidance, a mock interview or help with your resume? Comment under any reel or DM **[@datawithdeepankar](https://www.instagram.com/datawithdeepankar/)** on Instagram.

**Data with Deepankar** &nbsp;|&nbsp; Instagram [@datawithdeepankar](https://www.instagram.com/datawithdeepankar/) &nbsp;|&nbsp; YouTube: Deepankar Pathak
