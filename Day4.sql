

use ecommerce


-- 1. Calculate the number of orders placed each month.

select DATENAME(month, Order_date)[Month], COUNT(order_id)[Total Order] 
from orders
group by Month(Order_date), DATENAME(month, Order_date)
order by Month(Order_date) asc


-- 2. Calculate monthly revenue for each year.

select YEAR(order_date)[Order Year], sum(order_total)[Total Revenue] from orders 
group by YEAR(order_date)

-- or 
select YEAR(order_date)[Order Year], round (sum(order_total), 2)[Total Revenue] from orders 
group by YEAR(order_date) --Make the total revenue till 2 digit


-- 3. Identify the month with the highest revenue.
select TOP 1 Datename(month, order_date)[Month], sum(order_total)[Highest Revenue] from orders 
group by Datename(month,order_date)
order by sum(order_total) desc


-- 4. Calculate the year-over-year revenue growth percentage.


with CTE_Revenue as (
select YEAR(order_date)[Order Year], sum(order_total)[Current Year Revenue],
lag(sum(order_total)) over (order by YEAR(order_date))[Previous Year Revenue]
from orders
group by YEAR(order_date)
),
calculation as (
select 
[Order Year],
[Current Year Revenue],
CONCAT(ROUND((([Current Year Revenue]-[Previous Year Revenue])/nullif([Previous Year Revenue],0))*100, 2),'%')[YOY]
from CTE_Revenue
)
select * from calculation



-- 5. Find the number of new customers acquired each month using signup_date.

select Datename(month, signup_date)[Month Name], count(customer_id)[Total_customers] from customers
where customer_segment = 'new'
group by Datename(month, signup_date),  MONTH(signup_date)
order by  MONTH(signup_date)



-- 6. Calculate the average order value for each quarter.
select datename(QUARTER, order_date)[Quarter], round(AVG(order_total),2)[Avg Order] from orders
group by datename(quarter,order_date)


-- 7. Identify the first and most recent order date for every customer.

select 
customer_id, 
min(order_date)[First order Date], 
Max(order_date)[Last order date] 
from orders
group by customer_id


-- 8. Calculate the number of days between customer signup and their first order.

select 
o.customer_id,
c.first_name, 
c.signup_date,
min(o.order_date)[first Order], 
DATEDIFF(Day,c.signup_date, min(o.order_date))[Days Between] 
from orders o 
left join customers c 
on o.customer_id = c.customer_id
group by o.customer_id, first_name, c.signup_date


-- 9. Identify customers who placed their first order within 30 days of signing up.

select 
o.customer_id,
c.first_name,
c.signup_date,
min(o.order_date)[first Order], 
DATEDIFF(Day,c.signup_date, min(o.order_date))[Days Between] 
from orders o 
left join customers c 
on o.customer_id = c.customer_id
group by o.customer_id, first_name, c.signup_date
having  DATEDIFF(Day,c.signup_date, min(o.order_date)) <30


-- 10. Calculate the monthly cancellation rate and compare it with the previous month.

DECLARE @total_order DECIMAL(18,2);

SELECT
    @total_order = count(order_id)
FROM orders;


With monthly_cancellation_count_table as (
select 
Datename(Month,order_date)[Month Name], 
MONTH(order_date)[Month Number], 
CAST(count(order_total) AS DECIMAL(18,2))[Monthly Cencelation]
from orders 
where order_status = 'Cancelled'
group by Datename(month, order_date), MONTH(order_date)
--order by MONTH(order_date) asc
), cancellation_rate_cte as (
select *,
concat(Cast(
    round(
        ([Monthly Cencelation]/@total_order)*100,2) as decimal(18,2)
), '%'
)[Cancellation Rate]
from monthly_cancellation_count_table
)
select *,
lag([Cancellation Rate]) over(order by [month number])[Previous Month cancellation Rate]
from cancellation_rate_cte





