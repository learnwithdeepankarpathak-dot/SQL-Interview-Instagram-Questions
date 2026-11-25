/* =====================================================================
   Accenture SQL Interview Questions | Data Analyst (0-2 years)
   4 questions with setup, solutions, traps and follow-ups
   SQL Server (T-SQL) | Data with Deepankar
   Instagram: @datawithdeepankar | YouTube: Deepankar Pathak
   ---------------------------------------------------------------------
   How to use: run the SETUP block once, then run each question block.
   Expected results are written in comments under every query.
   ===================================================================== */

IF DB_ID('DWD_Accenture') IS NULL
    CREATE DATABASE DWD_Accenture;
GO
USE DWD_Accenture;
GO

/* ---------------------------------------------------------------------
   SETUP: tables and data
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS dbo.Orders;
DROP TABLE IF EXISTS dbo.Students;
DROP TABLE IF EXISTS dbo.Player_Runs;
DROP TABLE IF EXISTS dbo.Gym_Visits;
DROP TABLE IF EXISTS dbo.Gym_Members;
GO

CREATE TABLE dbo.Orders (
    Order_ID   INT PRIMARY KEY,
    City       VARCHAR(50),
    Restaurant VARCHAR(50),
    Amount     DECIMAL(10,2)
);
INSERT INTO dbo.Orders VALUES
(1, 'Jaipur', 'Pizza Hub',     850.00),
(2, 'Delhi',  'Biryani House', 620.00),
(3, 'Jaipur', 'Chai Point',    240.00),
(4, 'Mumbai', 'Pav Bhaji Co',  410.00),
(5, 'Delhi',  'Pizza Hub',     990.00),
(6, 'Pune',   'Dosa Corner',   350.00),
(7, 'Mumbai', 'Biryani House', 780.00);

CREATE TABLE dbo.Students (
    Student_ID   INT PRIMARY KEY,
    Student_Name VARCHAR(50),
    Class        VARCHAR(10),
    Marks        DECIMAL(5,2)
);
INSERT INTO dbo.Students VALUES
(1, 'Aarav',  '10A', 72),
(2, 'Diya',   '10A', 88),
(3, 'Kabir',  '10B', 65),
(4, 'Meera',  '10B', 91),
(5, 'Rohan',  '10C', 78),
(6, 'Isha',   '10C', 84),
(7, 'Vivaan', '10A', 80);

CREATE TABLE dbo.Player_Runs (
    Player_ID   INT PRIMARY KEY,
    Player_Name VARCHAR(50),
    Team        VARCHAR(20),
    Runs        INT
);
INSERT INTO dbo.Player_Runs VALUES
(1, 'Arjun',  'Lions',  78),
(2, 'Kunal',  'Lions',  95),
(3, 'Neha',   'Lions',  78),
(4, 'Sahil',  'Tigers', 64),
(5, 'Tanya',  'Tigers', 88),
(6, 'Ritika', 'Tigers', 88),
(7, 'Manav',  'Eagles', 55);

CREATE TABLE dbo.Gym_Members (
    Member_ID   INT PRIMARY KEY,
    Member_Name VARCHAR(50)
);
CREATE TABLE dbo.Gym_Visits (
    Visit_ID   INT PRIMARY KEY,
    Member_ID  INT,
    Visit_Date DATE
);
INSERT INTO dbo.Gym_Members VALUES
(1, 'Aman'), (2, 'Pooja'), (3, 'Nikhil'), (4, 'Sana'), (5, 'Rahul');

-- Dates are relative to today, so the answer stays the same whenever you run it
INSERT INTO dbo.Gym_Visits VALUES
(1, 1, DATEADD(DAY, -10,  CAST(GETDATE() AS DATE))),
(2, 1, DATEADD(DAY, -200, CAST(GETDATE() AS DATE))),
(3, 2, DATEADD(DAY, -150, CAST(GETDATE() AS DATE))),
(4, 3, DATEADD(DAY, -45,  CAST(GETDATE() AS DATE))),
(5, 3, DATEADD(DAY, -5,   CAST(GETDATE() AS DATE))),
(6, 4, DATEADD(DAY, -120, CAST(GETDATE() AS DATE)));
GO


/* =====================================================================
   Q1. Total order value for each city, highest first
   ===================================================================== */

