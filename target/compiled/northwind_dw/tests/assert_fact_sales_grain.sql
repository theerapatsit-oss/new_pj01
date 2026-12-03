select
    source_system,
    order_id,
    product_key,
    count(*) as n
from "northwind"."main_warehouse"."fact_sales"
group by source_system, order_id, product_key
having count(*) > 1