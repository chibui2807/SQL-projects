/* Task 1: 
-- 1.1. Retrieve a report that includes the following information: customer_id, transaction_id, scenario_id, transaction_type, sub_category, category. 
These transactions must meet the following conditions: 
	•	Were created in Feb 2019 
	•	Transaction type is not empty (transaction type IS NOT NULL) */

SELECT fact_19.customer_id
    , fact_19.transaction_id
    , fact_19.scenario_id
    , scena.transaction_type
    , scena.sub_category
    , scena.category 
FROM fact_transaction_2019 AS fact_19 
JOIN dim_scenario AS scena 
ON fact_19.scenario_id = scena.scenario_id
WHERE scena.transaction_type IS NOT NULL AND MONTH(transaction_time)= '2'

-- 1.2. From payment transaction history in February 2019. Find the top 10% of failed transactions with the highest transaction value (charged_amount). 
 
SELECT TOP 10 PERCENT
   fact_19.customer_id, fact_19.transaction_id, scen.scenario_id, transaction_type, sub_category, category, charged_amount
FROM fact_transaction_2019 AS fact_19
LEFT JOIN dim_scenario AS scen
ON fact_19.scenario_id = scen.scenario_id
LEFT JOIN dim_status AS sta
ON fact_19.status_id = sta.status_id
WHERE MONTH(transaction_time) = 2 AND transaction_type = 'Payment' AND sta.status_id < 0
ORDER BY charged_amount DESC

/* Task 2: Retrieve an overview report of customer’s payment behaviors 
-- 2.1. Paytm has acquired a lot of customers. Retrieve a report that includes the following information: the number of transactions, the number of payment scenarios, the number of payment category and the total of charged amount of each customer. 
total of charged amount of each customer. Some additional conditions need to be met: 
	•	Only show Top 10 highest customers by the total of charged amount
	•	Transactions created from 01/01/2020 to 31/03/2020
	•	Status description is successful
	•	Transaction type is payment */

SELECT TOP 10 customer_id
    , COUNT(transaction_id) AS number_trans
    , COUNT(DISTINCT fact_20.scenario_id) AS number_scenarios 
    , COUNT(DISTINCT scena.category) AS number_categories
    , SUM(charged_amount * 1.0) AS total_amount 
FROM fact_transaction_2020 AS fact_20
LEFT JOIN dim_scenario AS scena 
    ON fact_20.scenario_id = scena.scenario_id
LEFT JOIN dim_status AS sta 
    ON fact_20.status_id = sta.status_id 
WHERE status_description = 'success'
    AND transaction_type = 'payment'
    AND MONTH (transaction_time) < 4
GROUP BY customer_id
ORDER BY total_amount DESC


-- 2.2. Seeing the customer’s payment behaviors (from 2.1 with all customers bỏ điều kiện TOP 10, lấy những điều kiện còn lại), we want to segment customers into 2 groups: (1) whose total amount is greater than the average value of all customers, and (2) whose total is below the average value.

SELECT customer_id
    , SUM(charged_amount * 1.0) AS total_amount
    , AVG(charged_amount * 1.0) * 1.0 AS avg_amount
    , CASE WHEN (SUM(charged_amount * 1.0)) < (AVG(charged_amount * 1.0)) THEN 'lower_than_avg'
    ELSE 'greater_than_avg'
    END AS group_customer
FROM fact_transaction_2020 AS fact_20
LEFT JOIN dim_scenario AS scena 
    ON fact_20.scenario_id = scena.scenario_id
LEFT JOIN dim_status AS sta 
    ON fact_20.status_id = sta.status_id 
WHERE status_description = 'success'
    AND transaction_type = 'payment'
    AND MONTH (transaction_time) < 4
GROUP BY customer_id

-- 2.2 A. Find the average of the total amount of all customers, then label who is “greater_than_avg’, who is “lower_than_avg”. 

WITH table_customer_amount AS (
   SELECT customer_id
    , SUM(charged_amount*1.0) AS total_amount
  FROM dbo.fact_transaction_2020 as fact_20
  LEFT JOIN dbo.dim_scenario AS scen
      ON fact_20.scenario_id = scen.scenario_id
  LEFT JOIN dbo.dim_status AS stat
      ON fact_20.status_id = stat.status_id
  WHERE stat.status_description = 'success'AND scen.transaction_type = 'Payment' AND MONTH(transaction_time) BETWEEN 1 AND 3
  GROUP BY customer_id
)
, table_count_avg AS (
   SELECT *,
       ( SELECT AVG (total_amount*1.0) FROM table_customer_amount ) AS avg_amount
   FROM table_customer_amount
)
SELECT *
    , CASE WHEN total_amount < avg_amount THEN 'lower_than_average'
    ELSE 'greater_than_average'
    END AS segment
FROM table_count_avg

-- 2.2 B. Calculate how many customers spend more than the average value and how much they account for in total? 

WITH table_customer_amount AS (
   SELECT customer_id
    , SUM(charged_amount*1.0) AS total_amount
  FROM dbo.fact_transaction_2020 as fact_20
  LEFT JOIN dbo.dim_scenario AS scen
      ON fact_20.scenario_id = scen.scenario_id
  LEFT JOIN dbo.dim_status AS stat
      ON fact_20.status_id = stat.status_id
  WHERE stat.status_description = 'success'AND scen.transaction_type = 'Payment' AND MONTH(transaction_time) BETWEEN 1 AND 3
  GROUP BY customer_id
)
, table_count_avg AS (
   SELECT *,
       ( SELECT AVG (total_amount*1.0) FROM table_customer_amount ) AS avg_amount
   FROM table_customer_amount
)
, table_segment AS (
   SELECT *
       , CASE WHEN total_amount < avg_amount THEN 'lower_than_average'
       ELSE 'greater_than_average'
       END AS segment
   FROM table_count_avg
)
SELECT segment
   , COUNT (customer_id) AS number_customers
   , ( SELECT COUNT (customer_id) FROM table_segment ) AS total_customers
   , COUNT (customer_id) *1.0 / ( SELECT COUNT (customer_id) FROM table_segment ) AS pct
FROM table_segment
GROUP BY segment



