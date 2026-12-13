-- p09_agregasi_kopma_25430001.sql
-- Fungsi agregat dan GROUP BY Kopma - Pertemuan 9
-- Nama: Aditya Rizaldiansyah | NIM: 25430001
-- Data: kopma_data_lanjutan.sql (data dosen: 30 nota, 1 September - 27 Oktober 2026).
-- Catatan: data dosen BERBEDA dari contoh buku (75 nota), sehingga semua hasil yang
-- diharapkan di bawah dihitung dari data dosen, bukan disalin dari buku.
--
-- Jalankan dengan --force agar kueri setelah galat yang DISENGAJA (TA1) tetap dijalankan:
--   C:\xampp\mysql\bin\mysql -u mhs_001 -p -t --force kopma_001 -e "source p09_agregasi_kopma_25430001.sql"

USE kopma_001;

-- =========================================
-- D.1 MENYIAPKAN MODE DAN DATA
-- =========================================
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- A1. Jumlah dan rentang nota
-- Harapan: 30 nota, awal 2026-09-01 08:00:00, akhir 2026-10-27 09:13:00
SELECT COUNT(*) AS nota, MIN(tgl_penjualan) AS awal, MAX(tgl_penjualan) AS akhir
FROM penjualan;

-- =========================================
-- D.2 TOTAL SATU NOTA
-- =========================================

-- A2. Total nota PJ-2609-0001 (pertanyaan yang tertunda dari Pertemuan 7)
-- Harapan: 1 baris -> PJ-2609-0001, jumlah 10500.00 (3 penggaris x 3500)
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;

-- A3. Titik Analisis 1: no_nota_penjualan dihapus dari GROUP BY (GALAT DISENGAJA)
-- Harapan: ERROR 1055 ... 'kopma_001.p.no_nota_penjualan' isn't in GROUP BY
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan;

-- =========================================
-- D.3 LAPORAN OMZET HARIAN DAN BULANAN (KI-01)
-- =========================================

-- A4. KI-01 Omzet harian minggu pertama September dengan baris total (WITH ROLLUP)
-- Harapan: 4 tanggal + 1 baris total
--   2026-09-01: 1 nota, 10500 | 2026-09-02: 2 nota, 59000 | 2026-09-04: 1 nota, 14000
--   2026-09-07: 1 nota, 11500 | NULL (total): 5 nota, 95000
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- A5. KI-01 Omzet bulanan dengan baris total
-- Harapan: 2026-09: 18 nota, 470500 | 2026-10: 12 nota, 243500 | NULL: 30 nota, 714000
-- (Buku: September 39 nota Rp691.000, Oktober 36 nota Rp507.500 -> berbeda karena data dosen berbeda)
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;

-- A6. Titik Analisis 2: COUNT(*) dibanding COUNT(DISTINCT p.id_penjualan), September
-- Harapan: baris_detail 36, nota 18 (satu nota punya rata-rata 2 baris detail)
SELECT COUNT(*) AS baris_detail,
       COUNT(DISTINCT p.id_penjualan) AS nota
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-10-01';

-- =========================================
-- D.4 MENYARING KELOMPOK DENGAN HAVING
-- =========================================

-- A7. Kasir yang melayani lebih dari 20 nota (batas dari buku)
-- Harapan: KOSONG. Pada data dosen kasir terbanyak hanya melayani 8 nota.
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20;

-- A8. Batas disesuaikan dengan data dosen: kasir yang melayani lebih dari 5 nota
-- Harapan: 3 baris -> K01 Dimas 8, K02 Sari 8, K03 Rina 8
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 5
ORDER BY pt.kode_petugas;

-- A9. Barang yang total qty terjualnya kurang dari 10
-- Harapan: 19 baris, paling sedikit ATK-005 Map Plastik (1).
-- Catatan: barang yang SAMA SEKALI belum terjual tidak muncul karena JOIN hanya
-- mengambil barang yang punya detail penjualan (dibahas di Pertemuan 10, LEFT JOIN).
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS qty_terjual
FROM barang b
JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING SUM(d.qty_detail_penjualan) < 10
ORDER BY qty_terjual, b.kode_barang;

-- A10. Titik Analisis 3: rata-rata belanja per nota, khusus pembeli anggota
-- Syarat "anggota saja" ditulis di WHERE karena menyaring BARIS sebelum dikelompokkan.
-- Harapan: 1 baris -> nota_anggota 24, total_belanja 598500.00, rata_per_nota 24937.50
SELECT COUNT(DISTINCT p.id_penjualan) AS nota_anggota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_belanja,
       ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)
             / COUNT(DISTINCT p.id_penjualan), 2) AS rata_per_nota
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.id_anggota IS NOT NULL;
