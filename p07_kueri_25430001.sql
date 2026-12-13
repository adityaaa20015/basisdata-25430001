-- p07_kueri_25430001.sql
-- Kueri satu tabel proyek Nexus Pustaka AR - Milestone Proyek 7
-- Nama: Aditya Rizaldiansyah | NIM: 25430001 | P = 2
-- Dijalankan dengan akun dev_001 pada data p06_data_25430001.sql
--
-- ATURAN KEASLIAN: baris "Harapan" di setiap kueri WAJIB diisi sendiri
-- SEBELUM kueri dijalankan (lihat data di p06_data_25430001.sql).
-- Jika hasil nyata berbeda, JANGAN hapus harapan lama; tambahkan baris
-- "Hasil nyata: ..." dan "Perbaikan: ..." di bawahnya.

-- Tanpa USE: basis data dipilih di perintah mysql (perpus_001 atau perpus_001_uji).

-- =========================================
-- P01. KI-09 Daftar buku berdasarkan kategori (IN)
-- Pertanyaan: buku apa saja yang termasuk kategori Buku Kuliah atau Novel?
-- Harapan: 6 baris (4 Buku Kuliah: BK-001, BK-002, BK-003, BK-008; 2 Novel: BK-004, BK-005).
-- =========================================
SELECT kode_buku, judul_buku, kategori_buku, tahun_terbit_buku
FROM buku
WHERE kategori_buku IN ('Buku Kuliah', 'Novel')
ORDER BY kategori_buku, kode_buku;

-- =========================================
-- P02. KI-09 Mencari buku dari kata pada judul (LIKE, fungsi string UPPER)
-- Pertanyaan: buku apa yang judulnya memuat kata "Data"?
-- Harapan: 1 baris (BK-001: DASAR-DASAR BASIS DATA RELASIONAL).
-- =========================================
SELECT kode_buku, UPPER(judul_buku) AS judul, pengarang_buku
FROM buku
WHERE judul_buku LIKE '%Data%'
ORDER BY kode_buku;

-- =========================================
-- P03. KI-10 Daftar eksemplar yang rusak (LIKE)
-- Pertanyaan: eksemplar mana yang kondisinya rusak, ringan maupun berat?
-- Harapan: 2 baris (EX-006 rusak ringan dan EX-012 rusak berat).
-- Catatan: judul buku belum tampil (hanya id_buku); butuh JOIN ke buku (Pertemuan 9-12)
-- =========================================
SELECT kode_eksemplar, id_buku, kondisi_eksemplar, status_eksemplar
FROM eksemplar
WHERE kondisi_eksemplar LIKE 'rusak%'
ORDER BY kode_eksemplar;

-- =========================================
-- P04. KI-11 Daftar eksemplar yang tidak dapat dipinjam sekarang (IN, CASE)
-- Pertanyaan: eksemplar mana yang sedang dipinjam atau tidak tersedia, dan apa keterangannya?
-- Harapan: 8 baris (7 dipinjam: EX-001, EX-003, EX-007, EX-009, EX-011, EX-013, EX-014; 1 tidak tersedia: EX-012).
-- =========================================
SELECT kode_eksemplar, id_buku, status_eksemplar,
       CASE status_eksemplar
            WHEN 'dipinjam' THEN 'Tunggu dikembalikan'
            ELSE 'Tidak bisa dipinjam (rusak berat)'
       END AS keterangan
FROM eksemplar
WHERE status_eksemplar IN ('dipinjam', 'tidak tersedia')
ORDER BY status_eksemplar, kode_eksemplar;

-- =========================================
-- P05. KI-08 Peminjaman per periode (BETWEEN, fungsi tanggal DATE_FORMAT)
-- Pertanyaan: peminjaman apa saja yang terjadi selama Oktober 2026?
-- Harapan: 11 baris (PMJ-001 sampai PMJ-011, tanggal 05-10-2026 s.d. 26-10-2026).
-- Catatan: batas atas ditulis 23:59:59 karena kolomnya DATETIME
-- =========================================
SELECT no_peminjaman,
       DATE_FORMAT(tanggal_jam_peminjaman, '%d-%m-%Y %H:%i') AS waktu_pinjam,
       status_peminjaman
FROM peminjaman
WHERE tanggal_jam_peminjaman BETWEEN '2026-10-01' AND '2026-10-31 23:59:59'
ORDER BY tanggal_jam_peminjaman;

