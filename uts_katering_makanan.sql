-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: katering_makanan
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `klien`
--

DROP TABLE IF EXISTS `klien`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `klien` (
  `Id_klien` int(13) NOT NULL AUTO_INCREMENT,
  `Nama_Klien` varchar(50) NOT NULL,
  `No_Hp` varchar(15) NOT NULL,
  `Alamat` text NOT NULL,
  PRIMARY KEY (`Id_klien`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `klien`
--

LOCK TABLES `klien` WRITE;
/*!40000 ALTER TABLE `klien` DISABLE KEYS */;
/*!40000 ALTER TABLE `klien` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kurir`
--

DROP TABLE IF EXISTS `kurir`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `kurir` (
  `Id_Kurir` int(11) NOT NULL AUTO_INCREMENT,
  `Nama_kurir` varchar(50) NOT NULL,
  `No_Hp` varchar(15) NOT NULL,
  `Plat_Motor` varchar(12) NOT NULL,
  PRIMARY KEY (`Id_Kurir`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kurir`
--

LOCK TABLES `kurir` WRITE;
/*!40000 ALTER TABLE `kurir` DISABLE KEYS */;
/*!40000 ALTER TABLE `kurir` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `paket_menu`
--

DROP TABLE IF EXISTS `paket_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `paket_menu` (
  `Id_Paket` int(11) NOT NULL AUTO_INCREMENT,
  `Nama_Paket` varchar(50) NOT NULL,
  `Isi_Menu` text NOT NULL,
  `Harga` int(11) NOT NULL,
  PRIMARY KEY (`Id_Paket`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `paket_menu`
--

LOCK TABLES `paket_menu` WRITE;
/*!40000 ALTER TABLE `paket_menu` DISABLE KEYS */;
/*!40000 ALTER TABLE `paket_menu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pesanan`
--

DROP TABLE IF EXISTS `pesanan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pesanan` (
  `status` varchar(20) NOT NULL,
  `Id_Pesanan` int(13) NOT NULL AUTO_INCREMENT,
  `Id_Klien` int(13) NOT NULL,
  `Id_paket` int(13) NOT NULL,
  `Id_kurir` int(13) NOT NULL,
  `Tgl_Pesan` date NOT NULL,
  `Tgl_Kirim` date NOT NULL,
  `Jumlah` int(13) NOT NULL,
  `Total_Harga` int(13) NOT NULL,
  PRIMARY KEY (`Id_Pesanan`),
  KEY `Id_Klien` (`Id_Klien`),
  KEY `Id_paket` (`Id_paket`),
  KEY `Id_kurir` (`Id_kurir`),
  CONSTRAINT `pesanan_ibfk_1` FOREIGN KEY (`Id_Klien`) REFERENCES `klien` (`Id_klien`),
  CONSTRAINT `pesanan_ibfk_2` FOREIGN KEY (`Id_kurir`) REFERENCES `kurir` (`Id_Kurir`),
  CONSTRAINT `pesanan_ibfk_3` FOREIGN KEY (`Id_paket`) REFERENCES `paket_menu` (`Id_Paket`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pesanan`
--

LOCK TABLES `pesanan` WRITE;
/*!40000 ALTER TABLE `pesanan` DISABLE KEYS */;
/*!40000 ALTER TABLE `pesanan` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-13 13:05:16
