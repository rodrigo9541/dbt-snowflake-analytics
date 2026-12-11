-- rodrigo9541 · 2026-04-16
-- Diario de bordo: dimensao de cliente com metricas de vida. left join pra nao
-- perder cliente que ainda nao comprou (receita 0, nao NULL). Detalhe que ja me
-- custou caro esquecer no passado.
select
    c.customer_id,
    c.country,
    count(distinct o.order_id)                 as total_orders,
    coalesce(round(sum(o.amount_usd), 2), 0)   as lifetime_revenue_usd
from {{ ref('stg_customers') }} c
left join {{ ref('fct_orders') }} o
    on c.customer_id = o.customer_id
group by 1, 2
