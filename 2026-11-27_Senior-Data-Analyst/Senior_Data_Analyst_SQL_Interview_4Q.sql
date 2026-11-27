/* =====================================================================
   Senior Data Analyst SQL Interview Questions
   4 questions with setup, solutions, traps and follow-ups
   SQL Server (T-SQL) | Data with Deepankar
   Instagram: @datawithdeepankar | YouTube: Deepankar Pathak
   ---------------------------------------------------------------------
   How to use: run the SETUP block once, then run each question block.
   Expected results are written in comments under every query.
   ===================================================================== */

IF DB_ID('DWD_SeniorDA') IS NULL
    CREATE DATABASE DWD_SeniorDA;
GO
USE DWD_SeniorDA;
GO

/* ---------------------------------------------------------------------
   SETUP: tables and data
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS dbo.Accounts;
DROP TABLE IF EXISTS dbo.BankStaff;
DROP TABLE IF EXISTS dbo.Transactions;
DROP TABLE IF EXISTS dbo.Customers;
DROP TABLE IF EXISTS dbo.NetBankingLogins;
GO

CREATE TABLE dbo.Accounts (
    account_id  INT PRIMARY KEY,
    holder_name VARCHAR(50),
    branch      VARCHAR(30),
    balance     DECIMAL(12,2)
);
INSERT INTO dbo.Accounts VALUES
(1, 'Aarav Mehta', 'Jaipur',  85000.00),
(2, 'Riya Shah',   'Jaipur', 120000.00),
(3, 'Kabir Singh', 'Pune',    64500.00),
(4, 'Neha Rao',    'Pune',    98000.00),
(5, 'Arjun Nair',  'Delhi',  105000.00),
(6, 'Simran Kaur', 'Delhi',   72300.00);

CREATE TABLE dbo.BankStaff (
    staff_id   INT PRIMARY KEY,
    staff_name VARCHAR(50),
    branch     VARCHAR(30),
    salary     DECIMAL(12,2),
    manager_id INT NULL          -- points to another staff_id in this table
);
INSERT INTO dbo.BankStaff VALUES
(201, 'Vikram', 'Jaipur', 98000.00, 205),
(202, 'Pooja',  'Jaipur', 71000.00, 205),
(203, 'Sameer', 'Pune',   64000.00, 206),
(204, 'Ananya', 'Pune',   93000.00, 206),
(205, 'Rahul',  'Jaipur', 91000.00, NULL),
(206, 'Kavya',  'Pune',   87000.00, NULL);

CREATE TABLE dbo.Customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city          VARCHAR(30)
);
INSERT INTO dbo.Customers VALUES
(1, 'Priya Sharma', 'Jaipur'),
(2, 'Karan Mehta',  'Mumbai'),
(3, 'Sana Khan',    'Delhi');

CREATE TABLE dbo.Transactions (
    txn_id      INT PRIMARY KEY,
    customer_id INT,             -- no foreign key on purpose: 5004 points to a missing customer
    amount      DECIMAL(12,2),
    status      VARCHAR(20)
);
INSERT INTO dbo.Transactions VALUES
(5001, 1, 2500.00, 'Success'),
(5002, 2, 1800.00, 'Pending'),
(5003, 3,  950.00, 'Failed'),
(5004, 5, 1500.00, 'Success');

CREATE TABLE dbo.NetBankingLogins (
    customer_id INT,
    login_date  DATE
);
INSERT INTO dbo.NetBankingLogins VALUES
(101, '2026-08-05'), (101, '2026-08-06'), (101, '2026-08-07'),
(101, '2026-08-08'), (101, '2026-08-09'),
(102, '2026-08-05'), (102, '2026-08-06'), (102, '2026-08-08'),
(103, '2026-08-10');
GO


/* =====================================================================
   Q1. Customer with the highest balance in each branch
   ===================================================================== */

-- Works: find each branch's MAX, then join back to get the name
SELECT a.branch, a.holder_name, a.balance
FROM dbo.Accounts a
JOIN (SELECT branch, MAX(balance) AS max_balance
      FROM dbo.Accounts
      GROUP BY branch) m
  ON a.branch = m.branch
 AND a.balance = m.max_balance
ORDER BY a.branch;
-- Delhi Arjun Nair 105000.00 | Jaipur Riya Shah 120000.00 | Pune Neha Rao 98000.00

-- Better: rank inside each branch, one pass over the table, ties included
WITH Ranked AS (
    SELECT holder_name, branch, balance,
           DENSE_RANK() OVER (PARTITION BY branch ORDER BY balance DESC) AS rnk
    FROM dbo.Accounts
)
SELECT branch, holder_name, balance
FROM Ranked
WHERE rnk = 1
ORDER BY branch;
-- Delhi Arjun Nair 105000.00 | Jaipur Riya Shah 120000.00 | Pune Neha Rao 98000.00

