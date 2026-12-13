-- p06_data_25430001.sql
-- Data sampel proyek Nexus Pustaka AR - Pertemuan 6
-- Nama: Aditya Rizaldiansyah | NIM: 25430001 | P = 2
-- Dijalankan dengan akun dev_001 SETELAH p05_ddl_25430001.sql
-- Semua nama orang, nomor, alamat, judul, pengarang, dan penerbit adalah FIKTIF.
-- Keadaan data dianggap per 30 November 2026.

-- Basis data TIDAK dipilih di sini (tanpa USE), agar skrip dapat dipasang ke
-- perpus_001 maupun perpus_001_uji. Basis data dipilih oleh pemanggil, misalnya:
--   mysql -u dev_001 -p perpus_001 -e "source install_uts_25430001.sql"

-- =========================================
-- DATA INDUK
-- =========================================

-- Petugas (5 baris). PTG-005 sudah berhenti: dinonaktifkan, tidak dihapus, karena masih tercatat di peminjaman lama.
INSERT INTO petugas (kode_petugas, nama_petugas, no_hp_petugas, status_petugas) VALUES
('PTG-001', 'Rahmawati Putri', '081377120451', 'aktif'),
('PTG-002', 'Arif Hidayatullah', '085266310287', 'aktif'),
('PTG-003', 'Yoga Prasetyo', NULL, 'aktif'),
('PTG-004', 'Intan Permatasari', '082180554613', 'aktif'),
('PTG-005', 'Hendra Kurniawan', NULL, 'nonaktif');

-- Anggota (8 baris). A-008 nonaktif sejak lulus, tidak punya peminjaman.
INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, alamat_anggota, no_hp_anggota, tanggal_daftar_anggota, status_anggota) VALUES
('A-001', '24990011', 'Salsabila Ramadhani', 'Jl. Imam Bonjol No. 21, Metro', '081279440118', '2025-08-25', 'aktif'),
('A-002', '24990027', 'Muhammad Rizky Fadillah', 'Jl. Jend. Sudirman No. 7, Metro', NULL, '2025-08-26', 'aktif'),
('A-003', '24990034', 'Nabila Khairunnisa', 'Jl. Diponegoro Gg. Melati 3, Metro', '085769021347', '2025-09-02', 'aktif'),
('A-004', '25990042', 'Fikri Alamsyah', 'Jl. Kartini No. 15, Metro', NULL, '2026-08-24', 'aktif'),
('A-005', '25990058', 'Aulia Rahmah', 'Jl. Hasanudin No. 40, Metro', '089612887034', '2026-08-24', 'aktif'),
('A-006', '25990063', 'Dwi Cahyo Nugroho', 'Jl. Ki Hajar Dewantara No. 9, Metro', '081366705129', '2026-08-31', 'aktif'),
('A-007', '25990079', 'Putri Ayu Lestari', 'Jl. Wolter Monginsidi No. 33, Metro', NULL, '2026-09-07', 'aktif'),
('A-008', '23990085', 'Bayu Saputra', 'Jl. AH Nasution No. 2, Metro', '082375119840', '2024-02-12', 'nonaktif');

-- Buku (8 judul)
INSERT INTO buku (kode_buku, judul_buku, pengarang_buku, penerbit_buku, tahun_terbit_buku, kategori_buku) VALUES
('BK-001', 'Dasar-Dasar Basis Data Relasional', 'Hanif Pratama', 'Lentera Ilmu Press', 2024, 'Buku Kuliah'),
('BK-002', 'Algoritma dan Pemrograman dengan Python', 'Ratna Kusumawati', 'Cakrawala Informatika', 2023, 'Buku Kuliah'),
('BK-003', 'Statistika Terapan untuk Mahasiswa', 'Bambang Wiratmoko', 'Lentera Ilmu Press', 2022, 'Buku Kuliah'),
('BK-004', 'Senja di Pelabuhan Panjang', 'Anindya Maharani', 'Pustaka Rembulan', 2021, 'Novel'),
('BK-005', 'Langit di Atas Way Kanan', 'Galih Ardiansyah', 'Pustaka Rembulan', 2023, 'Novel'),
('BK-006', 'Petualangan Si Gajah Lampung', 'Tim Kreatif Sang Bumi', 'Komik Nusantara', 2024, 'Komik'),
('BK-007', 'Jurnal Sistem Informasi Vol. 12 No. 1', 'Redaksi JSI', 'Lembaga Penelitian Kampus', 2025, 'Jurnal Ilmiah'),
('BK-008', 'Jaringan Komputer: Konsep dan Praktik', 'Wahyu Saputra Hakim', 'Cakrawala Informatika', 2024, 'Buku Kuliah');

