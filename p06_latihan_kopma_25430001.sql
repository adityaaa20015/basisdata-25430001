-- p06_latihan_kopma_25430001.sql
-- Latihan dan Modifikasi Pertemuan 6 (Kopma)
-- Dijalankan dengan akun mhs_001 SETELAH p05_ddl_kopma dan p06_data_kopma

USE kopma_001;
SET SESSION sql_safe_updates = 1;

-- =========================================
-- PERSIAPAN: nota lama Lestari Wulan (id_anggota 3) saat masih aktif
-- =========================================
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2401-0015', '2024-01-15 09:30:00', 1, 3, 15000);

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 2, id_barang, 2, harga_jual_barang FROM barang WHERE kode_barang = 'ATK-002';

-- =========================================
-- LATIHAN 1: arsip anggota nonaktif yang mendaftar sebelum 2025
-- =========================================
DROP TABLE IF EXISTS anggota_arsip;
CREATE TABLE anggota_arsip LIKE anggota;

INSERT INTO anggota_arsip
SELECT * FROM anggota a
WHERE a.status_anggota = 'nonaktif'
  AND a.tgl_daftar_anggota < '2025-01-01'
  AND NOT EXISTS (SELECT 1 FROM penjualan p WHERE p.id_anggota = a.id_anggota);

DELETE FROM anggota
WHERE status_anggota = 'nonaktif'
  AND tgl_daftar_anggota < '2025-01-01'
  AND NOT EXISTS (SELECT 1 FROM penjualan p WHERE p.id_anggota = anggota.id_anggota)
  AND id_anggota > 0;

-- =========================================
-- LATIHAN 2: harga makanan naik 5%, dibulatkan ke ratusan terdekat
-- =========================================
UPDATE barang
SET harga_jual_barang = ROUND(harga_jual_barang * 1.05, -2)
WHERE kategori_barang = 'makanan' AND id_barang > 0;