show databases;
USE walmart_sales_db;
show TABLES;
select * from walmart limit 10;
select distinct payment_method from walmart;
# Q1->Find different payment method and number of transactions no of qty sold.
select payment_method,count(*) as Number_of_Transaction,sum(quantity) as Number_of_Quantity_Sold from walmart group by payment_method;
#Q2->Identify the highest rated category in each branch, display the branch, category, average rating
select *
from(
select 
avg(rating) as average_rating,category,branch,RANK() OVER(partition by branch order by avg(rating) desc) as Rank_number
from walmart
group by branch,category 
order by branch, average_rating desc) as table_req
where Rank_number=1;

#Question 3 Identify the busiest day for each branch based on number of transcation.
select * from walmart;
select * from (select branch,DAYNAME(STR_TO_DATE(date, '%d/%m/%Y'))as date_transaction,count(*) as No_of_Transaction, Rank() over(partition by branch order by count(*) Desc) as ranks from walmart group by branch,date_transaction) as branch_count where ranks = 1;

#Q4>Calculate Total Quantity sold for each payment type.List payment type and total qunatity_sold
select * from walmart;
select sum(quantity)as total_qty_sold,payment_method,count(*) as no_of_transactions from walmart group by payment_method;

#Q5a-part  Determine the minimum,average,maximum rating for the products for each city. List City,average rating,minimum_rating and maximum rating
select * from walmart;
select city,round(avg(rating),2) as average_rating, max(rating) as Maximum_rating, min(rating) as Minimum_rating from walmart group by city order by average_rating desc;
#5b-part Determine the minimum,average,maximum rating of category for each city. List City,average rating,minimum_rating and maximum rating
select * from walmart;
select city,category,round(avg(rating),2) as average_rating, max(rating) as Maximum_rating, min(rating) as Minimum_rating from walmart group by city,category order by average_rating desc;

#6 Calculate the total profit for each category by considering total_Profit as (unit_price * quantity *profit_margin).
#List_category and total_profit orderded from highest and lowest profit.
select * from walmart;
select category, sum(total*profit_margin) as total_profit,sum(total) as total_revenue  from walmart group by category order by total_profit desc;

#7 Determine the most common payment method for each branch. Display branch and the preferred_payment_method.
select * from walmart;
#select payment_method,branch,count(*) as total_transaction, rank() over(partition by branch group by payment_method,branch order by count(*)Desc) as ranks from walmart;

with tables_names as(select 
branch,payment_method,count(*) as total_transaction, rank() over(partition by branch order by count(*) desc)as ranks
from walmart
group by payment_method,branch)
select *
from tables_names
where ranks=1;

#Question 8: Category the sales into 3 groups Morning,Afternoon and Evening,
#Find out each of the shift and no of invoices
select * from walmart limit 10;
select branch,  
CASE 
	when extract(hour from (STR_TO_DATE(`time`, '%H:%i:%s')))< 12 then 'morning'
    when extract(hour from (STR_TO_DATE(`time`, '%H:%i:%s'))) between 12 and 17 then 'Afternoon'
    else 'evening'
END day_time,
count(*)
from walmart group by 1,2
order by 1,3 desc;

#9Q-> Identify 5 branches with highest descreses ratio in revenue compare to last year.
#(current year and last year )

select * from walmart;

select *, extract(year from str_to_date(date, '%d/%m/%Y')) as year_sales from walmart;
select distinct year_sales from (select *, extract(year from str_to_date(date, '%d/%m/%Y')) as year_sales from walmart) as abc;
#extract sales from 2023 and then from 2022
#select *, extract(year from str_to_date(date, '%d/%m/%Y')) as year_sales from walmart
with table_2022 as
(
	select branch,sum(total) as total_revenue from walmart where year(str_to_date(date, '%d/%m/%Y')) = 2022 group by branch 
),

table_2023 as
(
	select branch,sum(total) as total_revenue from walmart where year(str_to_date(date,'%d/%m/%Y'))=2023 group by branch
)
select t2022.branch,t2022.total_revenue,t2023.total_revenue,round(((t2022.total_revenue-t2023.total_revenue)/t2022.total_revenue)*100,2) as revenue_decrease_ratio
from table_2022 as t2022
join table_2023 as t2023 on t2022.branch=t2023.branch
where t2022.total_revenue>t2023.total_revenue
order by revenue_decrease_ratio DESC
Limit 5;
