-- p07_kueri_kopma_25430001.sql
-- Kueri satu tabel Kopma - Pertemuan 7
-- Nama: Aditya Rizaldiansyah | NIM: 25430001
-- Dijalankan dengan akun mhs_001 pada data p06_data_kopma_25430001.sql

USE kopma_001;


-- =========================================
-- D.1 PROYEKSI DAN PENYARINGAN
-- =========================================

-- K1. KI-03: barang yang perlu dipesan ulang (stok di bawah stok minimum)
-- Harapan: 1 baris -> MKN-001 Roti Cokelat, stok 6, minimum 10, kurang 4
SELECT kode_barang, nama_barang, stok_barang, stok_min_barang,
       stok_min_barang - stok_barang AS kurang
FROM barang
WHERE stok_barang < stok_min_barang
ORDER BY kurang DESC;

-- K2. Barang kategori ATK atau minuman (IN)
-- Harapan: 3 baris -> ATK-001, ATK-002, MNM-001 (Roti Cokelat tidak ikut karena makanan)
SELECT kode_barang, nama_barang, kategori_barang
FROM barang
WHERE kategori_barang IN ('ATK', 'minuman')
ORDER BY kode_barang;

-- K3. Nota pada bulan September 2026 (BETWEEN)
-- Harapan: 1 baris -> PJ-2609-0142, 24-09-2026 10:15
SELECT no_nota_penjualan, tgl_penjualan, bayar_penjualan
FROM penjualan
WHERE tgl_penjualan BETWEEN '2026-09-01' AND '2026-09-30 23:59:59'
ORDER BY tgl_penjualan;

-- K4. Anggota tanpa nomor HP (IS NULL)
-- Harapan: 2 baris -> A-0298 Fajar Ramadhan, A-0458 Bagus Pratama (urut no_anggota)
SELECT no_anggota, nama_anggota, no_hp_anggota
FROM anggota
WHERE no_hp_anggota IS NULL
ORDER BY no_anggota;


-- =========================================
-- D.2 POLA TEKS DAN NILAI KOSONG
-- =========================================

-- K5. Label anggota yang namanya mengandung huruf 'a' (LIKE, CONCAT, DATE_FORMAT, IFNULL, CASE)
-- Harapan: 4 baris (semua nama mengandung 'a'), urut tanggal daftar terbaru:
--          Bagus (03-02-2025), Nadia (19-08-2024), Fajar (05-03-2024), Lestari (11-09-2023)
--          HP Bagus dan Fajar tampil '-'; Nadia dan Bagus 'Diskon 5%', lainnya 'Tanpa diskon'
SELECT CONCAT(nama_anggota, ' (', no_anggota, ')') AS anggota,
       DATE_FORMAT(tgl_daftar_anggota, '%d-%m-%Y') AS tgl_daftar,
       IFNULL(no_hp_anggota, '-') AS hp,
       CASE status_anggota WHEN 'aktif' THEN 'Diskon 5%' ELSE 'Tanpa diskon' END AS keterangan
FROM anggota
WHERE nama_anggota LIKE '%a%'
ORDER BY tgl_daftar_anggota DESC
LIMIT 5;

-- K6. Titik Analisis 2: perbandingan dengan NULL memakai '=' (SALAH)
-- Harapan: Empty set, padahal ada 2 anggota tanpa nomor HP
SELECT no_anggota, nama_anggota FROM anggota WHERE no_hp_anggota = NULL;

-- =========================================
-- D.3 TANGGAL DAN PERHITUNGAN PER BARIS
-- =========================================

-- K7. Lama keanggotaan dalam hari dan kategorinya (DATEDIFF, CURDATE, CASE)
-- Harapan: 4 baris; semua 'lama' karena semua anggota terdaftar lebih dari 180 hari lalu
SELECT no_anggota, nama_anggota, tgl_daftar_anggota,
       DATEDIFF(CURDATE(), tgl_daftar_anggota) AS lama_hari,
       CASE WHEN DATEDIFF(CURDATE(), tgl_daftar_anggota) < 180 THEN 'baru' ELSE 'lama' END AS kategori
FROM anggota
ORDER BY lama_hari;

-- K8. Subtotal setiap baris detail nota PJ-2609-0142 (id_penjualan = 1)
-- Harapan: 3 baris -> 3 x 4000 = 12000, 2 x 6500 = 13000, 1 x 4000 = 4000
SELECT id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan,
       qty_detail_penjualan * harga_satuan_detail_penjualan AS subtotal
FROM detail_penjualan
WHERE id_penjualan = 1;