/* Task 1: Distribution of the number of transactions per customer

Business question: What is the most common number of successful transactions per customer?

Requirements:

Join the 2019 fact table with the scenario and status dimension tables, and keep only transactions whose status description is 'success'.
For each customer, count the number of successful transactions (number_trans). Use a sample of 1,000 customers.
Group customers by number_trans and count how many customers fall into each value (number_customers).
Sort the result by number_trans in ascending order. */

WITH customer_summary AS (
   SELECT TOP 1000 customer_id
     , COUNT (transaction_id) AS number_trans
   FROM dbo.fact_transaction_2019 as fact_19
   LEFT JOIN dbo.dim_scenario AS scen
       ON fact_19.scenario_id = scen.scenario_id
   LEFT JOIN dbo.dim_status AS stat
       ON fact_19.status_id = stat.status_id
   WHERE stat.status_description = 'success'
   GROUP BY customer_id
)
SELECT number_trans
  , COUNT (customer_id) AS number_cutsomers
FROM customer_summary
GROUP BY number_trans
ORDER BY number_trans


/* Task 2: Distribution of total transaction amount per customer

Business question: How is the total spending of customers distributed, and how many customers share each total?

Requirements:

Using the same joins and the 'success' filter as Task 1, calculate each customer's total charged amount (total_amount) over the sample of 1,000 customers.
Cast charged_amount to a decimal/float type (e.g., multiply by 1.0) to avoid integer-arithmetic issues in the sum.
Group customers by total_amount and count the customers at each value (number_customers).
Exclude outliers: keep only totals below 175,000,000.
Sort the result by total_amount in ascending order. */

WITH customer_summary AS (
   SELECT TOP 1000 customer_id
     , SUM (charged_amount*1.0) AS total_amount --> chuyển về dạng FLOAT
FROM dbo.fact_transaction_2019 as fact_19
   LEFT JOIN dbo.dim_scenario AS scen
       ON fact_19.scenario_id = scen.scenario_id
   LEFT JOIN dbo.dim_status AS stat
       ON fact_19.status_id = stat.status_id
   WHERE stat.status_description = 'success'
   GROUP BY customer_id
)
SELECT total_amount
  , COUNT (customer_id) AS number_cutsomers
FROM customer_summary
GROUP BY total_amount
HAVING total_amount < 175000000
ORDER BY total_amount


--> Thứ tự SQL : FROM --> JOIN --> WHERE --> GROUP BY --> HAVING --> SELECT --> ORDER BY --> TOP N


/* Task 3: Customer segmentation by total spending

Business question: How many customers fall into the low, medium, and high spending groups?

Requirements:

Reuse the per-customer total_amount calculation from Task 2.3 (successful transactions only, sample of 1,000 customers, amounts cast to decimal).
Assign each customer to a segment based on total_amount:
thap (low): total amount < 1,000,000
trung binh (medium): 1,000,000 ≤ total amount < 10,000,000
cao (high): total amount ≥ 10,000,000
Count the number of customers in each segment (number_cus). */

WITH customer_summary AS (
   SELECT TOP 1000 customer_id
     , SUM (charged_amount*1.0) AS total_amount --> chuyển về dạng FLOAT
   FROM dbo.fact_transaction_2019 as fact_19
   LEFT JOIN dbo.dim_scenario AS scen
       ON fact_19.scenario_id = scen.scenario_id
   LEFT JOIN dbo.dim_status AS stat
       ON fact_19.status_id = stat.status_id
   WHERE stat.status_description = 'success'
   GROUP BY customer_id
)
, segement_table AS (
  SELECT *
     , CASE WHEN total_amount < 1000000 THEN 'thap'
     WHEN total_amount < 10000000 THEN 'trung binh'
     ELSE 'cao'
     END AS segment
  FROM customer_summary
)
SELECT segment
  , COUNT (customer_id) AS number_cus
FROM segement_table
GROUP BY segment
