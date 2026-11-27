# Senior Data Analyst SQL Interview Questions | Banking data

**Posted:** 27 Nov 2026 &nbsp;|&nbsp; **Database:** SQL Server (T-SQL) &nbsp;|&nbsp; **Questions:** 4

These 4 SQL questions were asked in a Senior Data Analyst interview (shared in the reel). Each one is solved the way interviewers want to hear it: the input, the expected output, a working answer, the better answer and why, the traps, and the follow-up questions.

## Files

| File | What it is |
|---|---|
| [Senior_Data_Analyst_SQL_Interview_Questions.pdf](Senior_Data_Analyst_SQL_Interview_Questions.pdf) | Solution guide: question, input and expected output, logic, solutions, execution order, traps, follow-ups, revision sheet |
| [Senior_Data_Analyst_SQL_Interview_4Q.sql](Senior_Data_Analyst_SQL_Interview_4Q.sql) | Runnable script: creates the tables and data, with every query and its expected result |

## Questions

| # | Question | Concepts |
|---|---|---|
| Q1 | Find the customer with the highest balance in each branch | DENSE_RANK, PARTITION BY, GROUP BY + join back |
| Q2 | Find the employees who earn more than their own manager | Self join, EXISTS |
| Q3 | Show every transaction with the customer's name | LEFT JOIN vs INNER JOIN, missing data |
| Q4 | Find customers who logged in on 5 or more consecutive days | Gaps and islands, ROW_NUMBER, LEAD |

## How to practise

1. Open SQL Server Management Studio (SSMS).
2. Run the **SETUP** block at the top of `Senior_Data_Analyst_SQL_Interview_4Q.sql`. It creates a `DWD_SeniorDA` database with all the tables.
3. Read a question in the PDF, look at the input and the expected output, and write your own query first.
4. Compare your result with the expected output, then read the better way and the traps.

---

Need career guidance, a mock interview or help with your resume? Comment under any reel or DM **[@datawithdeepankar](https://www.instagram.com/datawithdeepankar/)** on Instagram.

**Data with Deepankar** &nbsp;|&nbsp; Instagram [@datawithdeepankar](https://www.instagram.com/datawithdeepankar/) &nbsp;|&nbsp; YouTube: Deepankar Pathak
