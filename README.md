Analisis Penjualan, Pareto Produk & Kinerja Logistik E-Commerce (PostgreSQL & Power BI)


Latar Belakang Proyek

Proyek ini menganalisis lebih dari 110.000 transaksi item dari dataset publik Brazilian E-Commerce (Olist) menggunakan PostgreSQL dan Power BI Desktop. Tujuan utama proyek adalah membangun model data relasional yang bersih, memantau pertumbuhan pendapatan bulanan (Month-over-Month), mengidentifikasi kategori produk penyumbang utama omzet (prinsip Pareto 80/20), serta mengevaluasi ketepatan waktu pengiriman logistik.

Struktur Repositori

• 01_data_cleaning.sql — Skrip pembersihan data, konversi tipe tanggal/numerik, terjemahan kategori produk, dan penggabungan 4 tabel mentah (raw_orders, raw_order_items, raw_products, raw_category_translation) menjadi tabel fakta clean_sales.
• 02_exploratory_analysis.sql — Kumpulan kueri analisis bisnis menggunakan Window Functions (LAG, SUM() OVER), analisis Pareto, dan agregasi multi-tabel (JOIN).
• dashboard_olist.pbix — File proyek dashboard interaktif Power BI yang terhubung langsung ke database PostgreSQL.
• dashboard_olist.png — Tangkapan layar visualisasi dashboard utama.

Proses Pembersihan & Pemodelan Data (Data Cleaning & Modeling)

1. Penyaringan Status Transaksi: Memfilter hanya pesanan berstatus delivered (96.478 pesanan unik / 110.197 item) agar laporan keuangan hanya menghitung pendapatan aktual.
2. Transformasi Waktu & Metrik Logistik: Mengonversi teks waktu menjadi TIMESTAMP, mengekstrak periode bulanan (DATE_TRUNC), serta menghitung selisih hari antara tanggal pengiriman aktual dan estimasi (selisih_hari_kirim).
3. Standardisasi & Terjemahan Kategori: Menggabungkan tabel produk dengan kamus terjemahan menggunakan LEFT JOIN dan COALESCE() untuk mengubah nama kategori bahasa Portugis ke bahasa Inggris yang rapi.

Pertanyaan Bisnis & Temuan Utama (Key Insights)


### 1. Tren Omzet Bulanan & Pertumbuhan Month-over-Month (MoM)

• Teknik SQL: Common Table Expression (WITH) dan Window Function LAG().
• Temuan: Pendapatan perusahaan menunjukkan tren pertumbuhan yang konsisten sepanjang tahun 2017 hingga pertengahan 2018, dengan lonjakan puncak tertinggi terjadi pada November 2017 (~0,99 Juta) yang didorong oleh momentum promo akhir tahun (Black Friday).

### 2. Analisis Pareto (80/20) Kategori Produk

• Teknik SQL: Cumulative Sum / Running Total menggunakan SUM() OVER(ORDER BY ... DESC).
• Temuan: Sebagian kecil kategori produk mendominasi 80% total omzet platform, dipimpin oleh Health Beauty, Watches Gifts, Bed Bath Table, dan Sports Leisure.

### 3. Evaluasi Kinerja Logistik & Ketepatan Pengiriman

| Status Pengiriman | Jumlah Pesanan | Persentase |
| :--- | :---: | :---: |
Tepat Waktu / Lebih Cepat |	89,936	| 93.23 %
Terlambat Ringan (1-7 Hari)	| 3,672 | 3.81 %
Terlambat Parah (> 7 Hari)	| 2,862	| 2.97 %

• Teknik SQL: Logika kondisional CASE WHEN dan kalkulasi proporsi persentase.
• Temuan: Mayoritas besar pesanan berhasil dikirim tepat waktu atau lebih cepat dari tanggal estimasi, sementara hanya sebagian kecil yang mengalami keterlambatan di atas 7 hari.

### 4. Sebaran Geografis Pelanggan (Multi-Table JOIN)

| Provinsi (State) | Kota | Total Transaksi | Total Pembayaran (BRL) |
| :--- | :--- | :---: | :---: |
SP	| Sao Paulo	| 15,045	| 2,107,960
RJ	| Rio De Janeiro	| 6,601	| 1,111,732
MG	| Belo Horizonte	| 2,697	| 405,951
DF	| Brasilia	| 2,071	| 345,199
PR	| Curitiba	| 1,489	| 238,460
RS	| Porto Alegre	| 1,342	| 214,806
SP	| Campinas	| 1,406	| 209,003
BA	| Salvador	| 1,188	| 207,713
SP	| Guarulhos	| 1,144	| 157,736
RJ	| Niteroi	| 825	| 135,448

• Teknik SQL: INNER JOIN antara tabel fakta clean_sales dengan dimensi raw_customers.
• Temuan: Transaksi dan nilai pembayaran tertinggi terkonsentrasi di wilayah tenggara Brasil (khususnya negara bagian SP / São Paulo dan RJ / Rio de Janeiro).

Dashboard Interaktif (Power BI)

Dashboard ini terhubung ke tabel clean_sales dan raw_customers pada PostgreSQL untuk memantau KPI utama (Total Omzet 13,22 Juta dan 96,48 Ribu Pesanan), tren bulanan, peringkat kategori terlaris, serta dilengkapi Slicer interaktif berdasarkan provinsi pelanggan.