-- Works (and this is already the best query for this question)
SELECT City,
       SUM(Amount) AS Total_Order_Value
FROM dbo.Orders
GROUP BY City
ORDER BY Total_Order_Value DESC;
-- Delhi 1610.00 | Mumbai 1190.00 | Jaipur 1090.00 | Pune 350.00

-- Better for real reports: order count, share of total, stable ordering
SELECT City,
       COUNT(*)                                             AS Orders_Count,
       SUM(Amount)                                          AS Total_Order_Value,
       CAST(100.0 * SUM(Amount) / SUM(SUM(Amount)) OVER ()
            AS DECIMAL(5,2))                                AS Share_Pct
FROM dbo.Orders
GROUP BY City
ORDER BY Total_Order_Value DESC, City;
-- Delhi 2 1610.00 37.97 | Mumbai 2 1190.00 28.07 | Jaipur 2 1090.00 25.71 | Pune 1 350.00 8.25

-- Index that helps on a big table (covering index for GROUP BY City)
-- CREATE INDEX IX_Orders_City ON dbo.Orders (City) INCLUDE (Amount);

-- Trap: selecting a column that is not grouped
-- SELECT City, Restaurant, SUM(Amount) FROM dbo.Orders GROUP BY City;
-- Msg 8120: Restaurant is invalid in the select list (not in GROUP BY or an aggregate)

-- Follow-up: only cities with total above 1000 (HAVING, not WHERE)
SELECT City, SUM(Amount) AS Total_Order_Value
FROM dbo.Orders
GROUP BY City
HAVING SUM(Amount) > 1000
ORDER BY Total_Order_Value DESC;
-- Delhi 1610.00 | Mumbai 1190.00 | Jaipur 1090.00

-- Follow-up: city totals plus a grand total row
SELECT ISNULL(City, 'Grand Total') AS City, SUM(Amount) AS Total_Order_Value
FROM dbo.Orders
GROUP BY ROLLUP (City);
-- ... plus Grand Total 4240.00
GO


/* =====================================================================
   Q2. Students who scored more than their own class average
   ===================================================================== */

-- Works: correlated subquery
SELECT Student_Name, Class, Marks
FROM dbo.Students s
WHERE Marks > (SELECT AVG(Marks)
               FROM dbo.Students
               WHERE Class = s.Class);
-- Diya 10A 88.00 | Meera 10B 91.00 | Isha 10C 84.00

-- Better: window function, one pass, and it shows the class average too
WITH Class_Stats AS (
    SELECT Student_Name, Class, Marks,
           CAST(AVG(Marks) OVER (PARTITION BY Class) AS DECIMAL(5,2)) AS Class_Avg
    FROM dbo.Students
)
SELECT Student_Name, Class, Marks, Class_Avg, Marks - Class_Avg AS Above_By
FROM Class_Stats
WHERE Marks > Class_Avg;
-- Diya 10A 88.00 80.00 8.00 | Meera 10B 91.00 78.00 13.00 | Isha 10C 84.00 81.00 3.00

-- Index that helps on a big table
-- CREATE INDEX IX_Students_Class ON dbo.Students (Class) INCLUDE (Marks, Student_Name);

-- Trap 1: comparing with the overall average instead of the class average
SELECT Student_Name FROM dbo.Students
WHERE Marks > (SELECT AVG(Marks) FROM dbo.Students);
-- Diya, Meera, Isha, Vivaan  (wrong: Vivaan is NOT above the 10A average of 80)

-- Trap 2: AVG on an INT column drops the decimals
SELECT AVG(x) AS Int_Avg, AVG(x * 1.0) AS Real_Avg
FROM (VALUES (70), (75)) AS t(x);
-- Int_Avg 72 | Real_Avg 72.500000

