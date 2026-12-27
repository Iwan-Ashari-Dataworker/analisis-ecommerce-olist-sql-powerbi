CREATE TABLE clean_sales AS
WITH orders_bersih AS (
    SELECT 
        order_id,
        customer_id,
        order_status,
        CAST(NULLIF(order_purchase_timestamp, '') AS TIMESTAMP) AS tanggal_beli,
        CAST(NULLIF(order_delivered_customer_date, '') AS TIMESTAMP) AS tanggal_sampai,
        CAST(NULLIF(order_estimated_delivery_date, '') AS TIMESTAMP) AS estimasi_sampai
    FROM raw_orders
    WHERE order_status = 'delivered'
),

items_bersih AS (
    SELECT 
        order_id,
        CAST(TRIM(BOTH '{}' FROM order_item_id::VARCHAR) AS INTEGER) AS urutan_item,
        product_id,
        CAST(TRIM(BOTH '{}' FROM price::VARCHAR) AS NUMERIC) AS harga_produk,
        CAST(TRIM(BOTH '{}' FROM freight_value::VARCHAR) AS NUMERIC) AS ongkos_kirim,
        (CAST(TRIM(BOTH '{}' FROM price::VARCHAR) AS NUMERIC) + CAST(TRIM(BOTH '{}' FROM freight_value::VARCHAR) AS NUMERIC)) AS total_bayar
    FROM raw_order_items
)

SELECT 
    o.order_id,
    o.customer_id,
    o.tanggal_beli,
    DATE_TRUNC('month', o.tanggal_beli)::DATE AS bulan_transaksi,
    EXTRACT(DAY FROM (o.tanggal_sampai - o.estimasi_sampai)) AS selisih_hari_kirim,
    i.urutan_item,
    i.product_id,
    INITCAP(REPLACE(COALESCE(t.product_category_name_english, p.product_category_name, 'uncategorized'), '_', ' ')) AS kategori_produk,
    i.harga_produk,
    i.ongkos_kirim,
    i.total_bayar
FROM orders_bersih o
INNER JOIN items_bersih i 
    ON o.order_id = i.order_id
LEFT JOIN raw_products p 
    ON i.product_id = p.product_id
LEFT JOIN raw_category_translation t 
    ON p.product_category_name = t.product_category_name;
