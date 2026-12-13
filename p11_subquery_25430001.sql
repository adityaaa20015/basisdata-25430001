-- p11_subquery_25430001.sql
-- Kueri analitis proyek Nexus Pustaka AR - Milestone Proyek 11
-- Nama: Aditya Rizaldiansyah | NIM: 25430001 | P = 2
-- Data: p06_data_25430001.sql (data sampel berbasis P = 2, per 30 November 2026)
--   C:\xampp\mysql\bin\mysql -u dev_001 -p -t perpus_001 -e "source p11_subquery_25430001.sql"

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- =========================================
-- T1. SUBQUERY SKALAR (KI-07)
-- Eksemplar yang dipinjam lebih sering daripada rata-rata peminjaman per eksemplar.
-- Subquery skalar menghitung rata-rata: 35 baris detail / 16 eksemplar = 2.1875 kali.
-- =========================================
SELECT e.kode_eksemplar, b.judul_buku, COUNT(*) AS kali_dipinjam
FROM detail_peminjaman dp
JOIN eksemplar e ON e.id_eksemplar = dp.id_eksemplar
JOIN buku b      ON b.id_buku      = e.id_buku
GROUP BY e.id_eksemplar, e.kode_eksemplar, b.judul_buku
HAVING COUNT(*) > (SELECT COUNT(*) / (SELECT COUNT(*) FROM eksemplar) FROM detail_peminjaman)
ORDER BY kali_dipinjam DESC, e.kode_eksemplar;

-- =========================================
-- T2. EXISTS (KI-01, KI-04)
-- Anggota yang saat ini masih membawa buku (punya detail yang belum dikembalikan).
-- Subquery berkorelasi: diperiksa untuk setiap anggota a.
-- =========================================
SELECT a.no_anggota, a.nama_anggota
FROM anggota a
WHERE EXISTS (SELECT 1
              FROM peminjaman p
              JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
              WHERE p.id_anggota = a.id_anggota
                AND dp.tanggal_kembali_detail_peminjaman IS NULL)
ORDER BY a.no_anggota;

-- =========================================
-- T3. TABEL TURUNAN (KI-08)
-- Rata-rata jumlah buku per transaksi peminjaman, lalu transaksi yang di atas rata-rata.
-- Jumlah buku per peminjaman dihitung dulu di tabel turunan t.
-- =========================================
-- T3a. Rata-rata buku per peminjaman (35 buku / 20 transaksi)
SELECT ROUND(AVG(t.jumlah_buku), 2) AS rata_buku_per_peminjaman,
       MAX(t.jumlah_buku) AS terbanyak
FROM (SELECT dp.id_peminjaman, COUNT(*) AS jumlah_buku
      FROM detail_peminjaman dp
      GROUP BY dp.id_peminjaman) AS t;

-- T3b. Transaksi yang jumlah bukunya di atas rata-rata
SELECT p.no_peminjaman, t.jumlah_buku
FROM (SELECT dp.id_peminjaman, COUNT(*) AS jumlah_buku
      FROM detail_peminjaman dp
      GROUP BY dp.id_peminjaman) AS t
JOIN peminjaman p ON p.id_peminjaman = t.id_peminjaman
WHERE t.jumlah_buku > (SELECT COUNT(*) / COUNT(DISTINCT id_peminjaman) FROM detail_peminjaman)
ORDER BY t.jumlah_buku DESC, p.no_peminjaman;

-- =========================================
-- T4. OPERASI HIMPUNAN 1: INTERSECT (KI-04, KI-12)
-- Anggota yang pernah meminjam DAN pernah mengusulkan buku.
-- =========================================
SELECT a.no_anggota, a.nama_anggota
FROM anggota a
WHERE a.id_anggota IN (SELECT id_anggota FROM peminjaman
                       INTERSECT
                       SELECT id_anggota FROM usulan_buku)
ORDER BY a.no_anggota;

-- =========================================
-- T5. OPERASI HIMPUNAN 2: EXCEPT (KI-04, KI-12)
-- Anggota yang pernah meminjam TETAPI belum pernah mengusulkan buku.
-- =========================================
SELECT a.no_anggota, a.nama_anggota
FROM anggota a
WHERE a.id_anggota IN (SELECT id_anggota FROM peminjaman
                       EXCEPT
                       SELECT id_anggota FROM usulan_buku)
ORDER BY a.no_anggota;

-- =========================================
-- T6. OPERASI HIMPUNAN 3: UNION ALL (KI-15)
-- Kegiatan perpustakaan per bulan dari dua tabel berbeda: peminjaman dan usulan buku.
-- =========================================
SELECT bulan, kegiatan, COUNT(*) AS jumlah
FROM (SELECT DATE_FORMAT(tanggal_jam_peminjaman, '%Y-%m') AS bulan, 'peminjaman' AS kegiatan FROM peminjaman
      UNION ALL
      SELECT DATE_FORMAT(tanggal_usulan_buku, '%Y-%m'), 'usulan buku' FROM usulan_buku) AS k
GROUP BY bulan, kegiatan
ORDER BY bulan, kegiatan;

-- =========================================
-- T7. UJI JEBAKAN NOT IN PADA DATA PROYEK
-- Kolom denda.id_petugas BOLEH NULL (denda belum lunas belum punya petugas penerima).
-- Pertanyaan: petugas yang belum pernah menerima pembayaran denda.
-- =========================================
-- T7a. NOT IN (SALAH): daftar berisi NULL -> hasil KOSONG, tanpa galat
SELECT kode_petugas, nama_petugas
FROM petugas
WHERE id_petugas NOT IN (SELECT id_petugas FROM denda);

-- T7b. NOT EXISTS (BENAR)
SELECT pt.kode_petugas, pt.nama_petugas, pt.status_petugas
FROM petugas pt
WHERE NOT EXISTS (SELECT 1 FROM denda d WHERE d.id_petugas = pt.id_petugas)
ORDER BY pt.kode_petugas;

-- T7c. NOT IN yang diperbaiki: NULL dibuang dari daftar
SELECT kode_petugas, nama_petugas, status_petugas
FROM petugas
WHERE id_petugas NOT IN (SELECT id_petugas FROM denda WHERE id_petugas IS NOT NULL)
ORDER BY kode_petugas;

-- =========================================
-- T8. PERBANDINGAN SUBQUERY DAN JOIN UNTUK KEBUTUHAN YANG SAMA
-- Anggota yang belum pernah meminjam: versi NOT EXISTS dan versi LEFT JOIN (Pertemuan 10, Q6a)
-- =========================================
-- T8a. Versi subquery
SELECT a.no_anggota, a.nama_anggota
FROM anggota a
WHERE NOT EXISTS (SELECT 1 FROM peminjaman p WHERE p.id_anggota = a.id_anggota);

-- T8b. Versi JOIN
SELECT a.no_anggota, a.nama_anggota
FROM anggota a
LEFT JOIN peminjaman p ON p.id_anggota = a.id_anggota
WHERE p.id_peminjaman IS NULL;
