
    
    

select
    shipper_id as unique_field,
    count(*) as n_records

from "northwind"."main_warehouse"."dim_shipper"
where shipper_id is not null
group by shipper_id
having count(*) > 1


