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
