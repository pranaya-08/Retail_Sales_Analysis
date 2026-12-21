select * from superstore_clean;

-- total records
select count(*) as total_records
from superstore_clean;

-- Analyze sales by region
select region, round(sum(sales), 2) as total_sales from superstore_clean
group by region order by total_sales desc;

-- Analyze product categories
select category,
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit
from superstore_clean
group by category
order by total_sales desc;

-- Find the top 10 products
select product_name,sum(quantity) as total_quantity,
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit
from superstore_clean
group by product_name
order by total_sales desc
limit 10;


-- Sales performance analysis
-- Q1. What is the total sales, total profit, total orders, and average order value?
select
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit,
    count(distinct order_id) as total_orders,
    round(sum(sales) / count(distinct order_id), 2) as avg_order_value
from superstore_clean;

-- Product and category analysis
-- Which product categories and sub-categories generate the highest sales and profit?
select category,sub_category,
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit
from superstore_clean
group by category, sub_category
order by total_sales desc;

-- What are the top 10 best-selling products based on revenue?
select
    product_id,
    product_name,
    sum(quantity) as total_quantity,
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit
from superstore_clean
group by product_id, product_name
order by total_sales desc
limit 10;

-- products which are generating losses despite having good sales
select
    product_name,
    sum(sales) as total_sales,
    sum(profit) as total_profit,
    round(sum(profit) / nullif(sum(sales), 0) * 100, 2) as profit_margin
from superstore_clean
group by product_name
having sum(sales) > 1000 and sum(profit) < 0
order by total_profit;

-- Customer analysis
-- Top 10 most valuable customers based on total revenue
select
    customer_id,
    customer_name,
    count(distinct order_id) as total_orders,
    round(sum(sales), 2) as total_revenue,
    round(sum(profit), 2) as total_profit
from superstore_clean
group by customer_id, customer_name
order by total_revenue desc
limit 10;

-- Which customer segment contributes the highest sales and profit?
select
    segment,
    count(distinct customer_id) as total_customers,
    count(distinct order_id) as total_orders,
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit
from superstore_clean
group by segment
order by total_profit desc;

-- Regional analysis
-- Which states and regions generate the highest sales and profit?
select region,state,
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit
from superstore_clean
group by region, state
order by total_sales desc;

-- Which region performs best in terms of profit margin?
select
    region,
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit,
    round(sum(profit) / nullif(sum(sales), 0) * 100, 2) as profit_margin
from superstore_clean
group by region
order by profit_margin desc;

-- Which sub-categories are consistently generating negative profits
select
    category,sub_category,
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit
from superstore_clean
group by category, sub_category
having sum(profit) < 0
order by total_profit;

-- Shipping and operational analysis
-- Which shipping mode has the highest number of orders
select ship_mode,
    count(distinct order_id) as total_orders
from superstore_clean
group by ship_mode
order by total_orders desc;

-- Which shipping mode generates the highest profit?
select
    ship_mode,
    round(sum(sales), 2) as total_sales,
    round(sum(profit), 2) as total_profit,
    count(distinct order_id) as total_orders
from superstore_clean
group by ship_mode
order by total_profit desc;

-- Advanced business analysis
-- What are the top 3 products in each category based on sales?

with product_ranking as (
    select category,product_name,
        sum(sales) as total_sales,
        dense_rank() over(
            partition by category
            order by sum(sales) desc
        ) as product_rank
    from superstore_clean
    group by category, product_name
)
select * from product_ranking
where product_rank <= 3
order by category, product_rank;

-- Which states are performing below the average state-level profit?
select
    state,
    round(sum(profit), 2) as total_profit
from superstore_clean
group by state
having sum(profit) < (
    select avg(state_profit) from (
        select sum(profit) as state_profit
        from superstore_clean group by state
    ) as state_data
)
order by total_profit;
