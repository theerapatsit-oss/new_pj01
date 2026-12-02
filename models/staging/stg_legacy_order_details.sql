select
    'lagacy' as order_detail_id
    id as order_detail_id                                     
    order_id,                                        
    product_id,                                      
    quantity,                                        
    unit_price,                                  
    discount ,                                       
    status_id,                                       
    date_allocated,
    date_allocated as date,                        
    purchase_order_id,                               
    inventory_id,  
from {{ source('raw', 'order_details') }}