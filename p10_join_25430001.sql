-- p10_join_25430001.sql
-- Kueri lintas tabel proyek Nexus Pustaka AR - Milestone Proyek 10
-- Nama: Aditya Rizaldiansyah | NIM: 25430001 | P = 2
-- Jalur JOIN mengikuti ERD fisik p05_erd_fisik_25430001 (kunci tamu di p05_ddl_25430001.sql):
--   anggota -< peminjaman >- petugas
--   peminjaman -< detail_peminjaman >- eksemplar >- buku
--   detail_peminjaman -< denda (1:1, uq_denda_detail)
--   anggota -< usulan_buku
-- Jalankan dengan akun dev_001:
--   C:\xampp\mysql\bin\mysql -u dev_001 -p -t perpus_001 -e "source p10_join_25430001.sql"

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- =========================================
-- Q1. KI-01 Buku yang sedang dipinjam saat ini (lima tabel)
-- Jalur ERD: buku -< eksemplar -< detail_peminjaman >- peminjaman >- anggota
-- Sedang dipinjam = tanggal_kembali_detail_peminjaman masih NULL (AB-11).
-- =========================================
SELECT p.no_peminjaman, a.nama_anggota, e.kode_eksemplar, b.judul_buku,
       p.tanggal_jatuh_tempo_peminjaman AS jatuh_tempo
FROM detail_peminjaman dp
JOIN peminjaman p ON p.id_peminjaman = dp.id_peminjaman
JOIN anggota a    ON a.id_anggota    = p.id_anggota
JOIN eksemplar e  ON e.id_eksemplar  = dp.id_eksemplar
JOIN buku b       ON b.id_buku       = e.id_buku
WHERE dp.tanggal_kembali_detail_peminjaman IS NULL
ORDER BY p.no_peminjaman, e.kode_eksemplar;

-- =========================================
-- Q2. KI-02 Buku yang sudah dikembalikan, per judul (JOIN + agregasi)
-- Jalur ERD: buku -< eksemplar -< detail_peminjaman
-- =========================================
SELECT b.kode_buku, b.judul_buku,
       COUNT(*) AS kali_dikembalikan,
       MAX(dp.tanggal_kembali_detail_peminjaman) AS kembali_terakhir
FROM detail_peminjaman dp
JOIN eksemplar e ON e.id_eksemplar = dp.id_eksemplar
JOIN buku b      ON b.id_buku      = e.id_buku
WHERE dp.tanggal_kembali_detail_peminjaman IS NOT NULL
GROUP BY b.id_buku, b.kode_buku, b.judul_buku
ORDER BY kali_dikembalikan DESC, b.kode_buku;

-- =========================================
-- Q3. KI-03 Peminjaman yang melewati jatuh tempo, dengan nama anggota dan petugas
-- Jalur ERD: anggota -< peminjaman >- petugas; peminjaman -< detail_peminjaman
-- Hanya buku yang belum kembali yang dihitung.
-- =========================================
SELECT p.no_peminjaman, a.nama_anggota, pt.nama_petugas,
       p.tanggal_jatuh_tempo_peminjaman AS jatuh_tempo,
       DATEDIFF(CURDATE(), p.tanggal_jatuh_tempo_peminjaman) AS hari_lewat,
       COUNT(*) AS buku_belum_kembali
FROM peminjaman p
JOIN anggota a            ON a.id_anggota    = p.id_anggota
JOIN petugas pt           ON pt.id_petugas   = p.id_petugas
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
WHERE p.status_peminjaman = 'aktif'
  AND p.tanggal_jatuh_tempo_peminjaman < CURDATE()
  AND dp.tanggal_kembali_detail_peminjaman IS NULL
GROUP BY p.id_peminjaman, p.no_peminjaman, a.nama_anggota, pt.nama_petugas,
         p.tanggal_jatuh_tempo_peminjaman
ORDER BY hari_lewat DESC, p.no_peminjaman;

