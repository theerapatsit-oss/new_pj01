
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  select
    source_system,
    order_id,
    net_amount,
    quantity,
    unit_price,
    discount
from "northwind"."main_warehouse"."fact_sales"
where net_amount < 0
  
  
      
    ) dbt_internal_test