-- Monthly revenue, orders, average order value and month-over-month growth (window function LAG).
with monthly as (
    select order_month,
           round(sum(net_revenue), 2)                     as revenue,
           count(distinct order_id)                       as orders,
           count(distinct customer_id)                    as active_customers
    from sales
    group by 1
)
select order_month,
       revenue,
       orders,
       active_customers,
       round(revenue / orders, 2)                                        as avg_order_value,
       round(100.0 * (revenue - lag(revenue) over w) / lag(revenue) over w, 1) as mom_growth_pct,
       round(sum(revenue) over (partition by year(order_month) order by order_month), 2) as ytd_revenue
from monthly
window w as (order by order_month)
order by order_month;