-- Index that helps on a big table
-- CREATE INDEX IX_Accounts_Branch_Balance ON dbo.Accounts (branch, balance DESC) INCLUDE (holder_name);

-- Trap 1: adding the name to a GROUP BY query
-- SELECT branch, holder_name, MAX(balance) FROM dbo.Accounts GROUP BY branch;
-- Msg 8120: holder_name is invalid in the select list (not in GROUP BY or an aggregate)

-- Trap 2: ROW_NUMBER instead of DENSE_RANK
-- If two customers in one branch share the top balance, ROW_NUMBER keeps only one of them.

-- Trap 3: TOP 1 without a partition gives one row for the whole bank, not one per branch
SELECT TOP 1 holder_name, branch, balance FROM dbo.Accounts ORDER BY balance DESC;
-- Riya Shah Jaipur 120000.00  (only 1 row: wrong for "each branch")

-- Follow-up: second highest balance in each branch (just change rnk = 2)
WITH Ranked AS (
    SELECT holder_name, branch, balance,
           DENSE_RANK() OVER (PARTITION BY branch ORDER BY balance DESC) AS rnk
    FROM dbo.Accounts
)
SELECT branch, holder_name, balance FROM Ranked WHERE rnk = 2 ORDER BY branch;
-- Delhi Simran Kaur 72300.00 | Jaipur Aarav Mehta 85000.00 | Pune Kabir Singh 64500.00
GO


/* =====================================================================
   Q2. Employees who earn more than their own manager
   ===================================================================== */

-- Works (and is the best answer): self join, s = staff, m = manager
SELECT s.staff_name, s.salary,
       m.staff_name AS manager_name,
       m.salary     AS manager_salary
FROM dbo.BankStaff s
JOIN dbo.BankStaff m
  ON s.manager_id = m.staff_id
WHERE s.salary > m.salary
ORDER BY s.staff_id;
-- Vikram 98000.00 Rahul 91000.00 | Ananya 93000.00 Kavya 87000.00

-- Better for a report: show how much more they earn
SELECT s.staff_name, s.salary,
       m.staff_name          AS manager_name,
       m.salary              AS manager_salary,
       s.salary - m.salary   AS earns_more_by
FROM dbo.BankStaff s
JOIN dbo.BankStaff m ON s.manager_id = m.staff_id
WHERE s.salary > m.salary
ORDER BY earns_more_by DESC;
-- Vikram 98000.00 Rahul 91000.00 7000.00 | Ananya 93000.00 Kavya 87000.00 6000.00

-- Another correct way: EXISTS (use it when you only need the staff columns)
SELECT s.staff_name, s.salary
FROM dbo.BankStaff s
WHERE EXISTS (SELECT 1 FROM dbo.BankStaff m
              WHERE m.staff_id = s.manager_id
                AND s.salary > m.salary);
-- Vikram 98000.00 | Ananya 93000.00

-- Trap 1: joining in the wrong direction flips the roles
SELECT s.staff_name AS shown_as_staff, m.staff_name AS shown_as_manager
FROM dbo.BankStaff s
JOIN dbo.BankStaff m ON s.staff_id = m.manager_id
WHERE s.salary > m.salary;
-- Rahul Pooja | Kavya Sameer  (wrong: these are managers earning more than their staff)

-- Trap 2: >= instead of >  ("more than" means strictly greater)

-- Trap 3: Rahul and Kavya have manager_id NULL. The inner join drops them,
-- which is correct here: someone with no manager cannot earn more than their manager.

-- Follow-up: how many people report to each manager
SELECT m.staff_name AS manager_name, COUNT(*) AS team_size
FROM dbo.BankStaff s
JOIN dbo.BankStaff m ON s.manager_id = m.staff_id
GROUP BY m.staff_name;
-- Kavya 2 | Rahul 2
GO


/* =====================================================================
   Q3. Every transaction with the customer name
   ===================================================================== */

-- Most people write: INNER JOIN (silently loses transaction 5004)
SELECT t.txn_id, c.customer_name, t.amount, t.status
FROM dbo.Transactions t
JOIN dbo.Customers c ON t.customer_id = c.customer_id
ORDER BY t.txn_id;
-- 5001 Priya Sharma | 5002 Karan Mehta | 5003 Sana Khan   (3 rows: 5004 is missing)

-- Correct: start FROM Transactions and LEFT JOIN Customers
SELECT t.txn_id,
       ISNULL(c.customer_name, 'Unknown customer') AS customer_name,
       t.amount, t.status