-- =========================================
-- Q4. KI-05 Anggota yang mempunyai denda belum lunas, beserta bukunya
-- Jalur ERD: denda >- detail_peminjaman >- peminjaman >- anggota; detail_peminjaman >- eksemplar >- buku
-- =========================================
SELECT a.no_anggota, a.nama_anggota, p.no_peminjaman, b.judul_buku,
       DATEDIFF(dp.tanggal_kembali_detail_peminjaman, p.tanggal_jatuh_tempo_peminjaman) AS hari_terlambat,
       DATEDIFF(dp.tanggal_kembali_detail_peminjaman, p.tanggal_jatuh_tempo_peminjaman) * d.tarif_denda AS jumlah_denda
FROM denda d
JOIN detail_peminjaman dp ON dp.id_detail_peminjaman = d.id_detail_peminjaman
JOIN peminjaman p         ON p.id_peminjaman         = dp.id_peminjaman
JOIN anggota a            ON a.id_anggota            = p.id_anggota
JOIN eksemplar e          ON e.id_eksemplar          = dp.id_eksemplar
JOIN buku b               ON b.id_buku               = e.id_buku
WHERE d.status_denda = 'belum lunas'
ORDER BY a.no_anggota;

-- =========================================
-- Q5. KI-12 dan KI-13 Usulan buku beserta nama pengusul
-- Jalur ERD: anggota -< usulan_buku
-- =========================================
SELECT u.tanggal_usulan_buku AS tanggal, a.no_anggota, a.nama_anggota,
       u.judul_usulan_buku, u.status_usulan_buku
FROM usulan_buku u
JOIN anggota a ON a.id_anggota = u.id_anggota
ORDER BY u.tanggal_usulan_buku;

-- =========================================
-- Q6. LEFT JOIN: data tanpa pasangan
-- =========================================
-- Q6a. Anggota yang belum pernah meminjam
-- Jalur ERD: anggota -< peminjaman (LEFT: semua anggota tetap tampil)
SELECT a.no_anggota, a.nama_anggota, a.status_anggota
FROM anggota a
LEFT JOIN peminjaman p ON p.id_anggota = a.id_anggota
WHERE p.id_peminjaman IS NULL
ORDER BY a.no_anggota;

-- Q6b. Eksemplar yang belum pernah dipinjam
-- Jalur ERD: eksemplar -< detail_peminjaman (LEFT); eksemplar >- buku
SELECT e.kode_eksemplar, b.judul_buku, e.kondisi_eksemplar, e.status_eksemplar,
       COUNT(dp.id_detail_peminjaman) AS kali_dipinjam
FROM eksemplar e
JOIN buku b ON b.id_buku = e.id_buku
LEFT JOIN detail_peminjaman dp ON dp.id_eksemplar = e.id_eksemplar
GROUP BY e.id_eksemplar, e.kode_eksemplar, b.judul_buku, e.kondisi_eksemplar, e.status_eksemplar
HAVING COUNT(dp.id_detail_peminjaman) = 0
ORDER BY e.kode_eksemplar;

-- =========================================
-- Q7. Perbedaan INNER JOIN dan LEFT JOIN pada data proyek
-- Jalur ERD: anggota -< peminjaman
-- =========================================
SELECT 'INNER JOIN' AS jenis, COUNT(DISTINCT a.id_anggota) AS anggota, COUNT(p.id_peminjaman) AS peminjaman
FROM anggota a
JOIN peminjaman p ON p.id_anggota = a.id_anggota
UNION ALL
SELECT 'LEFT JOIN', COUNT(DISTINCT a.id_anggota), COUNT(p.id_peminjaman)
FROM anggota a
LEFT JOIN peminjaman p ON p.id_anggota = a.id_anggota;

-- =========================================
-- Q8. Self join: pasangan buku dari penerbit yang sama (KI-09)
-- Jalur ERD: buku -- buku (tabel yang sama dipakai dua kali dengan alias b1 dan b2)
-- b1.id_buku < b2.id_buku mencegah pasangan dengan dirinya sendiri dan pasangan terbalik.
-- =========================================
SELECT b1.penerbit_buku, b1.kode_buku AS buku_1, b1.judul_buku AS judul_1,
       b2.kode_buku AS buku_2, b2.judul_buku AS judul_2
FROM buku b1
JOIN buku b2 ON b2.penerbit_buku = b1.penerbit_buku
            AND b1.id_buku < b2.id_buku
ORDER BY b1.penerbit_buku, b1.kode_buku;
