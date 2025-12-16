# SQL-Sales Analysis
## Overview
## Business Questions
1.**Customer segmentation:** Who are our most valuable customers?

2.**Cohort Analysis :** How do different customers generate revenues?

3.**Retention analysis:** Who hasn't purchased recently?

## Analysis Approach
### 1.Customer segmentation
- Calculated customer LTV
- Calculated 25th percentile and 75th percentile
- Customers whose LTV are less than 25th percentile were classified as Low value
Customers whose LTV are higher than 75th percentile were classified as High value customers
_ Customers in between low value and High Value were classified as Mid value

#### Query
```
WITH customer_revenues AS(
SELECT 
 ca.customerkey ,
ca.full_name ,
SUM(ca.total_net_revenue) AS Total_LTV
FROM cohort_analysis ca 
 GROUP BY ca.customerkey,ca.full_name
 ),
 customer_segment AS(
 SELECT
PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY Total_LTV) AS ltv_25th_percentile,
PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY Total_LTV) AS ltv_75th_percentile
FROM customer_revenues
 ),
 Segment_values AS(
 
 SELECT
 CR.*,
 CASE 
WHEN CR.Total_LTV <CS.ltv_25th_percentile THEN'3_Low_value'
WHEN CR.Total_LTV >CS.ltv_75th_percentile THEN '1_High_value' 
ELSE '2_Mid_value'
 END AS segments
 FROM customer_revenues CR,customer_segment CS
)
SELECT
segments,
Count(customerkey ) AS customer_count,
sum(total_ltv ),
sum(total_ltv )/Count(customerkey ) AS Avg_LTV
FROM Segment_values 
GROUP BY segments
ORDER BY segments ASC

```
#### Visualizations
![Customer_segmentation](/Images/Customer%20segments)

#### Business insights
- Recommend marketing strategies to retain high value customers.
- Strategies for encouraging mid value customers to spend more and eventually upgrade to hgh value segment. 
- Targeted marketing for low value customers are needed
### 2.Cohort analysis
- Calculated the number of customers and total revenues per Cohort year
- Cohort years were grouped by the year of first purchase
- Analyzed customer retention at Cohort level
#### Query 
```
SELECT cohort_year,
SUM(total_net_revenue)AS total_revenues,
COUNT(DISTINCT customerkey )AS Total_customers,
SUM(total_net_revenue)/COUNT(DISTINCT customerkey )AS revenues_per_customer
FROM 
cohort_analysis 
WHERE orderdate=first_purchase_date 
GROUP BY cohort_year 
ORDER BY cohort_year
```

#### Visualizations

![Cohort_analysis](/Images/Revenues%20per%20cohort%20year)
#### Business insights
- Customer value is decreasing over time.
- In 2023,the number of customers decreased significantly

### 3.Retention Analysis
- Latest order date in the Dataset was used as baseline.

- Customers whose first purchase date fell into  the last six 6 months were not included in the analysis

- Calculated last purchase date for all customers
- Grouped customers into Tiers,those who haven't made a purchase in the last six months were categorized as Churned and the ones who purchased something in the last six months as Active
_Analyzed customer retention and churn rate per Cohort_years (query2)

#### Query 1
```
WITH customer_purchases AS (
    SELECT
        ca.customerkey,
        MAX(ca.orderdate) AS last_purchase_date
    FROM cohort_analysis ca
 WHERE ca.first_purchase_date < (SELECT MAX(orderdate) FROM cohort_analysis) - INTERVAL '6 months'

    GROUP BY ca.customerkey
),Churned_customers  AS(
SELECT
    customerkey,last_purchase_date,
    CASE
        WHEN last_purchase_date > (SELECT MAX(orderdate) FROM cohort_analysis) - INTERVAL '6 months' 
            THEN 'Active'
        ELSE 'Churned'
    END AS customer_status
FROM customer_purchases
)
SELECT 
customer_status,
count(customerkey),
SUM(count(customerkey)) OVER() AS Total_customers,
ROUND((count(customerkey)/SUM(count(customerkey)) OVER() )*100,2) AS status_percentage
FROM Churned_customers
GROUP BY customer_status 
```
```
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
```
#### Visualizations
![Customer_Retention](/Images/Customer_churn_rate)
![Customer_Retention](/Images/Customer%20retention.png)

#### Business insights
- Retention rate are low(8-10%)across all cohort years suggesting retention issues .
- No significant improvement of customer retention across cohort years suggesting same pattern will persist even in the future if nothing is done.

## Technical details
- **Database** PostgreSQL
-**Dataset**:Contoso 100k