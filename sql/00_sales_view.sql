-- Base view: one row per order line with net revenue. Returned orders are excluded from revenue.
create or replace view sales as
select
    o.order_id,
    o.customer_id,
    cast(o.order_date as date)                                  as order_date,
    date_trunc('month', cast(o.order_date as date))             as order_month,
    o.channel,
    c.region,
    p.category,
    p.product_name,
    l.quantity,
    round(l.quantity * l.unit_price * (1 - l.discount), 2)      as net_revenue
from orders o
join order_lines l using (order_id)
join products p using (product_id)
join customers c using (customer_id)
where o.status = 'Completed';
