-- p11_subquery_kopma_25430001.sql
-- Subquery dan operasi himpunan Kopma - Pertemuan 11
-- Nama: Aditya Rizaldiansyah | NIM: 25430001
-- Data: kopma_data_lanjutan.sql (data dosen: 30 barang, 30 anggota, 30 nota, 30 pembelian).
-- Hasil yang diharapkan dihitung dari data dosen, sehingga BERBEDA dari contoh buku.
--   C:\xampp\mysql\bin\mysql -u mhs_001 -p -t kopma_001 -e "source p11_subquery_kopma_25430001.sql"

USE kopma_001;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- =========================================
-- D.1 SUBQUERY SKALAR
-- =========================================
-- S1. Barang yang harganya di atas rata-rata harga semua barang
-- Subquery (SELECT AVG(...)) mengembalikan SATU nilai: 6783.33
-- Harapan: 9 barang, dipimpin ATK-009 Kertas HVS A4 (rim) 55000; terendah 7000
--          (buku: 6 barang dipimpin Kopi Susu Kaleng -> data dosen berbeda)
SELECT kode_barang, nama_barang, harga_jual_barang
FROM barang
WHERE harga_jual_barang > (SELECT AVG(harga_jual_barang) FROM barang)
ORDER BY harga_jual_barang DESC, kode_barang;

-- =========================================
-- D.2 NOT IN DIBANDINGKAN NOT EXISTS
-- Pertanyaan: anggota yang tidak pernah berbelanja
-- =========================================
-- S2. Cara 1: NOT IN (SALAH karena daftar mengandung NULL dari nota pembeli umum)
-- Harapan: KOSONG (tidak ada tabel tercetak)
SELECT no_anggota, nama_anggota
FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan);

-- S3. Cara 2: NOT EXISTS (subquery berkorelasi: dijalankan untuk setiap anggota)
-- Harapan: 13 anggota -> A-0503, 0504, 0507, 0509, 0511, 0516, 0519, 0522, 0525, 0527, 0528, 0529, 0530
--          (buku: A-0459 dan A-0466 -> data dosen berbeda)
SELECT a.no_anggota, a.nama_anggota, a.status_anggota
FROM anggota a
WHERE NOT EXISTS (SELECT 1 FROM penjualan p WHERE p.id_anggota = a.id_anggota)
ORDER BY a.no_anggota;

-- S4. Titik Analisis 1: Cara 1 diperbaiki TANPA mengganti NOT IN
-- NULL dibuang dari daftar dengan WHERE id_anggota IS NOT NULL.
-- Harapan: 13 anggota, sama persis dengan S3
SELECT no_anggota, nama_anggota, status_anggota
FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan WHERE id_anggota IS NOT NULL)
ORDER BY no_anggota;

-- =========================================
-- D.3 TABEL TURUNAN (DERIVED TABLE)
-- =========================================
-- S5. Rata-rata total per nota: total per nota dihitung dulu di tabel turunan t
-- Harapan: 23800 (= 714000 / 30 nota)
SELECT ROUND(AVG(t.total), 0) AS rata_nota
FROM (SELECT d.id_penjualan,
             SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total
      FROM detail_penjualan d
      GROUP BY d.id_penjualan) AS t;

-- S6. Titik Analisis 2: AVG langsung pada tabel detail (yang dirata-ratakan adalah BARIS DETAIL)
-- Harapan: 11900 (= 714000 / 60 baris detail), setengah dari S5
SELECT ROUND(AVG(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan), 0) AS rata_baris_detail,
       COUNT(*) AS baris_detail
FROM detail_penjualan d;

-- =========================================
-- D.4 OPERASI HIMPUNAN
-- =========================================
-- S7. Barang yang pernah dibeli dari pemasok DAN pernah terjual (INTERSECT)
-- Harapan: 19 id_barang -> 1, 3, 4, 5, 6, 8, 10, 11, 12, 13, 14, 15, 17, 18, 20, 21, 23, 24, 26
SELECT id_barang FROM detail_pembelian
INTERSECT
SELECT id_barang FROM detail_penjualan
ORDER BY id_barang;

-- S8. Barang yang pernah dibeli dari pemasok TETAPI belum pernah terjual (EXCEPT)
-- Harapan: 6 id_barang -> 2, 9, 19, 25, 28, 30
--          (buku: id_barang 12 Wafer Cokelat -> pada data dosen id 12 adalah Keripik Singkong dan sudah terjual)
SELECT id_barang FROM detail_pembelian
EXCEPT
SELECT id_barang FROM detail_penjualan
ORDER BY id_barang;

-- S9. Hasil S8 dilengkapi nama barang (subquery daftar dengan IN)
-- Harapan: ATK-002 Buku Tulis 58, ATK-009 Kertas HVS A4 (rim), MKN-009 Pisang Sale,
--          MNM-005 Jus Jeruk Kotak, MNM-008 Air Mineral 1500, MNM-010 Yogurt Botol
--          -> sama dengan hasil LEFT JOIN Pertemuan 10 (J4)
SELECT kode_barang, nama_barang
FROM barang
WHERE id_barang IN (SELECT id_barang FROM detail_pembelian
                    EXCEPT
                    SELECT id_barang FROM detail_penjualan)
ORDER BY kode_barang;