-- =========================================
-- P06. KI-01 Eksemplar yang sedang dipinjam (IS NULL)
-- Pertanyaan: baris detail mana yang bukunya belum dikembalikan?
-- Harapan: 7 baris (id_detail_peminjaman 28, 30, 31, 32, 33, 34, 35 dari PMJ-016, PMJ-018, PMJ-019, PMJ-020).
-- Catatan: judul buku dan nama peminjam butuh JOIN (Pertemuan 9-12)
-- =========================================
SELECT id_detail_peminjaman, id_peminjaman, id_eksemplar
FROM detail_peminjaman
WHERE tanggal_kembali_detail_peminjaman IS NULL
ORDER BY id_peminjaman, id_eksemplar;

-- =========================================
-- P07. KI-03 Peminjaman yang melewati jatuh tempo (fungsi tanggal DATEDIFF, CURDATE)
-- Pertanyaan: peminjaman aktif mana yang sudah lewat jatuh tempo, dan berapa hari?
-- Harapan: 4 baris jika dijalankan per 13 Desember 2026 (PMJ-016 lewat 20 hari, PMJ-018 & PMJ-019 lewat 13 hari, PMJ-020 lewat 9 hari).
-- Catatan: hari_lewat dihitung dari tanggal saat kueri dijalankan, jadi berubah setiap hari
-- =========================================
SELECT no_peminjaman, id_anggota, tanggal_jatuh_tempo_peminjaman,
       DATEDIFF(CURDATE(), tanggal_jatuh_tempo_peminjaman) AS hari_lewat
FROM peminjaman
WHERE status_peminjaman = 'aktif'
  AND tanggal_jatuh_tempo_peminjaman < CURDATE()
ORDER BY hari_lewat DESC;

-- =========================================
-- P08. KI-05 Denda yang belum lunas
-- Pertanyaan: denda mana yang belum dibayar?
-- Harapan: 2 baris (id_denda 3 pada id_detail_peminjaman 10, dan id_denda 6 pada id_detail_peminjaman 29).
-- Catatan: nama anggota butuh JOIN denda -> detail -> peminjaman -> anggota (Pertemuan 9-12)
-- =========================================
SELECT id_denda, id_detail_peminjaman, tarif_denda, status_denda,
       IFNULL(tanggal_bayar_denda, '-') AS tanggal_bayar
FROM denda
WHERE status_denda = 'belum lunas'
ORDER BY id_denda;

-- =========================================
-- P09. KI-13 Usulan buku yang diterima atau ditolak (IN, IFNULL)
-- Pertanyaan: usulan mana yang sudah diputuskan, dan siapa pengarangnya?
-- Harapan: 2 baris (Rekayasa Perangkat Lunak Modern [diterima] dan Kumpulan Cerpen Bumi Ruwa Jurai [ditolak]).
-- =========================================
SELECT judul_usulan_buku,
       IFNULL(pengarang_usulan_buku, '(tidak diisi)') AS pengarang,
       tanggal_usulan_buku, status_usulan_buku
FROM usulan_buku
WHERE status_usulan_buku IN ('diterima', 'ditolak')
ORDER BY tanggal_usulan_buku;

-- =========================================
-- P10. KI-14 Aktivitas peminjaman berdasarkan petugas (fungsi string CONCAT)
-- Pertanyaan: peminjaman apa saja yang dilayani petugas PTG-001 (id_petugas = 1)?
-- Harapan: 5 baris (PMJ-003, PMJ-004, PMJ-008, PMJ-013, dan PMJ-017).
-- Catatan: nama petugas butuh JOIN ke petugas; jumlah per petugas butuh agregasi (Pertemuan 9)
-- =========================================
SELECT CONCAT(no_peminjaman, ' / ', DATE_FORMAT(tanggal_jam_peminjaman, '%d-%m-%Y')) AS peminjaman,
       id_anggota, status_peminjaman
FROM peminjaman
WHERE id_petugas = 1
ORDER BY tanggal_jam_peminjaman;

-- =========================================
-- KI YANG BELUM DAPAT DIJAWAB DENGAN SATU TABEL
-- =========================================
-- KI-02 Buku yang sudah dikembalikan    : detail + eksemplar + buku (JOIN)
-- KI-04 Riwayat peminjaman per anggota  : anggota + peminjaman + detail + buku (JOIN)
-- KI-06 Total denda per periode         : SUM dan hari terlambat dari beberapa tabel (agregasi + JOIN)
-- KI-07 Sepuluh buku paling sering dipinjam : COUNT per buku (agregasi + JOIN)
-- KI-12 Usulan beserta nama pengusul    : usulan_buku + anggota (JOIN)
-- KI-15 Laporan kegiatan per bulan      : hampir semua tabel (agregasi + JOIN)
-- KI-01, 03, 05, 08, 10, 13, 14 di atas baru terjawab SEBAGIAN (id, belum nama/judul,
-- atau belum ada jumlah); dilengkapi pada Pertemuan 9-12.