-- Acquisition channel quality: revenue per customer and repeat-purchase rate.
with per_customer as (
    select c.acquisition_channel,
           c.customer_id,
           count(distinct s.order_id)          as orders,
           coalesce(sum(s.net_revenue), 0)     as revenue
    from customers c left join sales s using (customer_id)
    group by 1, 2
)
select acquisition_channel,
       count(*)                                                       as customers,
       round(sum(revenue), 2)                                         as revenue,
       round(avg(revenue), 2)                                         as revenue_per_customer,
       round(100.0 * avg(case when orders >= 2 then 1 else 0 end), 1) as repeat_rate_pct
from per_customer
group by 1
order by revenue_per_customer desc;
