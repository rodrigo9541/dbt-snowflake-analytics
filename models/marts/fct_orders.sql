-- rodrigo9541 · 2026-04-16
-- Diario de bordo: a fato de pedidos. So o que virou receita (cancelado fica de
-- fora). Materializo como tabela porque o dashboard bate aqui o tempo todo.
select
    order_id,
    customer_id,
    status,
    amount_usd,
    cast(order_ts as date) as order_date
from {{ ref('stg_orders') }}
where status in ('PLACED', 'SHIPPED', 'DELIVERED')
