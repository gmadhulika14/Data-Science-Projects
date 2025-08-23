-- Data Wrangling: 
create database capstone;
use capstone;
Create Table Amazon_Sales ( 
Invoice_ID VARCHAR(50)  NOT NULL,
Branch ENUM('A','B','C') NOT NULL,
City VARCHAR(50) NOT NULL ,
Customer_type VARCHAR(10) NOT NULL,
Gender VARCHAR(10) NOT NULL,
Product_line VARCHAR(100) NOT NULL,
Unit_price DECIMAL NOT NULL,
Quantity SMALLINT NOT NULL,
Tax SMALLINT NOT NULL ,
Total Decimal NOT NULL,
Sales_Date DATE NOT NULL,
Sales_Time TIME NOT NULL,
Payment_Type VARCHAR(50) NOT NULL,
cogs DECIMAL NOT NULL ,
gross_margin_percentage DECIMAL NOT NULL,
gross_income DECIMAL NOT NULL,
Rating DECIMAL NOT NULL
);
select* from Amazon_Sales;


-- Feature Engineering:
-- 1.Add a new column named timeofday to give insight of sales in the Morning, Afternoon and Evening.
alter table Amazon_Sales
add column timeofday varchar(20);

set sql_safe_updates=0;

update Amazon_Sales
set timeofday=(
	Case
		when sales_time between '6:00:00' and '12:00:00' then 'Morning'
		when sales_time between '12:01:00' and '17:00:00' then 'Afternoon'
		when sales_time between '17:01:00' and '20:00:00' then 'Evening'
		else 'Night'
	end
);
select sales_time, timeofday from Amazon_Sales;

-- 2.Add a new column named dayname that contains the extracted days of the week on which the given transaction took place (Mon, Tue, Wed, Thur, Fri).
alter table Amazon_Sales
add column dayname varchar(20);

update Amazon_Sales
set dayname=dayname(Sales_Date);
select Sales_Date, dayname from Amazon_Sales;

-- 3.Add a new column named monthname that contains the extracted months of the year on which the given transaction took place (Jan, Feb, Mar).
alter table Amazon_Sales
add column monthname varchar(20);

update Amazon_Sales
set monthname=monthname(Sales_Date);
select Sales_Date, monthname from Amazon_Sales;


-- Business Questions(EDA):
-- 1.What is the count of distinct cities in the dataset?
select count(distinct city) from Amazon_sales;

-- 2.For each branch, what is the corresponding city?
select distinct city, branch from Amazon_sales;

-- 3.What is the count of distinct product lines in the dataset?
select count(distinct product_line) from Amazon_sales;

-- 4.Which payment method occurs most frequently?
select payment_type, count(payment_type) as occurence
from Amazon_Sales 
group by payment_type
order by occurence desc
limit 1;

-- 5.Which product line has the highest sales?
select product_line, total
from Amazon_Sales
order by total desc
limit 1;

-- 6.How much revenue is generated each month?
select monthname, sum(total) as revenue
from Amazon_Sales
group by monthname
order by revenue desc;

-- 7.In which month did the cost of goods sold reach its peak?
select monthname, sum(cogs)
from Amazon_Sales
group by monthname
order by sum(cogs) desc
limit 1;

-- 8.Which product line generated the highest revenue?
select product_line, sum(total) as revenue
from Amazon_Sales
group by product_line
order by revenue desc
limit 1;

-- 9.In which city was the highest revenue recorded?
select city, sum(total) as revenue
from Amazon_Sales
group by city
order by revenue desc
limit 1;

-- 10.Which product line incurred the highest Value Added Tax?
select product_line, max(tax) as highest_vat
from Amazon_Sales
group by product_line
order by highest_vat desc
limit 1;

-- 11.For each product line, add a column indicating "Good" if its sales are above average, otherwise "Bad."
select product_line, sum(total) as revenue,
case
	when sum(total)> (select sum(total)/count(distinct(product_line)) from Amazon_Sales) then 'Good'
    else 'Bad'
end performance
from Amazon_Sales
group by product_line;

-- 12.Identify the branch that exceeded the average number of products sold.
select branch, sum(Quantity) as product_sold
from Amazon_Sales
group by branch
having product_sold> (select sum(Quantity)/count(distinct(branch)) as avg_Quantity from Amazon_Sales);

-- 13.Which product line is most frequently associated with each gender?
select gender, product_line
from(select gender, product_line, count(*) as sales_count,
Row_number() over(partition by gender order by count(*) desc) as rn
from Amazon_Sales
group by gender, product_line
) ranked_sales
where rn=1;

-- 14.Calculate the average rating for each product line.
select product_line, avg(Rating) as avg_rating
from Amazon_Sales
group by product_line;

-- 15.Count the sales occurrences for each time of day on every weekday.
select dayname, timeofday, count(*) total
from Amazon_Sales
group by dayname, timeofday
order by field(dayname, 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'),
field(timeofday, 'Morning', 'Afternoon', 'Evening', 'Night');

-- 16.Identify the customer type contributing the highest revenue.
select customer_type, sum(total) as revenue
from Amazon_Sales
group by customer_type
order by revenue desc
limit 1;

-- 17.Determine the city with the highest VAT percentage.
select city, max(tax) as vat_percentage
from Amazon_Sales
group by city
order by vat_percentage desc
limit 1;

-- 18.Identify the customer type with the highest VAT payments.
select customer_type, max(tax) as vat_payment
from Amazon_Sales
group by customer_type
order by vat_payment desc
limit 1;

-- 19.What is the count of distinct customer types in the dataset?
select count(distinct(customer_type)) as count_customer_type from Amazon_Sales;

-- 20.What is the count of distinct payment methods in the dataset?
select count(distinct(Payment_type)) as count_payment_method from Amazon_Sales;

-- 21.Which customer type occurs most frequently?
select customer_type from Amazon_Sales
group by customer_type
order by count(*) desc
limit 1;

-- 22.Identify the customer type with the highest purchase frequency.
select customer_type, sum(total) as purchase_frequency
from Amazon_Sales
group by customer_type
order by purchase_frequency desc
limit 1;

-- 23.Determine the predominant gender among customers.
select gender from Amazon_Sales
group by gender
order by count(*) desc
limit 1;

-- 24.Examine the distribution of genders within each branch.
select gender, branch, count(*) as count
from Amazon_Sales
group by gender, branch
order by branch, gender;

-- 25.Identify the time of day when customers provide the most ratings.
select timeofday, count(Rating) as rating_count
from Amazon_Sales
group by timeofday
order by rating_count desc
limit 1;

-- 26.Determine the time of day with the highest customer ratings for each branch.
With ratingcount as(
select branch, timeofday, count(*) as rating_count
from Amazon_Sales
group by branch, timeofday
),
RankedRating as(
select branch, timeofday, rating_count,
	Rank() over(Partition by Branch order by rating_count desc) as rank_num
from ratingcount
)
select branch, timeofday, rating_count
from RankedRating
Where rank_num=1;

-- 27.Identify the day of the week with the highest average ratings.
select dayname, avg(rating) as average_rating
from Amazon_Sales
group by dayname
order by average_rating desc
limit 1;

-- 28.Determine the day of the week with the highest average ratings for each branch.
With Ranked_Rating as(
select branch, dayname, avg(Rating) as average_rating,
Row_number() over(partition by branch order by avg(Rating) desc) as row_num
from Amazon_Sales
group by branch, dayname
)
select branch, dayname, average_rating
from Ranked_Rating
where row_num=1;




