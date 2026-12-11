-- rodrigo9541 · 2026-04-12
-- Diario de bordo: a conversao pra USD num macro so. Cansei de ver cada analista
-- hardcodar cotacao diferente no SQL dele. Agora e UMA fonte da verdade. Moeda
-- desconhecida vira NULL de proposito, e o teste not_null pega na hora.
{% macro to_usd(amount, currency) %}
  round({{ amount }} * case upper({{ currency }})
    when 'USD' then 1.0
    when 'BRL' then 0.19
    when 'EUR' then 1.08
    when 'MXN' then 0.055
    else null end, 2)
{% endmacro %}
