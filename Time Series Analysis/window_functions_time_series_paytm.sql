/* =====================================================================
   PROJECT: Payment Transaction Analysis (2019 - 2020)
   Tables : fact_transaction_2019, fact_transaction_2020, dim_scenario
   Rule   : status_id = 1 means a successful transaction
   ===================================================================== */


/* =====================================================================
   PART A. TRANSACTION ANALYSIS
   ===================================================================== */

-- ---------------------------------------------------------------------
-- Task A1: Count successful transactions for each month in 2019.
-- ---------------------------------------------------------------------
SELECT MONTH(transaction_time) AS month
    , COUNT(transaction_id)    AS num_success_trans
FROM fact_transaction_2019
WHERE status_id = 1
GROUP BY MONTH(transaction_time);

-- ---------------------------------------------------------------------
-- Task A2: Count successful transactions for each month in 2019 and 2020.
--          Show each month's share (%) of its year.
-- ---------------------------------------------------------------------
WITH table_trans AS (
    SELECT YEAR(transaction_time)   AS year
        , MONTH(transaction_time)   AS month
        , COUNT(transaction_id)     AS num_success_trans
    FROM (SELECT * FROM fact_transaction_2019
          UNION
          SELECT * FROM fact_transaction_2020) t
    WHERE status_id = 1
    GROUP BY YEAR(transaction_time), MONTH(transaction_time)
)
, total_trans AS (
    SELECT *
        , SUM(num_success_trans) OVER (PARTITION BY year) AS total_trans_year
    FROM table_trans
)
SELECT *
    , FORMAT((num_success_trans * 1.0 / total_trans_year), 'p') AS pct
FROM total_trans
ORDER BY year, month;

-- ---------------------------------------------------------------------
-- Task A3: Find the top 3 months with the most failed transactions
--          in each year (2019, 2020).
-- ---------------------------------------------------------------------
WITH table_trans AS (
    SELECT YEAR(transaction_time)   AS year
        , MONTH(transaction_time)   AS month
        , COUNT(transaction_id)     AS num_failed_trans
        , RANK() OVER (PARTITION BY YEAR(transaction_time)
                       ORDER BY COUNT(transaction_id) DESC) AS rnk
    FROM (SELECT * FROM fact_transaction_2019
          UNION
          SELECT * FROM fact_transaction_2020) t
    WHERE t.status_id != 1            -- failed transactions
    GROUP BY YEAR(transaction_time), MONTH(transaction_time)
)
SELECT *
FROM table_trans
WHERE rnk < 4; -- top 3

-- ---------------------------------------------------------------------
-- Task A4: Calculate the average number of days between two payments
--          for each Telco customer in 2019 (successful payments only).
-- ---------------------------------------------------------------------

-- Way 1: JOIN + LAG, then GROUP BY
-- Step 1: Join tables, filter data, get the previous transaction time with LAG
WITH table_time AS (
    SELECT customer_id, transaction_id, transaction_time
        , start_time = LAG(transaction_time, 1)
                       OVER (PARTITION BY customer_id
                             ORDER BY transaction_time ASC)
    FROM fact_transaction_2019 AS fact_19
    JOIN dim_scenario AS sce
        ON fact_19.scenario_id = sce.scenario_id
    WHERE status_id = 1 AND category = 'Telco'
)
-- Step 2: Calculate the number of days between two transactions
, table_gap_day AS (
    SELECT *
        , DATEDIFF(day, start_time, transaction_time) AS gap_day
    FROM table_time
)
-- Step 3: Take the average for each customer
SELECT customer_id
    , AVG(gap_day) AS avg_gap_day
FROM table_gap_day
GROUP BY customer_id;

