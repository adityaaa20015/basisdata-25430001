-- p09_agregasi_25430001.sql
-- Laporan ringkasan proyek Nexus Pustaka AR - Milestone Proyek 9
-- Nama: Aditya Rizaldiansyah | NIM: 25430001 | P = 2
-- Data: p06_data_25430001.sql (data sampel berbasis P = 2; dianggap per 30 November 2026)
-- Semua kueri dijalankan dengan ONLY_FULL_GROUP_BY aktif.
-- Jalankan dengan akun dev_001 (basis data dipilih di perintah):
--   C:\xampp\mysql\bin\mysql -u dev_001 -p -t perpus_001 -e "source p09_agregasi_25430001.sql"

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- =========================================
-- R1. KI-07 Buku yang paling sering dipinjam
-- Satu baris detail_peminjaman = satu kali eksemplar dipinjam, lalu dikelompokkan per judul.
-- Kelompok: 8 judul buku.
-- =========================================
SELECT b.kode_buku, b.judul_buku,
       COUNT(*) AS kali_dipinjam
FROM detail_peminjaman dp
JOIN eksemplar e ON e.id_eksemplar = dp.id_eksemplar
JOIN buku b      ON b.id_buku      = e.id_buku
GROUP BY b.id_buku, b.kode_buku, b.judul_buku
ORDER BY kali_dipinjam DESC, b.kode_buku
LIMIT 10;

-- =========================================
-- R2. KI-08 Jumlah peminjaman dan pengembalian per tanggal, dengan baris total (WITH ROLLUP)
-- COUNT(kolom) mengabaikan NULL, sehingga COUNT(tanggal_kembali) = jumlah buku yang sudah kembali.
-- Kelompok: 9 tanggal peminjaman + 1 baris total.
-- =========================================
SELECT DATE(p.tanggal_jam_peminjaman)                AS tanggal_pinjam,
       COUNT(DISTINCT p.id_peminjaman)               AS transaksi,
       COUNT(*)                                      AS buku_dipinjam,
       COUNT(dp.tanggal_kembali_detail_peminjaman)   AS buku_kembali,
       COUNT(*) - COUNT(dp.tanggal_kembali_detail_peminjaman) AS belum_kembali
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
GROUP BY DATE(p.tanggal_jam_peminjaman) WITH ROLLUP;

-- =========================================
-- R3. KI-14 Aktivitas peminjaman per petugas (HAVING)
-- Petugas yang melayani minimal 4 transaksi. Syarat ini memakai COUNT,
-- jadi harus di HAVING (dikerjakan setelah GROUP BY), bukan di WHERE.
-- Kelompok: 5 petugas sebelum disaring.
-- =========================================
SELECT pt.kode_petugas, pt.nama_petugas, pt.status_petugas,
       COUNT(*) AS transaksi
FROM peminjaman p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas, pt.status_petugas
HAVING COUNT(*) >= 4
ORDER BY transaksi DESC, pt.kode_petugas;

-- =========================================
-- R4. KI-05 dan KI-06 Total denda per anggota
-- Jumlah denda tidak disimpan (keputusan Modul 4): dihitung dari
-- hari terlambat (tanggal kembali - jatuh tempo) x tarif yang tersimpan.
-- Kelompok: anggota yang pernah didenda.
-- =========================================
SELECT a.no_anggota, a.nama_anggota,
       COUNT(*) AS kasus_denda,
       SUM(DATEDIFF(dp.tanggal_kembali_detail_peminjaman, p.tanggal_jatuh_tempo_peminjaman)) AS hari_terlambat,
       SUM(DATEDIFF(dp.tanggal_kembali_detail_peminjaman, p.tanggal_jatuh_tempo_peminjaman) * d.tarif_denda) AS total_denda,
       SUM(CASE WHEN d.status_denda = 'belum lunas'
                THEN DATEDIFF(dp.tanggal_kembali_detail_peminjaman, p.tanggal_jatuh_tempo_peminjaman) * d.tarif_denda
                ELSE 0 END) AS belum_dibayar
FROM denda d
JOIN detail_peminjaman dp ON dp.id_detail_peminjaman = d.id_detail_peminjaman
JOIN peminjaman p         ON p.id_peminjaman         = dp.id_peminjaman
JOIN anggota a            ON a.id_anggota            = p.id_anggota
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY total_denda DESC, a.no_anggota;

-- =========================================
-- R5. KI-09 dan KI-11 Koleksi per kategori buku
-- Jumlah judul, eksemplar, dan eksemplar yang dapat dipinjam per kategori.
-- Kelompok: 4 kategori.
-- =========================================
SELECT b.kategori_buku,
       COUNT(DISTINCT b.id_buku) AS judul,
       COUNT(*)                  AS eksemplar,
       SUM(e.status_eksemplar = 'tersedia') AS tersedia,
       SUM(e.status_eksemplar <> 'tersedia') AS tidak_tersedia
FROM buku b
JOIN eksemplar e ON e.id_buku = b.id_buku
GROUP BY b.kategori_buku
ORDER BY eksemplar DESC, b.kategori_buku;

-- =========================================
-- R6. KI-04 Ringkasan riwayat peminjaman per anggota (HAVING)
-- Anggota yang meminjam lebih dari 4 buku selama Oktober-November 2026.
-- WHERE menyaring baris (anggota aktif) SEBELUM dikelompokkan;
-- HAVING menyaring kelompok (jumlah buku) SESUDAH dikelompokkan.
-- Kelompok: 7 anggota yang pernah meminjam.
-- =========================================
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_peminjaman) AS transaksi,
       COUNT(*)                        AS buku,
       MIN(DATE(p.tanggal_jam_peminjaman)) AS pinjam_pertama,
       MAX(DATE(p.tanggal_jam_peminjaman)) AS pinjam_terakhir
FROM anggota a
JOIN peminjaman p         ON p.id_anggota    = a.id_anggota
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
WHERE a.status_anggota = 'aktif'
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
HAVING COUNT(*) > 4
ORDER BY buku DESC, a.no_anggota;
