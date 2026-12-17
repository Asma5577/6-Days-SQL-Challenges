
create database ecommerce

use ecommerce

/*
1. Retrieve all orders with an order_status of 'Delivered'.
2. Find all orders placed between January 2024 and December 2024.
3. Retrieve the top 10 most expensive products based on unit_price.
4. Find customers who belong to the 'VIP' customer segment and have opted into marketing.
5. Calculate the total number of orders for each order_status.
6. Find the average order_total for each payment_method.
7. Display all products with a unit_price greater than €100 and stock quantity below 50.
8. Count how many customers belong to each country. Sort the results by customer count in descending order.
9. Find payment methods used in more than 500 orders.
10. Create a new column using CASE WHEN to classify orders into three categories:
High Value: order_total greater than €300.
Medium Value: order_total between €100 and €300.
Low Value: order_total below €100.
*/

-- 1. Retrieve all orders with an order_status of 'Delivered'.
select * from orders where order_status = 'Delivered'
--or
select * from orders where order_status not in ('Delivered')


-- 2. Find all orders placed between January 2024 and June 2024.
select * from orders where order_date between '2024-01-01' and '2024-06-30'

-- Identified last purches date for further usages.
select MAX(order_date) from orders

-- 3. Retrieve the top 10 most expensive products based on unit_price.

select TOP 10 *, RANK() over(order by unit_price desc)[Rank by price] from products 

-- Maximum unit price
select MAX(unit_price) from products

-- 4. Find customers who belong to the 'VIP' customer segment and have opted into marketing.
select * from customers where customer_segment = 'VIP' and marketing_opt_in ='1'

-- 5. Calculate the total number of orders for each order_status.

select order_status, count(order_id)[Total Order] from orders group by order_status

-- 6. Find the average order_total for each payment_method.

select payment_method, AVG(order_total)[Avg total value] from orders group by payment_method


-- 7. Display all products with a unit_price greater than €100 and stock quantity below 50.

select * from products where unit_price>100 and stock_quantity <50


-- 8. Count how many customers belong to each country. Sort the results by customer count in descending order.

select country, count(customer_id)[Total Cutomers] from customers 
group by country
order by count(customer_id) desc

-- 9. Find payment methods used in more than 500 orders.

select payment_method, count(order_id)[Total Orders] from orders
group by payment_method
having count(order_id) >500

-- Find payment methods used in less than 1200 orders.
select payment_method, count(order_id)[Total Orders] from orders
group by payment_method
having count(order_id) <1200


/*10. Create a new column using CASE WHEN to classify orders into three categories:
High Value: order_total greater than €300.
Medium Value: order_total between €100 and €300.
Low Value: order_total below €100.
*/

select * from orders

select *,
case
	when order_total > = 300 then 'High Value'
	when order_total > 100 and order_total < 300 then 'Medium Value'
	else 'Low Value'
end as [Order Category]
from orders 
