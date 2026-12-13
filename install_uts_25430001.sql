-- install_uts_25430001.sql
-- Instalasi bersih basis data proyek Nexus Pustaka AR - UTS Proyek Tahap 1
-- Nama: Aditya Rizaldiansyah | NIM: 25430001 | P = 2
--
-- Jalankan dari folder repositori dengan akun dev_001. Basis data dipilih di perintah:
--   Basis data utama : C:\xampp\mysql\bin\mysql -u dev_001 -p -t perpus_001 -e "source install_uts_25430001.sql"
--   Uji instalasi    : C:\xampp\mysql\bin\mysql -u dev_001 -p -t perpus_001_uji -e "source install_uts_25430001.sql"
--
-- Persiapan satu kali untuk basis data uji (dijalankan oleh root, bukan dev_001):
--   CREATE DATABASE IF NOT EXISTS perpus_001_uji CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
--   GRANT ALL PRIVILEGES ON perpus_001_uji.* TO 'dev_001'@'localhost';

-- Basis data tujuan (harus tampil nama basis data, bukan NULL)
SELECT DATABASE() AS basis_data_tujuan;

-- Milestone 5: struktur tabel dan constraint
SOURCE p05_ddl_25430001.sql;

-- Milestone 6: data sampel berbasis P = 2
SOURCE p06_data_25430001.sql;

-- Pemeriksaan hasil instalasi
-- Harapan: petugas 5, anggota 8, buku 8, eksemplar 16, peminjaman 20,
--          detail_peminjaman 35, denda 6, usulan_buku 5
SELECT 'petugas' AS tabel, COUNT(*) AS jumlah_baris FROM petugas
UNION ALL SELECT 'anggota', COUNT(*) FROM anggota
UNION ALL SELECT 'buku', COUNT(*) FROM buku
UNION ALL SELECT 'eksemplar', COUNT(*) FROM eksemplar
UNION ALL SELECT 'peminjaman', COUNT(*) FROM peminjaman
UNION ALL SELECT 'detail_peminjaman', COUNT(*) FROM detail_peminjaman
UNION ALL SELECT 'denda', COUNT(*) FROM denda
UNION ALL SELECT 'usulan_buku', COUNT(*) FROM usulan_buku;
