SELECT cohort_year,
SUM(total_net_revenue)AS total_revenues,
COUNT(DISTINCT customerkey )AS Total_customers,
SUM(total_net_revenue)/COUNT(DISTINCT customerkey )AS revenues_per_customer
FROM 
cohort_analysis 
WHERE orderdate=first_purchase_date 
GROUP BY cohort_year 
ORDER BY cohort_year