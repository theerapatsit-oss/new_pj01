select
    source_system,
    order_id,
    net_amount,
    quantity,
    unit_price,
    discount
from "northwind"."main_warehouse"."fact_sales"
where net_amount < 0