-- Way 2: Use a window function for the average too
WITH number_success_trans_telco AS (
    SELECT transaction_id
        , customer_id
        , fact_19.scenario_id
        , transaction_type
        , category
        , transaction_time
    FROM fact_transaction_2019 AS fact_19
    LEFT JOIN dim_scenario AS sce
        ON fact_19.scenario_id = sce.scenario_id
    WHERE status_id = 1
        AND category = 'Telco'
)
, previous_date AS (
    SELECT *
        , COUNT(transaction_id) OVER (PARTITION BY customer_id) AS number_trans_per_customer
        , LAG(transaction_time, 1) OVER (PARTITION BY customer_id
                                         ORDER BY transaction_time ASC) AS previous_date
    FROM number_success_trans_telco
)
, gap AS (
    SELECT customer_id
        , number_trans_per_customer
        , transaction_time
        , previous_date
        , DATEDIFF(day, previous_date, transaction_time) AS gap_day
    FROM previous_date
)
SELECT DISTINCT customer_id
    , AVG(gap_day) OVER (PARTITION BY customer_id) AS avg_gap_day   -- window function
FROM gap
ORDER BY customer_id ASC;


/* =====================================================================
   PART B. BILLING TIME SERIES
   ===================================================================== */

-- ---------------------------------------------------------------------
-- Task B1: Count successful Billing transactions for each month
--          in 2019 - 2020.
-- ---------------------------------------------------------------------
SELECT YEAR(t.transaction_time)  AS year
    , MONTH(t.transaction_time)  AS month
    , CONVERT(varchar(6), t.transaction_time, 112) AS time_calendar   -- format yyyyMM
    -- , FORMAT(t.transaction_time, 'yyyyMM') AS time_calendar        -- another way
    , COUNT(t.transaction_id)    AS num_trans
FROM (SELECT * FROM fact_transaction_2019
      UNION
      SELECT * FROM fact_transaction_2020) t
LEFT JOIN dim_scenario sce ON t.scenario_id = sce.scenario_id
WHERE t.status_id = 1               -- successful
    AND sce.category = 'Billing'    -- billing
GROUP BY YEAR(t.transaction_time), MONTH(t.transaction_time)
    , CONVERT(varchar(6), t.transaction_time, 112)
ORDER BY year, month;

-- ---------------------------------------------------------------------
-- Task B2: Count successful Billing transactions for each month,
--          by sub_category (internet, electricity, water).
-- ---------------------------------------------------------------------
SELECT YEAR(t.transaction_time)  AS year
    , MONTH(t.transaction_time)  AS month
    , sub_category
    , COUNT(t.transaction_id)    AS num_trans
FROM (SELECT * FROM fact_transaction_2019
      UNION
      SELECT * FROM fact_transaction_2020) t
LEFT JOIN dim_scenario sce ON t.scenario_id = sce.scenario_id
WHERE t.status_id = 1               -- successful
    AND sce.category = 'Billing'    -- billing
GROUP BY YEAR(t.transaction_time), MONTH(t.transaction_time), sub_category
ORDER BY year, month;

-- ---------------------------------------------------------------------
-- Task B2 (Pivot): Show the result of B2 with one row per month
--                  and one column for each sub_category.
-- ---------------------------------------------------------------------
WITH table_count AS (
    SELECT YEAR(t.transaction_time)  AS year
        , MONTH(t.transaction_time)  AS month
        , sub_category
        , COUNT(t.transaction_id)    AS num_trans
    FROM (SELECT * FROM fact_transaction_2019
          UNION
          SELECT * FROM fact_transaction_2020) t
    LEFT JOIN dim_scenario sce ON t.scenario_id = sce.scenario_id
    WHERE t.status_id = 1
        AND sce.category = 'Billing'
    GROUP BY YEAR(t.transaction_time), MONTH(t.transaction_time), sub_category
)
SELECT year, month
    , SUM(CASE WHEN sub_category = 'internet'    THEN num_trans END) AS internet_trans
    , SUM(CASE WHEN sub_category = 'electricity' THEN num_trans END) AS electricity_trans
    , SUM(CASE WHEN sub_category = 'water'       THEN num_trans END) AS water_trans
