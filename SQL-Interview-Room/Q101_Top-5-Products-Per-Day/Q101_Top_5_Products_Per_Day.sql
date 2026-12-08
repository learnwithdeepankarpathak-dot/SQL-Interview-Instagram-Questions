/* =====================================================================
   Data with Deepankar | SQL Server Interview Kit | SQL Interview Room
   Q101: Top 5 selling products for each day of March 2026
   Run top to bottom in SQL Server Management Studio (SQL Server 2016+).
   The tables live in their own schema, room, so they never clash
   with tables you already have. Always write room.orders, not orders.

   Preparing for a data interview? Ask Deepankar Sir about the
   SQL Server, Power BI and Data Engineering interview kits:
   https://wa.me/919079622142?text=Hi%20Deepankar%20Sir%2C%20I%20saw%20your%20GitHub%20page%20and%20want%20details%20of%20the%20interview%20kits%20%28SQL%2C%20Power%20BI%2C%20Data%20Engineering%29.
   ===================================================================== */

IF SCHEMA_ID('room') IS NULL EXEC('CREATE SCHEMA room');
GO

DROP TABLE IF EXISTS room.order_items;
DROP TABLE IF EXISTS room.orders;
DROP TABLE IF EXISTS room.products;
DROP TABLE IF EXISTS room.customers;

CREATE TABLE room.customers (
  customer_id   INT PRIMARY KEY,
  customer_name VARCHAR(60) NOT NULL,
  city          VARCHAR(40)
);

CREATE TABLE room.products (
  product_id   INT PRIMARY KEY,
  product_name VARCHAR(60) NOT NULL,
  category     VARCHAR(30),
  price        DECIMAL(10,2)
);

CREATE TABLE room.orders (
  order_id    INT PRIMARY KEY,
  customer_id INT REFERENCES room.customers(customer_id),
  order_date  DATETIME2(0)
);

CREATE TABLE room.order_items (
  order_id   INT REFERENCES room.orders(order_id),
  product_id INT REFERENCES room.products(product_id),
  quantity   INT,
  unit_price DECIMAL(10,2),
  PRIMARY KEY (order_id, product_id)
);

INSERT INTO room.customers VALUES
(1,'Asha Verma','Jaipur'),
(2,'Ravi Kumar','Pune'),
(3,'Meera Shah','Jaipur'),
(4,'Kiran Rao','Pune'),
(5,'Neha Gupta','Delhi'),
(6,'Arjun Mehta','Mumbai');

INSERT INTO room.products VALUES
(11,'Masala Chai Pack','Grocery',250),
(12,'Steel Bottle','Kitchen',450),
(13,'iPad','Electronics',35000),
(14,'Galaxy Pad','Electronics',28000),
(15,'Cotton Kurta','Fashion',900),
(16,'Yoga Mat','Fitness',700),
(17,'Spice Box','Kitchen',600),
(18,'Earbuds','Electronics',2500),
(19,'Resistance Band','Fitness',700);

INSERT INTO room.orders VALUES
(999,5,'2026-02-26 17:45'),
(1000,3,'2026-02-27 18:20'),
(1001,1,'2026-03-01 09:12'),
(1002,2,'2026-03-01 11:40'),
(1003,3,'2026-03-01 16:05'),
(1004,1,'2026-03-01 19:30'),
(1005,4,'2026-03-02 10:02'),
(1006,2,'2026-03-02 13:25');

INSERT INTO room.order_items VALUES
(999,19,2,700),
(999,17,2,600),
(1000,13,1,35000),
(1000,18,1,2500),
(1001,11,3,250),
(1001,12,1,450),
(1002,13,2,35000),
(1002,11,1,250),
(1003,14,2,28000),
(1003,15,1,900),
(1003,16,1,700),
(1004,12,1,450),
(1004,16,1,700),
(1005,13,4,35000),
(1005,11,2,250),
(1006,15,2,900);
GO


