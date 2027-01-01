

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


-- 5. Use LAG() to calculate the month-over-month revenue change.

-- 6. Identify each customer's most recent order using ROW_NUMBER().

-- 7. Calculate each customer's percentage contribution to total revenue.

-- 8. Calculate the cumulative number of customers acquired over time using their signup dates.

-- 9. Find customers who placed consecutive orders within 30 days of each other.

-- 10. Business case study: Management wants to understand why revenue is declining.

select * from customers
select * from orders
