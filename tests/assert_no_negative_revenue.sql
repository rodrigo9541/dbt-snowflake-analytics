-- rodrigo9541 · 2026-04-18
-- Diario de bordo: teste singular. Receita negativa NAO existe. Se aparecer uma
-- linha aqui, o build quebra e eu descubro antes do cliente. Paz de espirito.
select customer_id, lifetime_revenue_usd
from {{ ref('dim_customers') }}
where lifetime_revenue_usd < 0
