# Q101 · Top 5 selling products for each day

**SQL Interview Room** &nbsp;|&nbsp; **Database:** SQL Server (T-SQL) &nbsp;|&nbsp; **Level:** Hard &nbsp;|&nbsp; **Time:** ~15 min

> "We have orders, order items and products. Write a query to find the top 5 selling products for each day of March 2026."

Asked in a data analyst interview. A similar pattern has been publicly reported at Amazon (DataLemur). Independent guide, not affiliated with any company named.

Writing the query is only the start. Then the interviewer keeps asking: why this join, why RANK and not DENSE_RANK, what if the table has 50 million rows. This folder has all 8 follow-ups with the strong answers.

## Files

| File | What it is |
|---|---|
| [Q101_Top_5_Products_Per_Day.pdf](Q101_Top_5_Products_Per_Day.pdf) | 4 pages: the question and table diagram, the 8 follow-ups with strong answers, the query with its run order, the common wrong answer and your score |
| [Q101_Top_5_Products_Per_Day.sql](Q101_Top_5_Products_Per_Day.sql) | Runnable script: creates the `room` tables with data, the answer with its expected result, the no-window-function version and the common wrong answer |

## The 8 follow-ups

1. Go ahead. Where do you start?
2. Why do you need to join these tables?
3. Why INNER JOIN and not LEFT JOIN?
4. Why group by product_id and not product_name?
5. Two products tie. Why RANK and not DENSE_RANK?
6. Orders has 50 million rows. It's slow. What now?
7. Can you do it without a window function?
8. Now top 5 per day for each category.

Answer all 8 out loud before you open page 2 of the PDF.

## How to practise

1. Open SQL Server Management Studio (SSMS).
2. Run the top of the `.sql` script to create the tables in the `room` schema.
3. Write your own query first, then compare it with the expected result in the script.
4. Read the PDF for the follow-ups, the trap and the 30-second answer.

<div align="center">

### Interview kits: SQL Server, Power BI and Data Engineering

<a href="https://wa.me/919079622142?text=Hi%20Deepankar%20Sir%2C%20I%20saw%20your%20GitHub%20page%20and%20want%20details%20of%20the%20interview%20kits%20%28SQL%2C%20Power%20BI%2C%20Data%20Engineering%29."><img src="../../assets/interview-kits-banner.png" alt="Ask about the SQL Server, Power BI and Data Engineering interview kits on WhatsApp" width="760"></a>

**[Ask about the kits on WhatsApp](https://wa.me/919079622142?text=Hi%20Deepankar%20Sir%2C%20I%20saw%20your%20GitHub%20page%20and%20want%20details%20of%20the%20interview%20kits%20%28SQL%2C%20Power%20BI%2C%20Data%20Engineering%29.)**

</div>

---

<div align="center">

### Book a 1:1 mock interview

<a href="https://wa.me/919079622142?text=Hi%20Deepankar%20Sir%2C%20I%20saw%20your%20SQL%20interview%20questions%20on%20GitHub%20and%20want%20to%20book%20a%20mock%20interview."><img src="../../assets/mock-interview-banner.png" alt="Book a mock interview with Deepankar Sir on WhatsApp" width="760"></a>

**[Message Deepankar Sir on WhatsApp](https://wa.me/919079622142?text=Hi%20Deepankar%20Sir%2C%20I%20saw%20your%20SQL%20interview%20questions%20on%20GitHub%20and%20want%20to%20book%20a%20mock%20interview.)**

</div>

---

**Data with Deepankar** &nbsp;|&nbsp; Instagram [@datawithdeepankar](https://www.instagram.com/datawithdeepankar/) &nbsp;|&nbsp; YouTube: Deepankar Pathak
