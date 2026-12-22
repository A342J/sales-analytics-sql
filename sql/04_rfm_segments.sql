-- RFM segmentation: recency, frequency and monetary scores (1-5 with NTILE), then segments.
with base as (
    select customer_id,
           datediff('day', max(order_date), date '2026-12-31') as recency_days,
           count(distinct order_id)                             as frequency,
           round(sum(net_revenue), 2)                           as monetary
    from sales group by 1
),
scored as (
    select *,
           ntile(5) over (order by recency_days desc) as r_score,
           ntile(5) over (order by frequency)          as f_score,
           ntile(5) over (order by monetary)           as m_score
    from base
)
select case
           when r_score >= 4 and f_score >= 4                 then 'Champions'
           when r_score >= 3 and f_score >= 3                 then 'Loyal'
           when r_score >= 4 and f_score <= 2                 then 'New / promising'
           when r_score <= 2 and f_score >= 3                 then 'At risk'
           when r_score <= 2 and f_score <= 2                 then 'Lost'
           else 'Needs attention'
       end                                    as segment,
       count(*)                               as customers,
       round(avg(recency_days), 0)            as avg_recency_days,
       round(avg(frequency), 2)               as avg_orders,
       round(avg(monetary), 2)                as avg_revenue,
       round(sum(monetary), 2)                as total_revenue
from scored
group by 1
order by total_revenue desc;
