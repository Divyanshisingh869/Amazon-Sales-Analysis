CREATE database ecommerce;
USE ecommerce;
create table orders(
order_id varchar(50),
order_date date,
delivery_date date,
customer_id varchar(50),
location varchar(100),
zone varchar(50),
delivery_type varchar(50),
product_category varchar(100),
subcategory varchar(100),
product varchar(255),
unit_price decimal(10,2),
shipping_fee decimal(10,2),
order_quantity INT,
sale_price decimal(10,2),
status varchar(50),
reason varchar(255),
rating INT);

CREATE TABLE customers(
customer_id varchar(50),
customer_age INT,
customer_gender varchar(10));

drop table orders;
create table orders(
order_date varchar(50),
order_id varchar(50),
delivery_date varchar(50),
customer_id varchar(50),
location varchar(100),
zone varchar(50),
delivery_type varchar(50),
product_category varchar(100),
subcategory varchar(100),
product varchar(255),
unit_price varchar(100),
shipping_fee decimal(10,2),
order_quantity INT,
sale_price varchar(100),
status varchar(50),
reason varchar(255),
rating INT);


Q.14 

with customer_metrics as(select o.customer_id, sum(o.sale_price) as total_revenue, count(distinct o.order_id) as order_frequency,
avg(o.sale_price) as avg_order_value 
from orders o
group by o.customer_id),
scored_customers as(select cm.customer_id, (0.5*cm.total_revenue)+(0.3*cm.order_frequency)+(0.2*cm.avg_order_value)as composite_score
from customer_metrics cm)
select sc.customer_id, sc.composite_score
from scored_customers sc
order by sc.composite_score desc
limit 5;

Q.15 Calculate the month-over-month growth rate in total revenue across the entire dataset. (SQL).

WITH monthly_revenue AS(SELECT DATE_FORMAT(STR_TO_DATE(order_date,'%d/%m/%Y'),'%Y-%m')AS month,
SUM(sale_price)AS total_revenue
FROM orders
WHERE order_date IS NOT NULL
GROUP BY DATE_FORMAT(STR_TO_DATE(order_date,'%d/%m/%Y'),'%Y-%m')),
revenue AS (SELECT month, total_revenue, LAG(total_revenue)OVER(ORDER BY month)AS prev_month_revenue
FROM monthly_revenue)
SELECT month, ROUND(total_revenue,2)AS total_revenue, ROUND(prev_month_revenue,2)AS prev_month_revenue,
ROUND((total_revenue - prev_month_revenue)/prev_month_revenue*100,2)AS month_over_month_growth
FROM revenue;

Q.16 Calculate the rolling 3-month average revenue for each product category. (SQL)

WITH monthly_category_revenue AS( SELECT DATE_FORMAT(STR_TO_DATE(order_date,'%d/%m/%Y'),'%Y-%m') AS month, product_category,
SUM(sale_price)AS total_revenue
FROM orders
WHERE order_date IS NOT NULL
GROUP BY DATE_FORMAT(STR_TO_DATE(order_date,'%d/%m/%Y'),'%Y-%m'),product_category)
SELECT month , product_category, ROUND(total_revenue,2)AS total_revenue, ROUND(AVG(total_revenue)OVER(PARTITION BY product_category
ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2)AS rolling_three_month_avg
FROM monthly_category_revenue
ORDER BY product_category, month;

Q.17 Update the orders table to apply a 15% discount on the `Sale Price` for orders placed by customers who
 have made at least 10 orders. (SQL)
 
 SET SQL_SAFE_UPDATES=0
 
 UPDATE orders
 JOIN (SELECT customer_id
 FROM orders
 GROUP BY  customer_id
 HAVING COUNT(*)>=10)AS eligible_customers
 ON orders.customer_id=eligible_customers.customer_id
 SET orders.sale_price =orders.sale_price*0.85;
 
 Q.18 Calculate the average number of days between consecutive orders for customers who have placed at least five orders. (SQL)

with customer_orders as(select customer_id,date(order_date)as order_date,sum(order_quantity)as total_order_quantity
from orders
group by customer_id,date(order_date)),
filtered_customers as(select customer_id,order_date,total_order_quantity from customer_orders where total_order_quantity>=5),
order_diffs as(select customer_id,order_date, lead(order_date)over(partition by customer_id order by order_date)as next_order_date
from filtered_customers)
select avg(datediff(next_order_date,order_date))as avg_days_between_orders
from order_diffs
where next_order_date is not null
and datediff(next_order_date,order_date)>0;


select customer_id,sum(order_quantity) as total_orders
from orders
group by customer_id
order by total_orders desc;

Q.19 Identify customers who have generated revenue that is more than 30% higher than the average revenue per customer. (SQL)

WITH customer_revenue AS (SELECT customer_id, SUM(sale_price*order_quantity)AS total_revenue
FROM orders
GROUP BY customer_id)
SELECT customer_id, total_revenue
FROM customer_revenue
WHERE total_revenue>(SELECT AVG(total_revenue)
FROM (SELECT customer_id,SUM(sale_price*order_quantity)AS total_revenue
FROM orders
GROUP BY customer_id)AS avg_table)*1.30;

Q.20 Determine the top 3 product categories that have shown the highest increase in sales over the past year compared 
to the previous year. (SQL)

WITH yearly_sales AS(SELECT product_category, YEAR(STR_TO_DATE(order_date,'%d/%m/%Y'))AS order_year,SUM(sale_price*order_quantity)AS total_sales
FROM orders
GROUP BY product_category,YEAR(STR_TO_DATE(order_date,'%d/%m/%Y'))),
year_comparison AS(SELECT curr.product_category,prev.order_year AS last_year, curr.order_year AS current_year, prev.total_sales AS last_year_sales,
curr.total_sales AS current_year_sales,((curr.total_sales-prev.total_sales)/prev.total_sales)*100 AS sales_growth_percent
FROM yearly_sales curr
JOIN yearly_sales prev
ON curr.product_category=prev.product_category
AND curr.order_year=prev.order_year +1)
SELECT product_category,last_year,current_year,ROUND(sales_growth_percent,2)AS growth_percent
FROM year_comparison
ORDER BY sales_growth_percent DESC
LIMIT 3;