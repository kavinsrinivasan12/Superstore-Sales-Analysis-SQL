-- Superstore Questions:-

-- Q1. write a query to find all the records in technology and furniture category for the orders placed in the year 2020 only.
	
    select *
	from superstore
	where category in ('Furniture','Technology') and
	(order_date between '2020-01-01' and '2020-12-31') ;


-- Q2. Change the Category "Office Supplies" to "School Supplies" only when Ship Mode is "Second Class".

	select *,
    case
    when ship_mode='Second class' then replace(category,'Office Supplies','School Supplies') 
    else
    category
    end Result
	from superstore;
    
-- Q3. Find the number of spaces in Product Name.

	select product_name,
    length(product_name) - length(replace(product_name,' ','')) as Result
	from superstore; 
    
-- Q4. Write a query to find sub-categories where average profit is more than the one tenth of the max profit in that sub-category.
	
    select sub_category, avg(profit) as Avg_Profit
	from superstore
	group by sub_category
	having avg(profit) > 0.1 * max(profit);
        
-- Q5. write a query to print product id and total sales of highest selling products in each category. 

		select a.*
		from (select category, product_id ,
        sum(sales) as TotalSales 
		from superstore 
        group by category, product_id) as a
        
        inner join (
		select category,max(totalsales) as MaxSales
		from  (select category, product_id ,
        sum(sales) as TotalSales 
		from superstore 
        group by category, product_id) as b
        group by category) as c on
        a.category = c.category
        where a.totalsales = c.maxsales;
        
-- Q6- write a query to find premium customers from superstore data. 
	-- Premium customers are those who have 
		-- done more orders than average no of orders per customer.
			
            with cte as (
            select customer_id,
            count(distinct order_id) as Cnt
            from superstore
            group by customer_id)
            
            select *
            from cte
            where Cnt > (select avg(Cnt) from cte);

-- Q7. Write a query to find top 3 and bottom 3 products by sales in each region.

with cte as (    
		select region, product_id,
		sum(sales) as totalsales
		from superstore
        group by region, product_id),
        
cte2 as (
		select * ,
		dense_rank() over(partition by region order by totalsales desc) as Desc_sales,
		dense_rank() over(partition by region order by totalsales ) as Asc_sales
		from cte)
        
select *
from cte2
where Asc_sales <= 3 or Desc_sales <= 3;

-- 8- Among all the sub categories..which sub category had highest month 
	-- over month growth by sales in Jan 2020.
		
        with cte as (
        select sub_category,
		month(order_date) as Mn,
		year(order_date) as Yr,
		sum(sales) as TotalSales
		from superstore
		group by sub_category,
		month(order_date),
		year(order_date)
        order by sub_category,
        		year(order_date),
				month(order_date)
                ),
                
		cte2 as (
        select *,
        lag(totalsales) 
        over(partition by sub_category order by sub_category,Mn,Yr) as prev_sales
        from cte)
        
        select *,
       ( totalsales - prev_sales ) / prev_sales as Growth
       from cte2
       where Mn=1 and Yr=2020
       order by growth desc
       limit 1;
        
-- Q9. Write a query to print top 3 products in each category by year over year sales growth in year 2020.
	
with cte as (
       select category , product_id,
	   year(order_date) as yr,
	   sum(sales) as Totalsales
	   from superstore
	   group by category, product_id, year(order_date)),
       
cte2 as (
	select *,
	lag(totalsales,1,0) over(partition by category, product_id order by category, product_id, yr) as Prevsales
	from cte),
        
cte3 as (
        select *,
        (totalsales - Prevsales) / prevsales as Growth
        from cte2
        where yr=2020),
        
cte4 as (
        select *,
        dense_rank() 
        over(partition by category order by growth desc) as rn
        from cte3)
        
select * 
from cte4
where rn <= 3;
        
-- Q10. write a query to find top 3 products in each category by highest rolling 3 months total sales for Jan 2020.
	
  with cte as (
		select month(order_date) as mn,
        year(order_date) as yr,
        category, product_id,
        sum(sales) Totalsales
        from superstore
        group by month(order_date), year(order_date) , category, product_id),
        
cte2 as (

select *,
sum(totalsales) over(partition by category, product_id order by yr, mn, category, product_id rows between 2 preceding and current row) as rolling_3months
from cte),

cte3 as (
        select *,
        dense_rank() over(partition by category order by rolling_3months) as rn
        from cte2
        where mn=1 and yr=2020
        )
        
select *
from cte3
where rn <= 3;

    