-- Trap 3: a window function cannot go in WHERE
-- SELECT * FROM dbo.Students WHERE Marks > AVG(Marks) OVER (PARTITION BY Class);
-- Msg 4108: Windowed functions can only appear in the SELECT or ORDER BY clauses.

-- Follow-up: topper of each class
SELECT Class, Student_Name, Marks
FROM (SELECT *, RANK() OVER (PARTITION BY Class ORDER BY Marks DESC) AS rnk
      FROM dbo.Students) x
WHERE rnk = 1;
-- 10A Diya 88.00 | 10B Meera 91.00 | 10C Isha 84.00
GO


/* =====================================================================
   Q3. Players with the second highest runs in each team
   ===================================================================== */

-- Works: MAX below MAX (good only for the 2nd highest)
SELECT p.Team, p.Player_Name, p.Runs
FROM dbo.Player_Runs p
WHERE p.Runs = (SELECT MAX(x.Runs)
                FROM dbo.Player_Runs x
                WHERE x.Team = p.Team
                  AND x.Runs < (SELECT MAX(y.Runs)
                                FROM dbo.Player_Runs y
                                WHERE y.Team = p.Team));
-- Lions Arjun 78 | Lions Neha 78 | Tigers Sahil 64

-- Better: DENSE_RANK, handles ties and works for any N
DECLARE @N INT = 2;
WITH Ranked AS (
    SELECT Team, Player_Name, Runs,
           DENSE_RANK() OVER (PARTITION BY Team ORDER BY Runs DESC) AS rnk
    FROM dbo.Player_Runs
)
SELECT Team, Player_Name, Runs AS Nth_Highest_Runs
FROM Ranked
WHERE rnk = @N;
-- @N = 2: Lions Arjun 78 | Lions Neha 78 | Tigers Sahil 64
-- Cross question: set @N = 5 for the 5th highest in each team

-- Index that removes the Sort operator for the window function
-- CREATE INDEX IX_PlayerRuns_Team_Runs ON dbo.Player_Runs (Team, Runs DESC) INCLUDE (Player_Name);

-- Why DENSE_RANK: compare all three ranking functions
SELECT Team, Player_Name, Runs,
       ROW_NUMBER() OVER (PARTITION BY Team ORDER BY Runs DESC, Player_ID) AS row_num,
       RANK()       OVER (PARTITION BY Team ORDER BY Runs DESC)            AS rnk,
       DENSE_RANK() OVER (PARTITION BY Team ORDER BY Runs DESC)            AS dense_rnk
FROM dbo.Player_Runs
ORDER BY Team, Runs DESC, Player_ID;
-- Tigers: Tanya 88 (1,1,1) | Ritika 88 (2,1,1) | Sahil 64 (3,3,2)
-- ROW_NUMBER = 2 picks Ritika (wrong), RANK = 2 finds nobody, DENSE_RANK = 2 finds Sahil (right)

-- Trap: filtering on the alias at the same level
-- SELECT Team, Runs, DENSE_RANK() OVER (PARTITION BY Team ORDER BY Runs DESC) AS rnk
-- FROM dbo.Player_Runs WHERE rnk = 2;
-- Msg 207: Invalid column name 'rnk'.

-- Follow-up: 5th highest distinct runs across ALL players (no window function)
SELECT DISTINCT Runs
FROM dbo.Player_Runs
ORDER BY Runs DESC
OFFSET 4 ROWS FETCH NEXT 1 ROWS ONLY;
-- 55

-- Follow-up: show every team, NULL when the team has no 2nd highest
WITH Ranked AS (
    SELECT Team, Player_Name, Runs,
           DENSE_RANK() OVER (PARTITION BY Team ORDER BY Runs DESC) AS rnk
    FROM dbo.Player_Runs
)
SELECT t.Team, r.Player_Name, r.Runs
FROM (SELECT DISTINCT Team FROM dbo.Player_Runs) t
LEFT JOIN Ranked r ON r.Team = t.Team AND r.rnk = 2;
-- Eagles NULL NULL | Lions Arjun 78 | Lions Neha 78 | Tigers Sahil 64
GO


