

use ecommerce


-- 1. Find customers whose total spending is greater than the average customer spending.

select customer_id, round(sum(order_total),2)[Total Order of Each Customer] from orders
group by customer_id
having sum(order_total) > (select (sum(order_total)/count(distinct customer_id))[Avg order] from orders)


-- 2. Identify products whose unit price is higher than the average price of products in their category.

WITH CTE_AVG_CATEGORY as (
select category, product_name, unit_price, Avg(unit_price) over(partition by category)[Avg unit price] from products 
)
select * from CTE_AVG_CATEGORY
where unit_price > [Avg unit price]


-- 3. Find the customers who have placed the highest number of orders.

select Top 5 o.customer_id, first_name, last_name, count(order_id)[Total Order], DENSE_RANK() over(order by count(order_id) desc)[Rank] from orders o left join customers c on o.customer_id = c.customer_id
group by o.customer_id, first_name, last_name



-- 4. Retrieve orders whose total value is greater than the overall average order value.

select * from orders 
where order_total > (select avg(order_total) from orders)


-- 5. Use a CTE to calculate total revenue by country, then return the top three countries.

WITH Revenue_by_Country as (
select  country, sum(order_total)[Total Revenue] from orders o left join customers c on o.customer_id = c.customer_id
group by country
)
select Top 3 * from Revenue_by_Country
order by [Total Revenue] desc


-- 6. Find customers who have placed more orders than the average number of orders per customer.

With demo_CTE as (
select customer_id, sum(order_total)[total order] from orders 
group by customer_id
)
select * from demo_cte
where [total order] > (select round(sum(order_total)/count(distinct customer_id),2)[Avg per Customer] from orders)


-- 7. Identify products belonging to categories with total product stock above the average stock across all categories.

WITH Category_Stock AS (
    SELECT
        category,
        SUM(stock_quantity) AS Total_Stock
    FROM products
    GROUP BY category
),
Average_Stock AS (
    SELECT AVG(Total_Stock) AS Avg_Stock
    FROM Category_Stock
)
SELECT
    product_name,
    category,
    stock_quantity
FROM products
WHERE category IN (
    SELECT category
    FROM Category_Stock
    WHERE Total_Stock > (SELECT Avg_Stock FROM Average_Stock)
);


-- 8. Find customers who have placed at least one order in each of two different calendar years.

SELECT
    customer_id,
    COUNT(DISTINCT YEAR(order_date)) AS Total_Years
FROM orders
GROUP BY customer_id
HAVING COUNT(DISTINCT YEAR(order_date)) >= 2;


-- 9. Use multiple CTEs to calculate total revenue, total orders, and average order value by sales channel.

With CTE_Revenue as (
select sales_channel, sum(order_total)[Total Revenue]from orders group by sales_channel
), CTE_Orders as (
select sales_channel, count(order_id)[Total Order] from orders group by sales_channel
), CTE_Avg_order as (
select sales_channel, round(sum(order_total)/count(distinct sales_channel),2)[Avg Order] from orders group by sales_channel
)
select
r. sales_channel, [Total Revenue], [Total Order], [Avg Order]
from CTE_Revenue r 
    full outer join CTE_Orders o on r.sales_channel = o.sales_channel 
    full outer join CTE_Avg_order a on r.sales_channel = a.sales_channel


-- 10. Find the second-highest-spending customer using a subquery or CTE.

With CTE_RANK As (
select customer_id, sum(order_total)[Total Spendings], DENSE_RANK() over(order by sum(order_total) desc)[Rank] from orders
group by customer_id
)
select * from CTE_RANK where [Rank] = '2'