-- Eksemplar (16 salinan fisik, 2 per judul). Status mengikuti keadaan per 30 November 2026 (AB-06, AB-12):
-- 'dipinjam' bila masih ada di peminjaman aktif; EX-012 rusak berat -> 'tidak tersedia' (AB-07).
INSERT INTO eksemplar (kode_eksemplar, id_buku, kondisi_eksemplar, status_eksemplar, tanggal_masuk_eksemplar, asal_perolehan_eksemplar) VALUES
('EX-001', 1, 'baik', 'dipinjam', '2025-01-10', 'Pembelian'),
('EX-002', 1, 'baik', 'tersedia', '2025-01-10', 'Pembelian'),
('EX-003', 2, 'baik', 'dipinjam', '2025-01-10', 'Pembelian'),
('EX-004', 2, 'baik', 'tersedia', '2025-01-10', 'Pembelian'),
('EX-005', 3, 'baik', 'tersedia', '2025-01-10', 'Pembelian'),
('EX-006', 3, 'rusak ringan', 'tersedia', '2025-01-10', 'Pembelian'),
('EX-007', 4, 'baik', 'dipinjam', '2025-01-10', 'Pembelian'),
('EX-008', 4, 'baik', 'tersedia', '2025-01-10', 'Pembelian'),
('EX-009', 5, 'baik', 'dipinjam', '2025-07-14', 'Hibah Alumni'),
('EX-010', 5, 'baik', 'tersedia', '2025-07-14', 'Hibah Alumni'),
('EX-011', 6, 'baik', 'dipinjam', '2025-07-14', 'Pembelian'),
('EX-012', 6, 'rusak berat', 'tidak tersedia', '2025-07-14', 'Pembelian'),
('EX-013', 7, 'baik', 'dipinjam', '2026-02-03', 'Langganan'),
('EX-014', 7, 'baik', 'dipinjam', '2026-02-03', 'Langganan'),
('EX-015', 8, 'baik', 'tersedia', '2025-07-14', 'Pembelian'),
('EX-016', 8, 'baik', 'tersedia', '2025-07-14', 'Pembelian');

-- =========================================
-- TRANSAKSI PEMINJAMAN: 20 baris (10 x P, P = 2) pada 9 tanggal berbeda
-- Jatuh tempo = tanggal pinjam + 7 hari (AB-10). Maksimal 4 buku per peminjaman (AB-05).
-- =========================================
INSERT INTO peminjaman (no_peminjaman, id_petugas, id_anggota, tanggal_jam_peminjaman, tanggal_jatuh_tempo_peminjaman, status_peminjaman) VALUES
('PMJ-001', 5, 1, '2026-10-05 09:12:00', '2026-10-12', 'selesai'),
('PMJ-002', 5, 2, '2026-10-05 10:40:00', '2026-10-12', 'selesai'),
('PMJ-003', 1, 3, '2026-10-05 13:05:00', '2026-10-12', 'selesai'),
('PMJ-004', 1, 4, '2026-10-12 08:55:00', '2026-10-19', 'selesai'),
('PMJ-005', 2, 5, '2026-10-12 11:20:00', '2026-10-19', 'selesai'),
('PMJ-006', 2, 6, '2026-10-12 14:47:00', '2026-10-19', 'selesai'),
('PMJ-007', 3, 7, '2026-10-19 09:30:00', '2026-10-26', 'selesai'),
('PMJ-008', 1, 1, '2026-10-19 10:15:00', '2026-10-26', 'selesai'),
('PMJ-009', 4, 2, '2026-10-19 15:02:00', '2026-10-26', 'selesai'),
('PMJ-010', 2, 3, '2026-10-26 08:40:00', '2026-11-02', 'selesai'),
('PMJ-011', 3, 5, '2026-10-26 13:25:00', '2026-11-02', 'selesai'),
('PMJ-012', 4, 6, '2026-11-02 09:05:00', '2026-11-09', 'selesai'),
('PMJ-013', 1, 4, '2026-11-02 10:50:00', '2026-11-09', 'selesai'),
('PMJ-014', 2, 7, '2026-11-09 11:10:00', '2026-11-16', 'selesai'),
('PMJ-015', 3, 1, '2026-11-09 14:35:00', '2026-11-16', 'selesai'),
('PMJ-016', 4, 2, '2026-11-16 08:50:00', '2026-11-23', 'aktif'),
('PMJ-017', 1, 3, '2026-11-16 13:00:00', '2026-11-23', 'selesai'),
('PMJ-018', 2, 5, '2026-11-23 09:20:00', '2026-11-30', 'aktif'),
('PMJ-019', 3, 6, '2026-11-23 10:05:00', '2026-11-30', 'aktif'),
('PMJ-020', 4, 7, '2026-11-27 15:40:00', '2026-12-04', 'aktif');

