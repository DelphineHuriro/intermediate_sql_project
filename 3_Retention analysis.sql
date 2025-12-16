WITH customer_purchases AS (
    SELECT
        ca.customerkey,ca.cohort_year,
        MAX(ca.orderdate) AS last_purchase_date
 FROM cohort_analysis ca
 WHERE ca.first_purchase_date < (SELECT MAX(orderdate) FROM cohort_analysis) - INTERVAL '6 months'

    GROUP BY ca.customerkey,ca.cohort_year 
),Churned_customers  AS(
SELECT
    customerkey,last_purchase_date,cohort_year,
    CASE
        WHEN last_purchase_date > (SELECT MAX(orderdate) FROM cohort_analysis) - INTERVAL '6 months' 
            THEN 'Active'
        ELSE 'Churned'
    END AS customer_status
FROM customer_purchases

)
SELECT 
cohort_year,
customer_status,
count(customerkey),
SUM(count(customerkey)) OVER(PARTITION BY Cohort_year) AS Total_customers,
ROUND((count(customerkey)/SUM(count(customerkey)) OVER(PARTITION BY Cohort_year) )*100,2) AS status_percentage
FROM Churned_customers
GROUP BY cohort_year ,customer_status 

	