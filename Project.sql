use flipkart;

select count(*) from flip;

-- Data Cleaning 

-- 1 check Total Records

select count(*) as Total_Rows from flip;

-- 2 find the null values in size

select count(*) as null_in_size from flip where size is null;

-- 3 Replace null values with "not applicable"

update flip set size = "not applicable" where size is null;

-- 4 check the duplicate product IDs

select * from flip;
select product_id,count(*) as duplicate_count from flip group by product_id having count(*) > 1;

-- DESCRIPTIVE ANALYSIS

-- 5 Total Revenue Generated

select round(sum(final_price * units_sold),2) as total_revenue from flip;

-- 6 Category-wise Revenue
select  category,
		round(sum(final_price * units_sold),2) as revenue 
        from flip 
        group by category 
        order by revenue desc;

-- 7 Brand-wise Total Sales
select  brand,
		sum(units_sold) as Total_Units_sold 
		from flip 
        group by brand 
        order by total_units_sold desc;

-- 8 Average Rating by Categories
select category,
		round(avg(rating),2) as AVG_Rating
        from flip 
        group by category
        order by AVG_Rating desc;

-- 9 Discount Distribution
select discount_percent,
		count(*) as product_count
        from flip
        group by discount_percent
        order by discount_percent;

-- 10 Returnable vs Non-returnable sales
select is_returnable, 
		sum(units_sold) as units_sold
        from flip
        group by is_returnable;



-- Business problem analysis

-- 11 Dose higher discount increase sales ? 
select 
	case 
		when discount_percent between 0 and 10 then '0-10%'
        when discount_percent between 11 and 30 then '11-30%'
        when discount_percent between 31 and 50 then '31-50%'
        else '50%+'
	end as discount_range,
    round(avg(units_sold),2) as AVG_units_sold
    from flip
    group by discount_range
    order by AVG_units_sold desc;
    
-- 12 Low rated but high-selling porudcts 
select 
	product_name,
    units_sold
    from flip 
    where rating < 3.5
    order by units_sold desc
    limit 10;
	
-- 13 high-rated but low-selling products 
select 
		product_name,rating,units_sold
        from flip 
        where rating >= 4.5
        order by units_sold asc
        limit 10;
	
-- 14 Top 10 products by revenue
select 
		product_name,
        round(final_price * units_sold,2) as revenue
        from flip 
        order by revenue desc
        limit 10;
        
-- 15 seller-wise revenue
select 
		seller,
        round(sum(final_price * units_sold),2) as seller_revenue
        from flip
        group by seller
        order by seller_revenue desc;
        
-- 16 City-wise revenue contribution
select seller_city,
		round(sum(final_price * units_sold),2) as city_revenue
        from flip 
        group by seller_city
        order by city_revenue desc;

-- 17 Inventory risk: high sales but low stock
select 
		product_name,stock_available,units_sold
        from flip
        where stock_available < 20
        order by units_sold desc;
        
-- 18 Rank products by reveue within category
select 
		category,
        product_name,
        round(final_price * units_sold,2) as revenue,
        rank() over(partition by category order by final_price * units_sold desc)as category_rank
        from flip;

-- 19 Category average vs product sales

with avg_category as (
	select category,avg(units_sold) as avg_units
    from flip 
	group by category
)
select
	f.product_name,f.units_sold,c.avg_units
from flip f 
join avg_category c
on f.category = c.category
where f.units_sold > c.avg_units;
	
-- 20 product performance tagging
select 
		product_name,
        units_sold,
        case 
			when units_sold >= 400 then "high performance"
            when units_sold between 200 and 399 then "average performance"
            else "low performance"
		end as perfornamce_tag
	from flip;

-- 21 running total of revenue
select 
		listing_date,
        round(sum(final_price * units_sold)
        over(order by listing_date),2) as running_revenue
from flip;

-- 22 seller rating vs sales correlation
select 
		seller,
        round(avg(seller_rating),2) as avg_seller_rating,
        sum(units_sold) as total_units_sold
from flip 
group by seller
order by total_units_sold desc;

