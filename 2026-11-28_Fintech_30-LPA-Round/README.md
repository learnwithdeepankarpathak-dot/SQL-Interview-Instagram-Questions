# Fintech SQL Interview | 30 LPA round: Fraud Windows & Streaks

**Posted:** 28 Nov 2026 &nbsp;|&nbsp; **Database:** SQL Server (T-SQL) &nbsp;|&nbsp; **Questions:** 2

Two window-function questions from a fintech 30 LPA round: three failed payments inside 10 minutes, and transactions on 3 days in a row. Each one is solved with the trap most people fall into, a working answer, the better answer, and the follow-up twist.

## Files

| File | What it is |
|---|---|
| [2026-11-28_Fintech_30-LPA-Round.pdf](2026-11-28_Fintech_30-LPA-Round.pdf) | Guide: question, input, predict-first exercise, solutions, traps, twists, practice pages |
| [2026-11-28_Fintech_30-LPA-Round.sql](2026-11-28_Fintech_30-LPA-Round.sql) | Runnable script: creates the table and data, with every query and its expected result |

## Questions

| # | Question | Concepts |
|---|---|---|
| Q1 | Find accounts with 3 FAILED transactions inside any 10-minute window | Self join, LAG(TxnTime, 2), DATEDIFF, filter before the window |
| Q2 | Find accounts with transactions on 3 or more consecutive days | Gaps and islands, DISTINCT days, ROW_NUMBER, DATEADD |

## How to practise

1. Open SQL Server Management Studio (SSMS).
2. Run the top of `2026-11-28_Fintech_30-LPA-Round.sql` to create `dbo.Transactions` with the data.
3. Read a question in the PDF, predict the answer, and write your own query first.
4. Compare your result with the expected output, then read the trap and the twist.

---

Need career guidance, a mock interview or help with your resume? Comment under any reel or DM **[@datawithdeepankar](https://www.instagram.com/datawithdeepankar/)** on Instagram.

**Data with Deepankar** &nbsp;|&nbsp; Instagram [@datawithdeepankar](https://www.instagram.com/datawithdeepankar/) &nbsp;|&nbsp; YouTube: Deepankar Pathak
