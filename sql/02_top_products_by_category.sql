-- Top 3 products in each category by revenue (window function DENSE_RANK) and their share of the category.
with product_revenue as (
    select category, product_name,
           round(sum(net_revenue), 2) as revenue,
           sum(quantity)              as units
    from sales
    group by 1, 2
),
ranked as (
    select *,
           dense_rank() over (partition by category order by revenue desc)          as rank_in_category,
           round(100.0 * revenue / sum(revenue) over (partition by category), 1)     as share_of_category_pct
    from product_revenue
)
select category, rank_in_category, product_name, revenue, units, share_of_category_pct
from ranked
where rank_in_category <= 3
order by category, rank_in_category;
