/* =====================================================================
   Data with Deepankar | SQL Server Interview Kit
   Reel drop: 2026-11-28 | Fintech | 30 LPA round
   Q1: 3 failed transactions inside ANY 10-minute window
   Q2: transactions on 3 or more CONSECUTIVE days
   Run top to bottom in SQL Server Management Studio.
   ===================================================================== */

IF OBJECT_ID('dbo.Transactions', 'U') IS NOT NULL DROP TABLE dbo.Transactions;

CREATE TABLE dbo.Transactions (
  TxnID     INT PRIMARY KEY,
  AccountID INT,
  Amount    INT,
  Status    VARCHAR(10),
  TxnTime   DATETIME2
);

INSERT INTO dbo.Transactions VALUES
-- Q1 data: failed payments on 20 Nov 2026
(1,101,500,'FAILED','2026-11-20 10:00'),(2,101,500,'FAILED','2026-11-20 10:04'),
(3,101,500,'FAILED','2026-11-20 10:08'),(4,102,900,'FAILED','2026-11-20 09:00'),
(5,102,900,'FAILED','2026-11-20 09:07'),(6,102,900,'FAILED','2026-11-20 09:15'),
(7,103,250,'FAILED','2026-11-20 11:00'),(8,103,250,'FAILED','2026-11-20 11:02'),
(9,103,250,'SUCCESS','2026-11-20 11:03'),(10,103,250,'FAILED','2026-11-20 11:06'),
(11,104,700,'FAILED','2026-11-20 08:00'),(12,104,700,'FAILED','2026-11-20 08:40'),
(13,104,700,'FAILED','2026-11-20 09:30'),(14,104,700,'FAILED','2026-11-20 10:20'),
-- Q2 data: daily activity, 1 to 6 Nov 2026
(15,201,300,'SUCCESS','2026-11-01 09:10'),(16,201,120,'SUCCESS','2026-11-02 13:00'),
(17,201,80,'SUCCESS','2026-11-02 18:45'),(18,201,400,'SUCCESS','2026-11-03 10:00'),
(19,202,150,'SUCCESS','2026-11-01 12:00'),(20,202,150,'SUCCESS','2026-11-02 12:00'),
(21,202,150,'SUCCESS','2026-11-04 12:00'),(22,202,150,'SUCCESS','2026-11-05 12:00'),
(23,203,60,'SUCCESS','2026-11-03 08:00'),(24,203,60,'SUCCESS','2026-11-04 08:00'),
(25,203,60,'SUCCESS','2026-11-05 08:00'),(26,203,60,'SUCCESS','2026-11-06 08:00');


/* ---------------------------------------------------------------------
   Q1. Find accounts with 3 FAILED transactions inside ANY 10-minute window
   --------------------------------------------------------------------- */

-- The trap: counting ignores time. This flags all four accounts.
SELECT AccountID, COUNT(*) AS Failed
FROM dbo.Transactions
WHERE Status = 'FAILED'
GROUP BY AccountID
HAVING COUNT(*) >= 3;
-- 101 | 3
-- 102 | 3
-- 103 | 3
-- 104 | 4

-- Works: self-join (compares every failure with later failures)
SELECT DISTINCT a.AccountID
FROM dbo.Transactions a
JOIN dbo.Transactions b
  ON b.AccountID = a.AccountID
 AND b.Status = 'FAILED'
 AND b.TxnTime >= a.TxnTime
 AND b.TxnTime <= DATEADD(MINUTE, 10, a.TxnTime)
WHERE a.Status = 'FAILED'
GROUP BY a.AccountID, a.TxnID
HAVING COUNT(*) >= 3;
-- 101
-- 103

-- Better: LAG looks back two failed rows, then measure the gap
WITH f AS (
  SELECT AccountID, TxnTime,
         LAG(TxnTime, 2) OVER (PARTITION BY AccountID ORDER BY TxnTime) AS Prev2
  FROM dbo.Transactions
  WHERE Status = 'FAILED'          -- filter BEFORE the window
)
SELECT DISTINCT AccountID
FROM f
WHERE DATEDIFF(SECOND, Prev2, TxnTime) <= 600;
-- 101
-- 103

-- Twist: when did each burst start and end?
WITH f AS (
  SELECT AccountID, TxnTime,
         LAG(TxnTime, 2) OVER (PARTITION BY AccountID ORDER BY TxnTime) AS Prev2
  FROM dbo.Transactions
  WHERE Status = 'FAILED'
)
SELECT AccountID, Prev2 AS BurstStart, TxnTime AS BurstEnd
FROM f
WHERE DATEDIFF(SECOND, Prev2, TxnTime) <= 600;
-- 101 | 2026-11-20 10:00 | 2026-11-20 10:08
-- 103 | 2026-11-20 11:00 | 2026-11-20 11:06


/* ---------------------------------------------------------------------
   Q2. Find accounts with transactions on 3 or more CONSECUTIVE days
   --------------------------------------------------------------------- */

-- Works for exactly 3 days: self-join on day + 1 and day + 2
WITH d AS (
  SELECT DISTINCT AccountID, CAST(TxnTime AS DATE) AS TxnDay
  FROM dbo.Transactions
)
SELECT DISTINCT d1.AccountID
FROM d d1
JOIN d d2 ON d2.AccountID = d1.AccountID AND d2.TxnDay = DATEADD(DAY, 1, d1.TxnDay)
JOIN d d3 ON d3.AccountID = d1.AccountID AND d3.TxnDay = DATEADD(DAY, 2, d1.TxnDay);
-- 201
-- 203

-- Better: gaps and islands (date minus ROW_NUMBER is constant inside a streak)
WITH d AS (
  SELECT DISTINCT AccountID, CAST(TxnTime AS DATE) AS TxnDay   -- DISTINCT is the trap
  FROM dbo.Transactions
),
g AS (
  SELECT AccountID, TxnDay,
         DATEADD(DAY, -ROW_NUMBER() OVER (PARTITION BY AccountID ORDER BY TxnDay), TxnDay) AS Grp
  FROM d
)
SELECT AccountID, MIN(TxnDay) AS StreakStart, MAX(TxnDay) AS StreakEnd, COUNT(*) AS Days
FROM g
GROUP BY AccountID, Grp
HAVING COUNT(*) >= 3;
-- 201 | 2026-11-01 | 2026-11-03 | 3
-- 203 | 2026-11-03 | 2026-11-06 | 4

-- Twist: longest streak per account
WITH d AS (
  SELECT DISTINCT AccountID, CAST(TxnTime AS DATE) AS TxnDay
  FROM dbo.Transactions
),
g AS (
  SELECT AccountID,
         DATEADD(DAY, -ROW_NUMBER() OVER (PARTITION BY AccountID ORDER BY TxnDay), TxnDay) AS Grp
  FROM d
),
s AS (
  SELECT AccountID, COUNT(*) AS Days FROM g GROUP BY AccountID, Grp
)
SELECT AccountID, MAX(Days) AS LongestStreak
FROM s
GROUP BY AccountID;
-- 101 | 1, 102 | 1, 103 | 1, 104 | 1, 201 | 3, 202 | 2, 203 | 4
