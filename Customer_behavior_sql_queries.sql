SELECT * FROM customer limit 20

--q1 what is the total revenue genarated by male vs female...?
SELECT gender,sum(purchase_amount) as revenue from customer group by gender

--Q2 which customers used a discount but still spent more than average purchase amount?
select customer_id,purchase_amount from customer
where discount_applied='Yes'
and purchase_amount>=(SELECT AVG(purchase_amount) from customer)

--Q8 which are the top 5 products with the highest average review rating?



SELECT
    item_purchased,
    round(AVG(review_rating::numeric),2) AS avg_rating
FROM customer
GROUP BY item_purchased
ORDER BY avg_rating DESC
LIMIT 5;

--Q4 compare the average purchase amount beween standard and express shipping.
select shipping_type,round(avg(purchase_amount),2) from customer
where shipping_type in ('Standard','Express') group by shipping_type 

--q5 do subscribed customers spent more? Comapare the average spend total revnue
-- between subscribers and non-Subscribers,

select subscription_status,count(customer_id) as total_customers,
round(avg(purchase_amount),3) as avg_spend,
round(sum(purchase_amount),3) as total_spend from customer 
group by subscription_status order by  total_spend,avg_spend desc;

--Q6 which 5 products have the highest perrcentage of purchasees wiht discounts applied?

select item_purchased ,round(100 * sum(case when discount_applied='Yes'
then 1 else 0 end)/count(*),2) as discount_rate
from customer group by item_purchased order by discount_rate desc limit 5;

--q7 segment customers into new,returning,and loyal based on their total
--number of previous purchases, and show the count of each segment.
with raam as (select customer_id, 
case 
   when previous_purchases between 0 and 1 then  'new custrs'
   when previous_purchases  between 2 and 10 then 'return custrs'
   else 'loyal custrs' 
end segment_custoomers from customer)
select segment_custoomers,COUNT(*) AS customer_count
from raam  group by segment_custoomers

--q8.what are the top 3 most purchased products within each category?
with items_counts as(
select category,item_purchased,count(customer_id) as total_orders,
row_number() over(partition by category order by count(customer_id) desc)
as items_rank from customer group by category,item_purchased
)
select items_rank,category,total_orders from items_counts 
where items_rank <=3;

--q9 are customers who are repeat buyers (morer than 5 previous purchases) also liely to subscribe?

select subscription_status,count(customer_id) as repeatd_buyers
from customer where previous_purchases >=5
group by subscription_status;

--q10 what is the revenue contribution of each age?
select age_group ,sum(purchase_amount) as total_revenue
from customer group by age_group order by total_revenue desc;