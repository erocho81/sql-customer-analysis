with customer_last_purchase as

(SELECT
customerkey,
cleaned_name,
orderdate,
row_number() over (partition by customerkey order by orderdate desc ) as rn,
first_purchase_date,
cohort_year
FROM
cohort_analysis),

churned_customers as

(select
customerkey,
cleaned_name,
first_purchase_date,
orderdate as last_purchase_date,
cohort_year,
case 	
	when orderdate < (select MAX(orderdate) from sales)- interval '6 months' then 'Churned'
	else 'Active'
end as customer_status	


from customer_last_purchase
where rn = 1
and first_purchase_date <(select MAX(orderdate) from sales)- interval '6 months'

order by first_purchase_date desc)

select
cohort_year,
customer_status,
COUNT(customerkey) as num_customers,
SUM(COUNT(customerkey)) over (partition by cohort_year) as total_customers,
round(COUNT(customerkey) / SUM(COUNT(customerkey)) over (partition by cohort_year),2) as status_percentage
from churned_customers
group by cohort_year,customer_status ;