/* ---------------------------------------------------------------------
   Q101. "We have orders, order items and products. Write a query to find
          the top 5 selling products for each day of March 2026."
   Try it yourself first, then answer the 8 follow-ups in the PDF.
   --------------------------------------------------------------------- */

-- The strong answer: aggregate per day and product, RANK inside each day
WITH daily AS (
  SELECT CAST(o.order_date AS DATE) AS sale_day, oi.product_id,
         SUM(oi.quantity) AS units_sold
  FROM room.orders o
  JOIN room.order_items oi ON oi.order_id = o.order_id
  WHERE o.order_date >= '2026-03-01' AND o.order_date < '2026-04-01'
  GROUP BY CAST(o.order_date AS DATE), oi.product_id
), ranked AS (
  SELECT *, RANK() OVER (PARTITION BY sale_day ORDER BY units_sold DESC) AS rnk
  FROM daily
)
SELECT r.sale_day, p.product_name, r.units_sold, r.rnk
FROM ranked r
JOIN room.products p ON p.product_id = r.product_id
WHERE r.rnk <= 5
ORDER BY r.sale_day, r.rnk, p.product_name;
/* Expected result (8 rows):
   sale_day    product_name      units_sold  rnk
   2026-03-01  Masala Chai Pack  4           1
   2026-03-01  Galaxy Pad        2           2
   2026-03-01  iPad              2           2
   2026-03-01  Steel Bottle      2           2
   2026-03-01  Yoga Mat          2           2
   2026-03-02  iPad              4           1
   2026-03-02  Cotton Kurta      2           2
   2026-03-02  Masala Chai Pack  2           2
   Cotton Kurta on 1 March has 1 unit, rank 6, so it is left out. */


-- Round 7: the same result without a window function (CROSS APPLY + TOP WITH TIES)
SELECT d.sale_day, t.product_name, t.units_sold
FROM (SELECT DISTINCT CAST(order_date AS DATE) AS sale_day
      FROM room.orders
      WHERE order_date >= '2026-03-01' AND order_date < '2026-04-01') d
CROSS APPLY (SELECT TOP 5 WITH TIES p.product_name, SUM(oi.quantity) AS units_sold
             FROM room.orders o
             JOIN room.order_items oi ON oi.order_id = o.order_id
             JOIN room.products p ON p.product_id = oi.product_id
             WHERE o.order_date >= d.sale_day
               AND o.order_date <  DATEADD(DAY, 1, d.sale_day)
             GROUP BY p.product_id, p.product_name
             ORDER BY SUM(oi.quantity) DESC) t
ORDER BY d.sale_day, t.units_sold DESC, t.product_name;
-- Expected: the same 8 products and units as above.


-- The answer most candidates write (WRONG): one top 5 for all the data, not per day
SELECT TOP 5 p.product_name, SUM(oi.quantity) AS units
FROM room.orders o
JOIN room.order_items oi ON oi.order_id = o.order_id
JOIN room.products p     ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY units DESC;
/* Returns iPad 7, Masala Chai Pack 6, Cotton Kurta 3, then any 2 of the five
   products tied on 2 units. February is included and there is no day at all. */


-- Round 6: indexes that help on a big orders table
-- CREATE INDEX IX_orders_order_date ON room.orders(order_date);
-- CREATE INDEX IX_order_items_order ON room.order_items(order_id) INCLUDE (product_id, quantity);


/* =====================================================================
   Liked this question? There are 3 interview kits from Data with Deepankar:
   - SQL Server: 130 questions in 6 books, the SQL Interview Room,
     a practice database and an answer checker for SSMS
   - Power BI: 135 questions, 25 industry scenarios, 8 mock interviews
   - Data Engineering: 90+ questions with real-world use cases
   Ask about any kit or book a 1:1 mock interview with Deepankar Sir:
   https://wa.me/919079622142
   Instagram @datawithdeepankar | YouTube: Deepankar Pathak
   ===================================================================== */
