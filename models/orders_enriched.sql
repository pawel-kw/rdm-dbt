select
  o.order_id,
  o.customer_id,
  o.order_date,
  o.amount_usd,

  o.country_code,
  c.country_name,
  c.region,

  o.product_sku,
  p.product_name,
  p.category
from {{ ref('orders') }} as o
left join {{ ref('country_codes') }} as c
  on o.country_code = c.country_code
left join {{ ref('product_categories') }} as p
  on o.product_sku = p.product_sku
