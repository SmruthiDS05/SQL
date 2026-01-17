-- Q1.Retreive total num of orders placed
select count(order_id)as total_orders from orders;

-- Q2.Total revenue generated from pizza sales
select round(sum(quantity * price),2) as total_revenue -- round upto 2 places , optional we have done
from order_details os
join pizzas p
	using(pizza_id);  -- press ctrl B to beauty this query 

SELECT 
    ROUND(SUM(quantity * price), 2) AS revenue
FROM
    order_details os
        JOIN
    pizzas p USING (pizza_id);
    

    
-- Q3.Identify highest priced pizza
select pt.name , p.price
from pizzas p
join pizza_types pt
	on p.pizza_type_id = pt.pizza_type_id
order by price desc limit 1;

-- Q4.Identify most common pizza size ordered:

-- ( First know the quantity of pizzas ordered first):
select quantity , count(order_details_id)
from order_details group by quantity; -- just for ur understanding this is 

-- now most common pizza sizes:
select p.size , count(os.order_details_id) as countt
from order_details os
join pizzas p
	using(pizza_id)
group  by p.size -- coz count used na so
order by countt desc limit 1;

-- Q5. List the top 5 most ordered pizza types  with their quantities
select name , sum(quantity) as qty
from pizza_types ps
join pizzas p
	using(pizza_type_id)
join order_details os
	using(pizza_id)
group by name
order by qty desc limit 5;


-- Intermediate level : Q6.Join necessary tables to find the total quantity of each pizza category ordered
select category , sum(quantity) as qty
from pizzas p
join order_details od
	using(pizza_id)
join pizza_types
	using(pizza_type_id)
group by category;

-- Q7.Deteremine distribution of orders by hour of the day
select  count(order_id) as order_count,hour(order_time) as hourr
from orders 
group by hourr;

-- Q8.Join relevant tables to find category wise distribution of pizzas
select   category,count(name) 
from pizza_types
group by category;

-- Q9.Group the orders by date and calculate avg number of pizzas ordered per day 
-- Read ques properly here , they have just told group by date , unlike questions above where it says join
-- necessary tables

select round(avg(qty))
from
(select order_date,sum(quantity) as qty -- cant do avg(sum(     ...error it is
from orders o
join order_details od
	using(order_id)
group by order_date) as order_qty;  -- alias name compulsory in subquery

-- Q10.Give top 3 most ordered pizzas based on revenue
select name,sum(quantity * price) as revenue
from pizzas p
join order_details os
	using(pizza_id)
join pizza_types pt
	using(pizza_type_id)
group by name
order by revenue desc limit 3;



-- Advanced : Q11.Calculate percentage contribution of each pizza type to total revenue: Here 
-- lets do based on category
select category , 
(sum(quantity * price) / 
(select sum(quantity * price)  as total_revenue 
from order_details os
join pizzas p
	using(pizza_id) )) * 100  as revenue
    
from pizzas p
join pizza_types pt
	using(pizza_type_id)
join order_details od
	using(pizza_id)
group by category;


-- Q12.Analyse cumulative revenue generated over time
-- means revenue yesterdat today like 200 200
--                                    300 500
--                                    450 950

select order_date , sum(total_revenue) over(order by order_date) as cum_revenue
from
(select order_date , sum(quantity * price) as total_revenue
from order_details
join orders
	using(order_id)
join pizzas
	using(pizza_id)
group by order_date) as sales;



-- Q13.Determine top 3 most ordered pizza types based on revenue for each pizza category
-- So we need top 3 mnost ordered pizza types in each category

select category , name 
from

(select category , name,
rank() over(partition by category order by pizza_revenue desc) parti
from

(select category , name , sum(quantity * price) as pizza_revenue
from pizzas
join pizza_types
	using(pizza_type_id)
join order_details
	using(pizza_id)
group by category , name) as what) as ever
where parti <=3;


