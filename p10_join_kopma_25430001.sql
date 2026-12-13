-- p10_join_kopma_25430001.sql
-- Menghubungkan tabel dengan JOIN - Kopma, Pertemuan 10
-- Nama: Aditya Rizaldiansyah | NIM: 25430001
-- Data: kopma_data_lanjutan.sql (data dosen: 30 barang, 30 anggota, 30 nota, 60 baris detail).
-- Hasil yang diharapkan dihitung dari data dosen, sehingga BERBEDA dari contoh buku (75 nota).
--   C:\xampp\mysql\bin\mysql -u mhs_001 -p -t kopma_001 -e "source p10_join_kopma_25430001.sql"

USE kopma_001;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- =========================================
-- D.1 INNER JOIN: BARANG TERLARIS OKTOBER (KI-02)
-- Jalur ERD: barang -< detail_penjualan >- penjualan
-- =========================================
-- J1. Lima barang dengan qty terjual terbanyak pada Oktober 2026
-- Ditambah b.kode_barang di ORDER BY agar urutan barang yang jumlahnya sama selalu tetap.
-- Harapan: MKN-005 Mi Instan Goreng 8 | ATK-008 Stabilo 7 | MKN-010 Permen Mint 7 |
--          ATK-001 Pulpen Gel 0.5 4 | MKN-007 Roti Keju 4
--          (beberapa barang lain juga terjual 4; urutan kode_barang menentukan yang tampil)
-- (Buku: Roti Cokelat 18 dan Penghapus 15 -> berbeda karena data dosen berbeda)
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS terjual
FROM detail_penjualan d
JOIN barang b    ON b.id_barang    = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY terjual DESC, b.kode_barang
LIMIT 5;

-- J2. Titik Analisis 1: barang yang terjual pada Oktober TETAPI stoknya di bawah minimum
-- Informasi untuk petugas gudang: barang apa, stok sekarang, batas minimum,
-- kekurangan terhadap batas, dan seberapa cepat terjual bulan ini.
-- Harapan: 4 baris -> MKN-007 Roti Keju (stok 3, min 8, kurang 5, terjual 4),
--          MKN-001 Roti Cokelat (6, 10, 4, 2), MNM-003 Kopi Susu Kaleng (4, 10, 6, 2),
--          MKN-004 Wafer Cokelat (0, 10, 10, 1)
SELECT b.kode_barang, b.nama_barang, b.stok_barang, b.stok_min_barang,
       b.stok_min_barang - b.stok_barang AS kurang,
       SUM(d.qty_detail_penjualan) AS terjual_oktober
FROM barang b
JOIN detail_penjualan d ON d.id_barang    = b.id_barang
JOIN penjualan p        ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
  AND b.stok_barang < b.stok_min_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang, b.stok_barang, b.stok_min_barang
ORDER BY terjual_oktober DESC, b.kode_barang;

-- =========================================
-- D.2 JOIN TIGA TABEL: ANGGOTA BELANJA TERBESAR (KI-04)
-- Jalur ERD: anggota -< penjualan -< detail_penjualan
-- =========================================
-- J3. Lima anggota dengan total belanja terbesar
-- Harapan: A-0501 Ahmad F. 4 nota 76500 | A-0502 Bunga L. 3 nota 69500 |
--          A-0508 Intan M. 2 nota 60500 | A-0513 Nurul A. 1 nota 51000 | A-0505 Fajar H. 2 nota 45000
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS belanja
FROM anggota a
JOIN penjualan p        ON p.id_anggota   = a.id_anggota
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY belanja DESC
LIMIT 5;

-- =========================================
-- D.3 LEFT JOIN: BARANG YANG BELUM PERNAH TERJUAL
-- Jalur ERD: barang -< detail_penjualan (LEFT: semua barang tetap tampil)
-- =========================================
-- J4. COUNT(d.id_barang): NULL tidak dihitung -> barang tanpa pasangan bernilai 0
-- Harapan: 6 barang -> ATK-002 Buku Tulis 58, ATK-009 Kertas HVS A4 (rim), MKN-009 Pisang Sale,
--          MNM-005 Jus Jeruk Kotak, MNM-008 Air Mineral 1500, MNM-010 Yogurt Botol
-- (Buku: hanya MKN-004 Wafer Cokelat; pada data dosen Wafer Cokelat sudah terjual 9)
SELECT b.kode_barang, b.nama_barang, COUNT(d.id_barang) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0
ORDER BY b.kode_barang;

-- J5. Titik Analisis 2: COUNT(*) menghitung baris NULL hasil LEFT JOIN sebagai 1 baris
-- Harapan: KOSONG (tidak ada tabel tercetak), karena keenam barang di atas kini bernilai 1
SELECT b.kode_barang, b.nama_barang, COUNT(*) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(*) = 0;

-- J6. Bukti: keenam barang yang sama dengan COUNT(*) dan COUNT(d.id_barang) berdampingan
-- Harapan: 6 baris; hitung_bintang 1, hitung_kolom 0
SELECT b.kode_barang, COUNT(*) AS hitung_bintang, COUNT(d.id_barang) AS hitung_kolom
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang
HAVING COUNT(d.id_barang) = 0
ORDER BY b.kode_barang;

-- =========================================
-- D.4 MEMBUKTIKAN PERKALIAN KARTESIUS
-- =========================================
-- J7. Jumlah baris masing-masing tabel
-- Harapan: penjualan 30, detail_penjualan 60
SELECT (SELECT COUNT(*) FROM penjualan) AS penjualan,
       (SELECT COUNT(*) FROM detail_penjualan) AS detail_penjualan;

-- J8. Tanpa syarat penggabungan (SALAH, tetapi tidak ada galat)
-- Harapan: 1800 = 30 x 60
SELECT COUNT(*) AS tanpa_syarat FROM penjualan, detail_penjualan;

-- J9. Dengan syarat penggabungan
-- Harapan: 60 = jumlah baris detail_penjualan (setiap detail punya tepat satu nota)
SELECT COUNT(*) AS dengan_syarat
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan;
