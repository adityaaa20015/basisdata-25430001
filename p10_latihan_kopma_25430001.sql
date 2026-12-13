-- p10_latihan_kopma_25430001.sql
-- Latihan dan Modifikasi (E) Kopma - Pertemuan 10
-- Nama: Aditya Rizaldiansyah | NIM: 25430001
-- Data: kopma_data_lanjutan.sql (data dosen)
--   C:\xampp\mysql\bin\mysql -u mhs_001 -p -t kopma_001 -e "source p10_latihan_kopma_25430001.sql"

USE kopma_001;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- =========================================
-- E.1 NOTA OKTOBER BESERTA NAMA KASIR DAN NAMA ANGGOTA
-- Jalur ERD: petugas -< penjualan >- anggota
-- Kasir wajib ada (INNER JOIN); anggota boleh kosong (LEFT JOIN), lalu NULL diganti "Umum".
-- =========================================
-- Harapan: 12 nota Oktober; 3 nota pembeli umum (PJ-2610-0002, 0007, 0011) tampil "Umum"
SELECT p.no_nota_penjualan,
       DATE_FORMAT(p.tgl_penjualan, '%d-%m-%Y %H:%i') AS waktu,
       pt.nama_petugas AS kasir,
       IFNULL(a.nama_anggota, 'Umum') AS anggota
FROM penjualan p
JOIN petugas pt     ON pt.id_petugas = p.id_petugas
LEFT JOIN anggota a ON a.id_anggota  = p.id_anggota
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
ORDER BY p.tgl_penjualan;

-- =========================================
-- E.2 BUKTI AB-04: HARGA SATUAN DISIMPAN SAAT TRANSAKSI
-- Jalur ERD: barang -< detail_penjualan >- penjualan
-- =========================================
-- Harapan: 6 baris Pulpen Gel 0.5 (ATK-001), urut waktu transaksi:
--   4 nota sebelum 15-10-2026 (PJ-2609-0003, 0002, 0010, PJ-2610-0004) harga_satuan 4000
--   2 nota sesudahnya (PJ-2610-0008, 0010) harga_satuan 4500
--   harga_jual_barang saat ini 4500 di semua baris
SELECT p.no_nota_penjualan,
       DATE(p.tgl_penjualan) AS tanggal,
       IF(p.tgl_penjualan < '2026-10-15', 'sebelum', 'sesudah') AS kenaikan_harga,
       d.qty_detail_penjualan AS qty,
       d.harga_satuan_detail_penjualan AS harga_saat_transaksi,
       b.harga_jual_barang AS harga_sekarang
FROM detail_penjualan d
JOIN barang b    ON b.id_barang    = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE b.kode_barang = 'ATK-001'
ORDER BY p.tgl_penjualan;
