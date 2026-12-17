
    

    create  table
      "northwind"."main_warehouse"."dim_product__dbt_tmp"
  
    
    as (
      with products as (
    select * from "northwind"."main_staging"."stg_products"
),

suppliers as (
    select * from "northwind"."main_staging"."stg_suppliers"
)

select
    row_number() over (order by p.product_id) as product_key,
    p.supplier_id,
    p.product_id,
    p.product_code,                                          
    p.product_name,                                          
    p.description,
    coalesce(s.supplier_company, 'N/A') as supplier_company,
    p.standard_cost,                                          
    p.list_price,                                             
    p.reorder_level,                                          
    p.target_level,                                           
    p.quantity_per_unit,                                     
    p.discontinued,                                           
    p.minimum_reorder_quantity,                               
    p.category,                                              
    p.attachments,
    current_timestamp as insertion_timestamp
from products p
left join suppliers s on s.supplier_id = p.supplier_id
    );
    
  