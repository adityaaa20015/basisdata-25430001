-- p06_data_kopma_25430001.sql
-- Data sampel Kopma - Pertemuan 6
-- Nama: Aditya Rizaldiansyah | NIM: 25430001
-- Dijalankan dengan akun mhs_001 SETELAH p05_ddl_kopma_25430001.sql

USE kopma_001;

-- =========================================
-- DATA INDUK (diisi lebih dulu karena dirujuk tabel transaksi)
-- =========================================

-- Petugas (dari buku)
INSERT INTO petugas (kode_petugas, nama_petugas, peran_petugas) VALUES
('K01', 'Dimas',       'kasir'),
('K02', 'Sari',        'kasir'),
('K03', 'Rina',        'kasir'),
('G01', 'Joko',        'gudang'),
('P01', 'Ketua Kopma', 'ketua');

-- Barang (dari buku)
INSERT INTO barang (kode_barang, nama_barang, kategori_barang, harga_jual_barang, stok_barang, stok_min_barang) VALUES
('ATK-001', 'Pulpen Gel 0.5',  'ATK',     4000, 120, 20),
('ATK-002', 'Buku Tulis 58',   'ATK',     6500,  80, 20),
('MNM-001', 'Air Mineral 600', 'minuman', 4000,  48, 24),
('MKN-001', 'Roti Cokelat',    'makanan', 5000,   6, 10);

-- Anggota: minimal tiga, satu nonaktif (data fiktif)
INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, status_anggota, tgl_daftar_anggota) VALUES
('A-0457', '2301010145', 'Nadia Putri',    'Ilmu Komputer', '081277001234', 'aktif',    '2024-08-19'),
('A-0458', '2301020211', 'Bagus Pratama',  'Manajemen',     NULL,           'aktif',    '2025-02-03'),
('A-0312', '2201030078', 'Lestari Wulan',  'Akuntansi',     '085266004321', 'nonaktif', '2023-09-11'),
('A-0298', '2201010056', 'Fajar Ramadhan', 'Ilmu Komputer', NULL,           'nonaktif', '2024-03-05');

-- Pemasok: minimal dua (data fiktif)
INSERT INTO pemasok (nama_pemasok, telepon_pemasok, alamat_pemasok) VALUES
('CV Sinar Alat Tulis', '0725412233',   'Jl. Ahmad Yani No. 12, Metro'),
('UD Segar Makmur',     '081379005566', 'Jl. Pattimura No. 5, Metro');


-- =========================================
-- NOTA PJ-2609-0142 (contoh Modul 2)
-- Kasir: Rina (id 3), anggota: Nadia Putri (id 1)
-- =========================================
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2609-0142', '2026-09-24 10:15:00', 3, 1, 30000);

-- Harga satuan disalin dari harga jual saat itu (AB-04)
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 1, id_barang, 3, harga_jual_barang FROM barang WHERE kode_barang = 'ATK-001';

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 1, id_barang, 2, harga_jual_barang FROM barang WHERE kode_barang = 'ATK-002';

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 1, id_barang, 1, harga_jual_barang FROM barang WHERE kode_barang = 'MNM-001';

-- Kurangi stok sesuai qty (WHERE memakai kolom kunci)
UPDATE barang SET stok_barang = stok_barang - 3 WHERE id_barang = 1;
UPDATE barang SET stok_barang = stok_barang - 2 WHERE id_barang = 2;
UPDATE barang SET stok_barang = stok_barang - 1 WHERE id_barang = 3;