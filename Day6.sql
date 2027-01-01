

use ecommerce


-- 1. Use ROW_NUMBER() to rank each customer's orders from earliest to latest.

select *, ROW_NUMBER() over(partition by customer_id order by order_date asc)[demo] from orders


-- 2. Use RANK() to identify the top three highest-spending customers in each country.

with CTE_spend as (
select  
c.customer_id,
country,
sum(order_total)[Total Spend]
from orders o left join customers c
on o.customer_id = c.customer_id
group by c.customer_id, country
), CTE_Rank as (
select *, rank() over(partition by country order by [total spend] desc)[Rank] from CTE_spend 
)
select * from CTE_Rank where [Rank] < = 3


-- 3. Use DENSE_RANK() to rank products by unit price within each product category.

select *, DENSE_RANK()over(partition by category order by unit_price)[Product Rank] from products


-- 4. Calculate a running total of monthly revenue using a window function.

With CTE_1 as(
select 
year(order_date)[Years],
MONTH(order_date)[Month_number],
DATENAME(Month, order_date)[Month_name], 
sum(order_total)[Total_Order]
from orders
group by year(order_date),MONTH(order_date),DATENAME(Month, order_date)
)
select
years, 
Month_number,
Month_name
Total_Order,
sum(Total_Order) over (order by years, month_number )[Running total]
from CTE_1


-- 5. Use LAG() to calculate the month-over-month revenue change.

With CTE_1 as(
select 
year(order_date)[Years],
MONTH(order_date)[Month_number],
DATENAME(Month, order_date)[Month_name], 
sum(order_total)[Total_Order]
from orders
group by year(order_date),MONTH(order_date),DATENAME(Month, order_date)
), CTE_2 as(
select
years, 
Month_number,
Month_name,
Total_Order,
Lag(Total_Order) over (order by years, month_number )[Previous_Month_Revenue]
from CTE_1
)
SELECT
    *,
    Total_Order - Previous_Month_Revenue AS MoM_Revenue_Change
FROM CTE_2
ORDER BY Years, Month_number;


-- 6. Identify each customer's most recent order using ROW_NUMBER().

with cte_ranking as (
select customer_id, order_date, order_total, ROW_NUMBER()over(partition by customer_id order by order_date desc)[Row Number] from orders
)
select * from cte_ranking where [Row Number] = 1

-- 7. Calculate each customer's percentage contribution to total revenue.

With cte_customer as (
select customer_id, sum(order_total)[Total spending per customer] from orders 
group by customer_id
)
select *, round((([Total spending per customer]*100.0)/(select sum([Total spending per customer]) from cte_customer)), 2)[Contribution %] from cte_customer
order by customer_id


-- 8. Calculate the cumulative number of customers acquired over time using their signup dates.

with cte as (
select 
year(signup_date)[Signup Year],
Month(signup_date)[Month_Number] ,
DATENAME(MONTH, signup_date)[Month_Name],
count(customer_id)[Total Customers]
from customers
group  by year(signup_date), DATENAME(MONTH, signup_date), Month(signup_date)
)
select *,
sum([Total Customers]) over (
        ORDER BY [Signup Year], [Month_Number]
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS cumulative_customers
from cte
order by [Signup Year], [Month_Number]


-- 9. Find customers who placed consecutive orders within 30 days of each other.

with Cte_order as (
select 
customer_id, 
order_total,
lag(order_date) over(partition by customer_id order by order_date)[Previous Order Date],
order_date[Next Order Date]
from orders
)
select *, DATEDIFF(Day, [Previous Order Date], [Next Order Date])[Days Between Orders]
from Cte_order
where DATEDIFF(Day, [Previous Order Date], [Next Order Date]) < 30



-- 10. Business case study: Management wants to understand why revenue is declining.
-- Write SQL queries to:
-- Calculate monthly revenue trends.

with cte_all as (
select 
year(order_date)[Years],
month(order_date)[Month Number], 
DATENAME(Month, order_date)[Order Month Name], sum(order_total)[Total revenue] 
from orders
group by month(order_date), year(order_date), DATENAME(Month, order_date)
--order by year(order_date)
), cte_previous as (
select *,
lag([Total revenue]) over (order by [Month Number])[Previous_month Revenue]
from cte_all
)
select *,
round(
    (([Total revenue]-[Previous_month Revenue])/[Previous_month Revenue])*100.0,2)[Revenue Growth %]
from cte_previous
order by years




