-- rodrigo9541 · 2026-04-14
-- Diario de bordo: staging dos pedidos. Limpa, tipa e ja converte pra USD usando
-- o macro. Materializo como view: barato e sempre fresco.
with source as (
    select * from {{ ref('raw_orders') }}
)
select
    cast(order_id as varchar)    as order_id,
    cast(customer_id as varchar) as customer_id,
    upper(trim(status))          as status,
    {{ to_usd('amount', 'currency') }} as amount_usd,
    cast(order_ts as timestamp)  as order_ts
from source
where order_id is not null
