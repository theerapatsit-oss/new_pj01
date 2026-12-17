
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with source_count as (
    select count(*) as row_count
    from (
        select 1
        from "northwind"."raw"."order_details"

        union all

        select 1
        from "northwind"."raw"."legacy_order_details"
    )
),

warehouse_count as (
    select count(*) as row_count
    from "northwind"."main_warehouse"."fact_sales"
)

select
    s.row_count as source_row_count,
    w.row_count as warehouse_row_count,
    w.row_count - s.row_count as difference
from source_count s
cross join warehouse_count w
where s.row_count != w.row_count
  
  
      
    ) dbt_internal_test