select
    source_system,
    order_id,
    net_amount,
    quantity,
    unit_price,
    discount
from {{ ref('fact_sales') }}
where net_amount < 0