FROM table_count
GROUP BY year, month
ORDER BY year, month;

-- ---------------------------------------------------------------------
-- Task B3: Using the pivot table from B2, calculate the total
--          transactions per month and the share (%) of each bill type.
--
-- Note - Local (temp) table:
--   If the query is too long --> save the result in a local table.
--   Syntax:
--       SELECT ...
--       INTO #local_table_name      -- # means a local table
--       FROM ...
--       WHERE ...
-- ---------------------------------------------------------------------

-- Step 1: Save the pivot result in the local table #table_count_month
WITH table_count AS (
    SELECT YEAR(t.transaction_time)  AS year
        , MONTH(t.transaction_time)  AS month
        , sub_category
        , COUNT(t.transaction_id)    AS num_trans
    FROM (SELECT * FROM fact_transaction_2019
          UNION
          SELECT * FROM fact_transaction_2020) t
    LEFT JOIN dim_scenario sce ON t.scenario_id = sce.scenario_id
    WHERE t.status_id = 1
        AND sce.category = 'Billing'
    GROUP BY YEAR(t.transaction_time), MONTH(t.transaction_time), sub_category
)
SELECT year, month
    , SUM(CASE WHEN sub_category = 'internet'    THEN num_trans END) AS internet_trans
    , SUM(CASE WHEN sub_category = 'electricity' THEN num_trans END) AS electricity_trans
    , SUM(CASE WHEN sub_category = 'water'       THEN num_trans END) AS water_trans
INTO #table_count_month
FROM table_count
GROUP BY year, month;
--> (24 rows affected) --> success

-- Step 2: Check the local table
SELECT * FROM #table_count_month;

-- Step 3: Calculate the total and the share of each type
SELECT *
    , internet_trans + electricity_trans + ISNULL(water_trans, 0) AS total_month
    , internet_trans * 1.0
        / (internet_trans + electricity_trans + ISNULL(water_trans, 0))  AS pct_inter
    , ISNULL(water_trans, 0) * 1.0
        / (internet_trans + electricity_trans + ISNULL(water_trans, 0))  AS pct_inwater
    , electricity_trans * 1.0
        / (internet_trans + electricity_trans + ISNULL(water_trans, 0))  AS pct_elec
FROM #table_count_month
ORDER BY year, month;

-- Step 4: Drop the local table
DROP TABLE #table_count_month;

-- ---------------------------------------------------------------------
-- Task B4: Count electricity transactions for each week in 2019.
--          Also calculate the average of the last 4 weeks
--          (current week + 3 previous weeks).
--
-- Note:
--   ROWS BETWEEN  : rows between two points
--   3 PRECEDING   : the 3 rows before
--   CURRENT ROW   : the current row
--   RANGE BETWEEN : a time range --> not fully supported in MS SQL Server
--     (e.g., only 10 transactions in the last 24 hours)
-- ---------------------------------------------------------------------
WITH table_time AS (
    SELECT DATEPART(week, transaction_time) AS week_number
        , COUNT(transaction_id)             AS number_trans
    FROM fact_transaction_2019 AS fact_19
    JOIN dim_scenario AS sce
        ON fact_19.scenario_id = sce.scenario_id
    WHERE status_id = 1
        AND sub_category = 'electricity'
    GROUP BY DATEPART(week, transaction_time)
)
SELECT *
    , AVG(number_trans) OVER (ORDER BY week_number ASC
                              ROWS BETWEEN 3 PRECEDING AND CURRENT ROW) AS avg_last_4w
FROM table_time;


-- ---------------------------------------------------------------------
-- Extra: View the transactions of customer 102.
--        Used to practice window functions --> RANGE / ROWS
-- (question?)
-- ---------------------------------------------------------------------
SELECT TOP 100 customer_id, transaction_time
FROM fact_transaction_2019
WHERE customer_id = 102
ORDER BY customer_id, transaction_time;