-- p11_latihan_kopma_25430001.sql
-- Latihan dan Modifikasi (E) Kopma - Pertemuan 11
-- Nama: Aditya Rizaldiansyah | NIM: 25430001
-- Data: kopma_data_lanjutan.sql (data dosen)
--   C:\xampp\mysql\bin\mysql -u mhs_001 -p -t kopma_001 -e "source p11_latihan_kopma_25430001.sql"

USE kopma_001;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- =========================================
-- E.1 TIGA VERSI SETARA: barang yang pernah dibeli DAN pernah terjual
-- Harapan ketiganya: 19 baris, jumlah dan isi sama (id 1, 3, 4, 5, 6, 8, 10, 11, 12, 13, 14, 15, 17, 18, 20, 21, 23, 24, 26)
-- Agar mudah dibandingkan, setiap versi juga dihitung jumlah barisnya.
-- =========================================
-- E1a. INTERSECT
SELECT 'INTERSECT' AS versi, COUNT(*) AS jumlah, GROUP_CONCAT(id_barang ORDER BY id_barang) AS daftar_id
FROM (SELECT id_barang FROM detail_pembelian
      INTERSECT
      SELECT id_barang FROM detail_penjualan) AS t;

-- E1b. IN (subquery daftar); DISTINCT karena satu barang dapat dibeli lebih dari sekali
SELECT 'IN' AS versi, COUNT(*) AS jumlah, GROUP_CONCAT(id_barang ORDER BY id_barang) AS daftar_id
FROM (SELECT DISTINCT db.id_barang
      FROM detail_pembelian db
      WHERE db.id_barang IN (SELECT dp.id_barang FROM detail_penjualan dp)) AS t;

-- E1c. EXISTS (subquery berkorelasi)
SELECT 'EXISTS' AS versi, COUNT(*) AS jumlah, GROUP_CONCAT(id_barang ORDER BY id_barang) AS daftar_id
FROM (SELECT DISTINCT db.id_barang
      FROM detail_pembelian db
      WHERE EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.id_barang = db.id_barang)) AS t;

-- =========================================
-- E.2 DAFTAR KONTAK GABUNGAN ANGGOTA DAN PEMASOK (UNION ALL)
-- Kolom kedua sisi harus setara: nama, telepon, jenis. NULL ditampilkan '-'.
-- =========================================
-- E2a. Ringkasan jumlah kontak per jenis
-- Harapan: anggota 30, pemasok 30 (total 60)
SELECT jenis, COUNT(*) AS jumlah
FROM (SELECT nama_anggota AS nama, IFNULL(no_hp_anggota, '-') AS telepon, 'anggota' AS jenis FROM anggota
      UNION ALL
      SELECT nama_pemasok, IFNULL(telepon_pemasok, '-'), 'pemasok' FROM pemasok) AS kontak
GROUP BY jenis;

-- E2b. Daftar lengkap, urut nama
-- Harapan: 60 baris, diawali "Agus S." (anggota) dan "Ahmad F." (anggota)
SELECT nama_anggota AS nama, IFNULL(no_hp_anggota, '-') AS telepon, 'anggota' AS jenis
FROM anggota
UNION ALL
SELECT nama_pemasok, IFNULL(telepon_pemasok, '-'), 'pemasok'
FROM pemasok
ORDER BY nama;
