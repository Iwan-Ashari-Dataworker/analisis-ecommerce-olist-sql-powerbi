WITH omzet_bulanan AS (
    SELECT 
        bulan_transaksi,
        COUNT(DISTINCT order_id) AS total_pesanan,
        ROUND(SUM(harga_produk), 0) AS total_omzet
    FROM clean_sales
    WHERE bulan_transaksi BETWEEN '2017-01-01' AND '2018-08-01'
    GROUP BY bulan_transaksi
)
SELECT 
    bulan_transaksi,
    total_pesanan,
    total_omzet,
    LAG(total_omzet) OVER(ORDER BY bulan_transaksi) AS omzet_bulan_lalu,
    ROUND(
        (total_omzet - LAG(total_omzet) OVER(ORDER BY bulan_transaksi)) 
        / NULLIF(LAG(total_omzet) OVER(ORDER BY bulan_transaksi), 0) * 100, 
    2) AS pertumbuhan_mom_persen
FROM omzet_bulanan
ORDER BY bulan_transaksi;
WITH omzet_kategori AS (
    SELECT 
        kategori_produk,
        ROUND(SUM(harga_produk), 0) AS omzet_kategori
    FROM clean_sales
    GROUP BY kategori_produk
),
akumulasi_pareto AS (
    SELECT 
        kategori_produk,
        omzet_kategori,
        SUM(omzet_kategori) OVER(ORDER BY omzet_kategori DESC) AS omzet_kumulatif,
        SUM(omzet_kategori) OVER() AS total_omzet_keseluruhan
    FROM omzet_kategori
)
SELECT 
    kategori_produk,
    omzet_kategori,
    ROUND((omzet_kumulatif / total_omzet_keseluruhan) * 100, 2) AS persentase_kumulatif
FROM akumulasi_pareto
WHERE (omzet_kumulatif / total_omzet_keseluruhan) <= 0.80
ORDER BY omzet_kategori DESC;

SELECT 
    CASE 
        WHEN selisih_hari_kirim <= 0 THEN '1. Tepat Waktu / Lebih Cepat'
        WHEN selisih_hari_kirim BETWEEN 1 AND 7 THEN '2. Terlambat Ringan (1-7 Hari)'
        ELSE '3. Terlambat Parah (> 7 Hari)'
    END AS status_pengiriman,
    COUNT(DISTINCT order_id) AS jumlah_pesanan,
    ROUND(
        COUNT(DISTINCT order_id) * 100.0 / SUM(COUNT(DISTINCT order_id)) OVER(), 
    2) AS persentase_pesanan
FROM clean_sales
WHERE selisih_hari_kirim IS NOT NULL
GROUP BY status_pengiriman
ORDER BY status_pengiriman;
SELECT 
    c.customer_state AS provinsi_state,
    INITCAP(c.customer_city) AS kota,
    COUNT(DISTINCT s.order_id) AS total_transaksi,
    ROUND(SUM(s.total_bayar), 0) AS total_pembayaran_termasuk_ongkir
FROM clean_sales s
INNER JOIN raw_customers c 
    ON s.customer_id = c.customer_id
GROUP BY c.customer_state, c.customer_city
ORDER BY total_pembayaran_termasuk_ongkir DESC
LIMIT 10;