-- Detail peminjaman: satu baris = satu eksemplar. tanggal_kembali NULL = belum dikembalikan (AB-11).
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tanggal_kembali_detail_peminjaman) VALUES
(1, 1, '2026-10-10'),  -- PMJ-001, EX-001
(1, 3, '2026-10-10'),  -- PMJ-001, EX-003
(2, 7, '2026-10-12'),  -- PMJ-002, EX-007
(3, 9, '2026-10-14'),  -- PMJ-003, EX-009
(3, 13, '2026-10-14'),  -- PMJ-003, EX-013
(3, 15, '2026-10-11'),  -- PMJ-003, EX-015
(4, 2, '2026-10-19'),  -- PMJ-004, EX-002
(5, 11, '2026-10-16'),  -- PMJ-005, EX-011
(5, 4, '2026-10-16'),  -- PMJ-005, EX-004
(6, 1, '2026-10-22'),  -- PMJ-006, EX-001
(7, 5, '2026-10-24'),  -- PMJ-007, EX-005
(7, 10, '2026-10-24'),  -- PMJ-007, EX-010
(8, 15, '2026-10-25'),  -- PMJ-008, EX-015
(8, 16, '2026-10-25'),  -- PMJ-008, EX-016
(9, 3, '2026-10-28'),  -- PMJ-009, EX-003
(10, 7, '2026-11-01'),  -- PMJ-010, EX-007
(10, 8, '2026-11-01'),  -- PMJ-010, EX-008
(11, 13, '2026-10-30'),  -- PMJ-011, EX-013
(11, 2, '2026-10-30'),  -- PMJ-011, EX-002
(11, 9, '2026-11-04'),  -- PMJ-011, EX-009
(12, 11, '2026-11-07'),  -- PMJ-012, EX-011
(13, 1, '2026-11-09'),  -- PMJ-013, EX-001
(13, 14, '2026-11-09'),  -- PMJ-013, EX-014
(14, 4, '2026-11-15'),  -- PMJ-014, EX-004
(15, 5, '2026-11-13'),  -- PMJ-015, EX-005
(15, 15, '2026-11-13'),  -- PMJ-015, EX-015
(16, 10, '2026-11-20'),  -- PMJ-016, EX-010
(16, 3, NULL),  -- PMJ-016, EX-003
(17, 16, '2026-11-25'),  -- PMJ-017, EX-016
(18, 7, NULL),  -- PMJ-018, EX-007
(18, 1, NULL),  -- PMJ-018, EX-001
(19, 13, NULL),  -- PMJ-019, EX-013
(20, 9, NULL),  -- PMJ-020, EX-009
(20, 11, NULL),  -- PMJ-020, EX-011
(20, 14, NULL);  -- PMJ-020, EX-014

-- Denda: dicatat saat buku terlambat dikembalikan, tarif Rp2.000/hari/buku (AB-13, AB-14).
-- Hari terlambat dan jumlah denda TIDAK disimpan (dihitung, keputusan Modul 4).
INSERT INTO denda (id_detail_peminjaman, id_petugas, tarif_denda, status_denda, tanggal_bayar_denda) VALUES
(4, 1, 2000.00, 'lunas', '2026-10-14'),  -- PMJ-003 EX-009, terlambat 2 hari
(5, 1, 2000.00, 'lunas', '2026-10-16'),  -- PMJ-003 EX-013, terlambat 2 hari
(10, NULL, 2000.00, 'belum lunas', NULL),  -- PMJ-006 EX-001, terlambat 3 hari
(15, 4, 2000.00, 'lunas', '2026-10-30'),  -- PMJ-009 EX-003, terlambat 2 hari
(20, 3, 2000.00, 'lunas', '2026-11-04'),  -- PMJ-011 EX-009, terlambat 2 hari
(29, NULL, 2000.00, 'belum lunas', NULL);  -- PMJ-017 EX-016, terlambat 2 hari

-- Usulan buku (5 baris, semua status terwakili) (AB-18, AB-23)
INSERT INTO usulan_buku (id_anggota, judul_usulan_buku, pengarang_usulan_buku, alasan_usulan_buku, tanggal_usulan_buku, status_usulan_buku) VALUES
(1, 'Rekayasa Perangkat Lunak Modern', 'Taufik Hidayat Siregar', 'Referensi mata kuliah RPL semester 3', '2026-10-06', 'diterima'),
(3, 'Pengantar Data Mining', NULL, 'Bahan skripsi tentang klasifikasi data', '2026-10-20', 'diproses'),
(5, 'Kumpulan Cerpen Bumi Ruwa Jurai', 'Melati Anggraini', 'Bacaan sastra daerah Lampung', '2026-11-03', 'ditolak'),
(6, 'Desain Antarmuka Pengguna', 'Rangga Wicaksono', NULL, '2026-11-17', 'diajukan'),
(2, 'Matematika Diskrit untuk Informatika', 'Lusiana Febrianti', 'Stok di perpustakaan belum ada', '2026-11-24', 'diajukan');
