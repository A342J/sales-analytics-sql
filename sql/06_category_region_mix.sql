-- Revenue by category and region with each region's share (pivot-style with FILTER).
select category,
       round(sum(net_revenue), 2)                                       as total_revenue,
       round(sum(net_revenue) filter (where region = 'North'), 2)       as north,
       round(sum(net_revenue) filter (where region = 'South'), 2)       as south,
       round(sum(net_revenue) filter (where region = 'West'), 2)        as west,
       round(sum(net_revenue) filter (where region = 'East'), 2)        as east,
       round(100.0 * sum(net_revenue) / sum(sum(net_revenue)) over (), 1) as share_pct
from sales
group by 1
order by total_revenue desc;