/* =====================================================================
   Q4. Gym members who haven't visited in the last 3 months
   ===================================================================== */

-- Works: LEFT JOIN with the date filter in ON, then keep the misses
SELECT m.Member_ID, m.Member_Name
FROM dbo.Gym_Members m
LEFT JOIN dbo.Gym_Visits v
       ON v.Member_ID  = m.Member_ID
      AND v.Visit_Date >= DATEADD(MONTH, -3, CAST(GETDATE() AS DATE))
WHERE v.Visit_ID IS NULL;
-- 2 Pooja | 4 Sana | 5 Rahul

-- Better: NOT EXISTS (stops at the first recent visit, safe with NULLs, no duplicates)
SELECT m.Member_ID, m.Member_Name
FROM dbo.Gym_Members m
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Gym_Visits v
    WHERE v.Member_ID  = m.Member_ID
      AND v.Visit_Date >= DATEADD(MONTH, -3, CAST(GETDATE() AS DATE))
);
-- 2 Pooja | 4 Sana | 5 Rahul

-- Index that turns the check into a seek
-- CREATE INDEX IX_GymVisits_Member_Date ON dbo.Gym_Visits (Member_ID, Visit_Date);

-- Trap 1: date filter in WHERE turns the LEFT JOIN into an INNER JOIN
SELECT m.Member_ID, m.Member_Name
FROM dbo.Gym_Members m
LEFT JOIN dbo.Gym_Visits v ON v.Member_ID = m.Member_ID
WHERE v.Visit_Date >= DATEADD(MONTH, -3, CAST(GETDATE() AS DATE))
  AND v.Visit_ID IS NULL;
-- (0 rows)  wrong

-- Trap 2: "has an old visit" is not the same as "no recent visit"
SELECT DISTINCT m.Member_ID, m.Member_Name
FROM dbo.Gym_Members m
LEFT JOIN dbo.Gym_Visits v ON v.Member_ID = m.Member_ID
WHERE v.Visit_Date < DATEADD(MONTH, -3, CAST(GETDATE() AS DATE))
   OR v.Visit_ID IS NULL;
-- 1 Aman | 2 Pooja | 4 Sana | 5 Rahul  (wrong: Aman came 10 days ago)

-- Trap 3: DATEDIFF(MONTH) counts calendar boundaries, not real months
SELECT DATEDIFF(MONTH, '2026-08-31', '2026-11-01') AS Months_Diff;
-- 3  (only 62 days apart)

-- Trap 4: NOT IN returns nothing if the subquery has a NULL
-- INSERT INTO dbo.Gym_Visits VALUES (7, NULL, CAST(GETDATE() AS DATE));
-- SELECT Member_Name FROM dbo.Gym_Members
-- WHERE Member_ID NOT IN (SELECT Member_ID FROM dbo.Gym_Visits
--                         WHERE Visit_Date >= DATEADD(MONTH, -3, CAST(GETDATE() AS DATE)));
-- (0 rows)  that single NULL makes every NOT IN check UNKNOWN

-- Follow-up: show the last visit date, 'Never' for members with no visits
SELECT m.Member_ID, m.Member_Name,
       ISNULL(CONVERT(VARCHAR(10), MAX(v.Visit_Date), 23), 'Never') AS Last_Visit
FROM dbo.Gym_Members m
LEFT JOIN dbo.Gym_Visits v ON v.Member_ID = m.Member_ID
GROUP BY m.Member_ID, m.Member_Name
HAVING MAX(v.Visit_Date) < DATEADD(MONTH, -3, CAST(GETDATE() AS DATE))
    OR MAX(v.Visit_Date) IS NULL;
-- Run on 25-Nov-2026: 2 Pooja 2026-06-28 | 4 Sana 2026-07-28 | 5 Rahul Never
GO
