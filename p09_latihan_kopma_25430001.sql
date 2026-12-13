-- p09_latihan_kopma_25430001.sql
-- Latihan dan Modifikasi (E) Kopma - Pertemuan 9
-- Nama: Aditya Rizaldiansyah | NIM: 25430001
-- Data: kopma_data_lanjutan.sql (data dosen, 30 nota)
--   C:\xampp\mysql\bin\mysql -u mhs_001 -p -t kopma_001 -e "source p09_latihan_kopma_25430001.sql"

USE kopma_001;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- =========================================
-- E.1 TOTAL NOTA DENGAN DISKON 5% ANGGOTA AKTIF (AB-02), DIBANDINGKAN DENGAN BAYAR
-- Hanya nota yang kembaliannya lebih dari Rp4.000.
-- LEFT JOIN anggota agar nota pembeli umum (id_anggota NULL) tetap ikut dihitung.
-- Syarat kembalian ditulis di HAVING karena memakai hasil SUM (nilai kelompok).
-- =========================================
-- Harapan: 12 nota, urut nomor nota:
--   PJ-2609-0001 (10025), 0002 (4100), 0003 (4850), 0005 (8500), 0006 (6800), 0009 (7000),
--   0013 (7200), 0014 (5300), 0017 (9000), PJ-2610-0003 (8425), 2610-0011 (8000), 2610-0012 (4400)
-- PJ-2609-0010 dan PJ-2609-0015 kembaliannya tepat 4000, jadi TIDAK ikut (syaratnya > 4000).
SELECT p.no_nota_penjualan,
       IFNULL(a.status_anggota, 'umum') AS pembeli,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total,
       ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)
             * IF(a.status_anggota = 'aktif', 0.95, 1), 2) AS tagihan,
       p.bayar_penjualan,
       p.bayar_penjualan - ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)
             * IF(a.status_anggota = 'aktif', 0.95, 1), 2) AS kembalian
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
LEFT JOIN anggota a ON a.id_anggota = p.id_anggota
GROUP BY p.id_penjualan, p.no_nota_penjualan, a.status_anggota, p.bayar_penjualan
HAVING p.bayar_penjualan - ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)
             * IF(a.status_anggota = 'aktif', 0.95, 1), 2) > 4000
ORDER BY p.no_nota_penjualan;

-- =========================================
-- E.2 OMZET PER KATEGORI PER BULAN DENGAN WITH ROLLUP
-- =========================================
-- Harapan: 9 baris
--   2026-09 ATK 209500 | makanan 186000 | minuman 75000 | NULL 470500 (subtotal September)
--   2026-10 ATK  94000 | makanan  89500 | minuman 60000 | NULL 243500 (subtotal Oktober)
--   NULL    NULL 714000 (total keseluruhan)
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       b.kategori_barang,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m'), b.kategori_barang WITH ROLLUP;
