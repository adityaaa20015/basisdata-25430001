-- p07_latihan_kopma_25430001.sql
-- Latihan dan Modifikasi (E) Kopma - Pertemuan 7
-- Nama: Aditya Rizaldiansyah | NIM: 25430001
-- Dijalankan dengan akun mhs_001 pada data p06_data_kopma_25430001.sql

USE kopma_001;

-- =========================================
-- E.1 NAMA KAPITAL DAN HARGA FORMAT "Rp4.000"
-- =========================================
-- Harapan: 4 baris urut kode_barang:
--   ATK-001 PULPEN GEL 0.5  Rp4.000
--   ATK-002 BUKU TULIS 58   Rp6.500
--   MKN-001 ROTI COKELAT    Rp5.000
--   MNM-001 AIR MINERAL 600 Rp4.000
SELECT kode_barang,
       UPPER(nama_barang) AS nama_barang,
       CONCAT('Rp', FORMAT(harga_jual_barang, 0, 'id_ID')) AS harga
FROM barang
ORDER BY kode_barang;

-- =========================================
-- E.2 KESALAHAN SEMANTIK: OR TANPA TANDA KURUNG
-- Pertanyaan: barang kategori ATK atau minuman yang stoknya di bawah 50
-- =========================================

-- SALAH: AND dikerjakan lebih dulu daripada OR, sehingga dibaca
--        kategori = 'ATK' OR (kategori = 'minuman' AND stok < 50)
-- Harapan (hasil salah): 3 baris -> ATK-001 (117), ATK-002 (78), MNM-001 (47)
--        ATK ikut tampil walaupun stoknya jauh di atas 50
SELECT kode_barang, nama_barang, kategori_barang, stok_barang
FROM barang
WHERE kategori_barang = 'ATK' OR kategori_barang = 'minuman' AND stok_barang < 50
ORDER BY kode_barang;

-- BENAR: syarat OR dikurung lebih dulu
-- Harapan: 1 baris -> MNM-001 Air Mineral 600, stok 47
SELECT kode_barang, nama_barang, kategori_barang, stok_barang
FROM barang
WHERE (kategori_barang = 'ATK' OR kategori_barang = 'minuman') AND stok_barang < 50
ORDER BY kode_barang;