FROM dbo.Transactions t
LEFT JOIN dbo.Customers c ON t.customer_id = c.customer_id
ORDER BY t.txn_id;
-- 5001 Priya Sharma 2500.00 Success | 5002 Karan Mehta 1800.00 Pending
-- 5003 Sana Khan 950.00 Failed      | 5004 Unknown customer 1500.00 Success

-- Trap 1: starting FROM Customers keeps every customer, not every transaction
SELECT t.txn_id, c.customer_name
FROM dbo.Customers c
LEFT JOIN dbo.Transactions t ON t.customer_id = c.customer_id;
-- 5001 | 5002 | 5003   (5004 is lost again)

-- Trap 2: a WHERE on the right table turns the LEFT JOIN back into an INNER JOIN
SELECT t.txn_id, c.customer_name
FROM dbo.Transactions t
LEFT JOIN dbo.Customers c ON t.customer_id = c.customer_id
WHERE c.city <> 'Delhi';
-- 5001 | 5002   (5004 disappears because its city is NULL)
-- Fix: put the condition in the ON clause, or add OR c.city IS NULL

-- Follow-up: find the bad data (transactions with no matching customer)
SELECT t.*
FROM dbo.Transactions t
WHERE NOT EXISTS (SELECT 1 FROM dbo.Customers c WHERE c.customer_id = t.customer_id);
-- 5004 5 1500.00 Success

-- Follow-up: stop this happening in future (fix 5004 first, or this fails)
-- ALTER TABLE dbo.Transactions ADD CONSTRAINT FK_Txn_Customer
--     FOREIGN KEY (customer_id) REFERENCES dbo.Customers (customer_id);
GO


/* =====================================================================
   Q4. Customers who logged in on 5 or more consecutive days
   ===================================================================== */

-- Works: look 4 logins ahead. If that date is exactly 4 days later, it is a 5-day run
WITH Days AS (
    SELECT DISTINCT customer_id, login_date FROM dbo.NetBankingLogins
), Ahead AS (
    SELECT customer_id, login_date,
           LEAD(login_date, 4) OVER (PARTITION BY customer_id ORDER BY login_date) AS fifth_login
    FROM Days
)
SELECT DISTINCT customer_id
FROM Ahead
WHERE fifth_login = DATEADD(DAY, 4, login_date);
-- 101

-- Better: gaps and islands. Date minus row number is the same for every day in a streak
WITH Days AS (
    SELECT DISTINCT customer_id, login_date FROM dbo.NetBankingLogins
), Grouped AS (
    SELECT customer_id, login_date,
           DATEADD(DAY,
                   -ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY login_date),
                   login_date) AS streak_key
    FROM Days
)
SELECT customer_id,
       MIN(login_date) AS streak_start,
       MAX(login_date) AS streak_end,
       COUNT(*)        AS streak_days
FROM Grouped
GROUP BY customer_id, streak_key
HAVING COUNT(*) >= 5
ORDER BY customer_id;
-- 101 2026-08-05 2026-08-09 5

-- See the trick: streak_key for every row
WITH Days AS (
    SELECT DISTINCT customer_id, login_date FROM dbo.NetBankingLogins
)
SELECT customer_id, login_date,
       ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY login_date) AS rn,
       DATEADD(DAY, -ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY login_date), login_date) AS streak_key
FROM Days;
-- 101: every row gets 2026-08-04 (one streak of 5)
-- 102: 2026-08-04, 2026-08-04, 2026-08-05 (streak of 2, then a break)
-- 103: 2026-08-09

-- Trap 1: counting logins is not counting consecutive days
-- SELECT customer_id FROM dbo.NetBankingLogins GROUP BY customer_id HAVING COUNT(*) >= 5;
-- Gives 101 here only by luck. A customer with 5 scattered logins would also pass.

-- Trap 2: two logins on the same day break ROW_NUMBER without DISTINCT
-- INSERT INTO dbo.NetBankingLogins VALUES (101, '2026-08-07');
-- Without DISTINCT the 5-day streak splits into two groups of 3 and 101 disappears.
-- Fix: SELECT DISTINCT first (as above), or use DENSE_RANK instead of ROW_NUMBER.

-- Follow-up: longest streak for every customer
WITH Days AS (
    SELECT DISTINCT customer_id, login_date FROM dbo.NetBankingLogins
), Grouped AS (
    SELECT customer_id,
           DATEADD(DAY, -ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY login_date), login_date) AS streak_key
    FROM Days
), Streaks AS (
    SELECT customer_id, COUNT(*) AS streak_days
    FROM Grouped
    GROUP BY customer_id, streak_key
)
SELECT customer_id, MAX(streak_days) AS longest_streak
FROM Streaks
GROUP BY customer_id
ORDER BY customer_id;
-- 101 5 | 102 2 | 103 1
GO
