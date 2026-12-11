-- rodrigo9541 · 2026-04-14
-- Diario de bordo: staging dos clientes. So arruma o pais e o id. Simples assim.
select
    cast(customer_id as varchar) as customer_id,
    upper(trim(country))         as country
from {{ ref('raw_customers') }}
where customer_id is not null
