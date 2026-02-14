-- --------------------------------------------------------
-- Host:                         127.0.0.1
-- Server version:               8.0.41 - MySQL Community Server - GPL
-- Server OS:                    Win64
-- HeidiSQL Version:             12.8.0.6908
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Dumping database structure for eventix
CREATE DATABASE IF NOT EXISTS `eventix` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `eventix`;

-- Dumping structure for table eventix.aspnetroleclaims
CREATE TABLE IF NOT EXISTS `aspnetroleclaims` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `RoleId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ClaimType` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `ClaimValue` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`Id`),
  KEY `IX_AspNetRoleClaims_RoleId` (`RoleId`),
  CONSTRAINT `FK_AspNetRoleClaims_AspNetRoles_RoleId` FOREIGN KEY (`RoleId`) REFERENCES `aspnetroles` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.aspnetroleclaims: ~0 rows (approximately)

-- Dumping structure for table eventix.aspnetroles
CREATE TABLE IF NOT EXISTS `aspnetroles` (
  `Id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Name` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `NormalizedName` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ConcurrencyStamp` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `RoleNameIndex` (`NormalizedName`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.aspnetroles: ~2 rows (approximately)
INSERT INTO `aspnetroles` (`Id`, `Name`, `NormalizedName`, `ConcurrencyStamp`) VALUES
	('40fa7953-1f1e-44ef-a4e3-73f559acb64c', 'Organizer', 'ORGANIZER', NULL),
	('736566a1-09f9-490b-aafc-5f5e55415d73', 'User', 'USER', NULL),
	('8c29eddd-950e-4605-9e04-8ae5a3d4fb79', 'Admin', 'ADMIN', NULL);

-- Dumping structure for table eventix.aspnetuserclaims
CREATE TABLE IF NOT EXISTS `aspnetuserclaims` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `UserId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ClaimType` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `ClaimValue` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`Id`),
  KEY `IX_AspNetUserClaims_UserId` (`UserId`),
  CONSTRAINT `FK_AspNetUserClaims_AspNetUsers_UserId` FOREIGN KEY (`UserId`) REFERENCES `aspnetusers` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.aspnetuserclaims: ~0 rows (approximately)

-- Dumping structure for table eventix.aspnetuserlogins
CREATE TABLE IF NOT EXISTS `aspnetuserlogins` (
  `LoginProvider` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProviderKey` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProviderDisplayName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `UserId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`LoginProvider`,`ProviderKey`),
  KEY `IX_AspNetUserLogins_UserId` (`UserId`),
  CONSTRAINT `FK_AspNetUserLogins_AspNetUsers_UserId` FOREIGN KEY (`UserId`) REFERENCES `aspnetusers` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.aspnetuserlogins: ~0 rows (approximately)

-- Dumping structure for table eventix.aspnetuserroles
CREATE TABLE IF NOT EXISTS `aspnetuserroles` (
  `UserId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RoleId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`UserId`,`RoleId`),
  KEY `IX_AspNetUserRoles_RoleId` (`RoleId`),
  CONSTRAINT `FK_AspNetUserRoles_AspNetRoles_RoleId` FOREIGN KEY (`RoleId`) REFERENCES `aspnetroles` (`Id`) ON DELETE CASCADE,
  CONSTRAINT `FK_AspNetUserRoles_AspNetUsers_UserId` FOREIGN KEY (`UserId`) REFERENCES `aspnetusers` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.aspnetuserroles: ~0 rows (approximately)
INSERT INTO `aspnetuserroles` (`UserId`, `RoleId`) VALUES
	('6012befa-f8e9-4484-8f03-853672c8ea37', '8c29eddd-950e-4605-9e04-8ae5a3d4fb79');

-- Dumping structure for table eventix.aspnetusers
CREATE TABLE IF NOT EXISTS `aspnetusers` (
  `Id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FirstName` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `LastName` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `UserName` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `NormalizedUserName` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Email` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `NormalizedEmail` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `EmailConfirmed` tinyint(1) NOT NULL,
  `PasswordHash` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `SecurityStamp` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `ConcurrencyStamp` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `PhoneNumber` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `PhoneNumberConfirmed` tinyint(1) NOT NULL,
  `TwoFactorEnabled` tinyint(1) NOT NULL,
  `LockoutEnd` datetime(6) DEFAULT NULL,
  `LockoutEnabled` tinyint(1) NOT NULL,
  `AccessFailedCount` int NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `UserNameIndex` (`NormalizedUserName`),
  KEY `EmailIndex` (`NormalizedEmail`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.aspnetusers: ~5 rows (approximately)
INSERT INTO `aspnetusers` (`Id`, `FirstName`, `LastName`, `UserName`, `NormalizedUserName`, `Email`, `NormalizedEmail`, `EmailConfirmed`, `PasswordHash`, `SecurityStamp`, `ConcurrencyStamp`, `PhoneNumber`, `PhoneNumberConfirmed`, `TwoFactorEnabled`, `LockoutEnd`, `LockoutEnabled`, `AccessFailedCount`) VALUES
	('08bd7faf-b01c-4708-a521-7fe6e4fb01f3', 'Radomir', 'Stoinev', 'gmail@gmail.com', 'GMAIL@GMAIL.COM', 'gmail@gmail.com', 'GMAIL@GMAIL.COM', 0, 'AQAAAAIAAYagAAAAEJLAQcojRqF+o1p5zOSbFrPz1ZR75aMxYweT0Pc+8ntwvHfjHgHkFRyOWHEikdhE7g==', 'LA2KFQEOP44SPIDZCP3SBSVCTF2W6LTS', '78adf52f-8991-4f9b-b692-c142af1ec02c', NULL, 0, 0, NULL, 1, 0),
	('23af51b0-715b-49b4-8ad9-f64f00243ffd', 'sd', 'asd', 'asdljh@gmail.com', 'ASDLJH@GMAIL.COM', 'asdljh@gmail.com', 'ASDLJH@GMAIL.COM', 0, 'AQAAAAIAAYagAAAAEFfZULTtMtfOxGVq+Ynq9runUjnhiTnPf69BKzaUSMxuaF36EsrXtVyJ56BSoMfejQ==', 'KHOM5SN33GXSD2X2D6AIFAMAWKEYIJ5L', '785e6262-3f59-403a-8afd-6c9e3d1dd1cb', NULL, 0, 0, NULL, 1, 0),
	('4e1f6b97-183b-4aa5-99da-5f7915d40baa', 's', 'a', 'profil@gmail.com', 'PROFIL@GMAIL.COM', 'profil@gmail.com', 'PROFIL@GMAIL.COM', 0, 'AQAAAAIAAYagAAAAEPl4ZojBT9fc8q/I0LABX3s7032wkgDCfl2Q3gEU4QrU0E94nXNPZV9uaXEjXM3Kvw==', '6BSUGFQEJOXBSBLINYT2RCF3WK3B6OTO', 'a0cdbe6b-fd8b-42b5-a0fc-a52c9bb8c38c', NULL, 0, 0, NULL, 1, 0),
	('6012befa-f8e9-4484-8f03-853672c8ea37', '', '', 'admin@admin.com', 'ADMIN@ADMIN.COM', 'admin@admin.com', 'ADMIN@ADMIN.COM', 0, 'AQAAAAIAAYagAAAAEIuy2cp/lVP2mtfbCqsGekp8iVMCVwR3KnNs1G3sJFbJ+5BfWXnJXgv50FZ021CMVg==', 'L5V2BJROSDLSXPKVWZPUAPAYNWNCZJCX', '9afc070e-4813-4b68-9e30-1727fb7188a3', NULL, 0, 0, NULL, 1, 0),
	('f9855ddb-3034-4d1c-803c-8fb99e8d23d7', 'Random', 'Name', 'radnom@gmail.com', 'RADNOM@GMAIL.COM', 'radnom@gmail.com', 'RADNOM@GMAIL.COM', 0, 'AQAAAAIAAYagAAAAEAzRZq5m2to7Gd3TfH5ek8cIbW+EYQ/hBjyW/KevcgYWUCEtyv5qv3sM77JdScr/cw==', 'BVODBHJBGT5V4SSVR24KS53BXSFDTKOK', '6296295c-1a1c-40fc-bcaa-07e54dc586bd', NULL, 0, 0, NULL, 1, 0);

-- Dumping structure for table eventix.aspnetusertokens
CREATE TABLE IF NOT EXISTS `aspnetusertokens` (
  `UserId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `LoginProvider` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Value` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`UserId`,`LoginProvider`,`Name`),
  CONSTRAINT `FK_AspNetUserTokens_AspNetUsers_UserId` FOREIGN KEY (`UserId`) REFERENCES `aspnetusers` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.aspnetusertokens: ~0 rows (approximately)

-- Dumping structure for table eventix.events
CREATE TABLE IF NOT EXISTS `events` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `Title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Location` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StartDate` datetime(6) NOT NULL,
  `EndDate` datetime(6) NOT NULL,
  `OrganizerId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_Events_OrganizerId` (`OrganizerId`),
  CONSTRAINT `FK_Events_AspNetUsers_OrganizerId` FOREIGN KEY (`OrganizerId`) REFERENCES `aspnetusers` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.events: ~2 rows (approximately)
INSERT INTO `events` (`Id`, `Title`, `Description`, `Location`, `StartDate`, `EndDate`, `OrganizerId`, `CreatedDate`) VALUES
	(1, 'Sladkarnica nedelq', 'adskoto party', 'Nqkude v Trg', '2026-02-02 00:05:00.000000', '2026-02-25 00:05:00.000000', '6012befa-f8e9-4484-8f03-853672c8ea37', '2026-02-11 00:05:11.536308'),
	(2, 'Event123', 'Hubava rabota', 'nz BRAT', '2026-02-25 00:09:00.000000', '2026-02-02 00:09:00.000000', '6012befa-f8e9-4484-8f03-853672c8ea37', '2026-02-11 00:09:55.065781'),
	(4, 'asdas', 'sdfsdggas', 'assddSDFFS', '2026-02-19 11:22:00.000000', '2026-05-01 11:22:00.000000', '6012befa-f8e9-4484-8f03-853672c8ea37', '2026-02-11 11:22:21.351421');

-- Dumping structure for table eventix.orderitems
CREATE TABLE IF NOT EXISTS `orderitems` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrderId` int NOT NULL,
  `TicketId` int NOT NULL,
  `Quantity` int NOT NULL,
  `Price` decimal(65,30) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_OrderItems_OrderId` (`OrderId`),
  KEY `IX_OrderItems_TicketId` (`TicketId`),
  CONSTRAINT `FK_OrderItems_Orders_OrderId` FOREIGN KEY (`OrderId`) REFERENCES `orders` (`Id`) ON DELETE CASCADE,
  CONSTRAINT `FK_OrderItems_Tickets_TicketId` FOREIGN KEY (`TicketId`) REFERENCES `tickets` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.orderitems: ~8 rows (approximately)
INSERT INTO `orderitems` (`Id`, `OrderId`, `TicketId`, `Quantity`, `Price`) VALUES
	(1, 1, 2, 1, 67.000000000000000000000000000000),
	(2, 2, 2, 1, 67.000000000000000000000000000000),
	(3, 3, 5, 9, 200.000000000000000000000000000000),
	(4, 4, 5, 21, 200.000000000000000000000000000000),
	(5, 5, 5, 20, 200.000000000000000000000000000000),
	(6, 6, 6, 22, 100.000000000000000000000000000000),
	(7, 7, 6, 38, 100.000000000000000000000000000000),
	(8, 8, 1, 3, 500.000000000000000000000000000000);

-- Dumping structure for table eventix.orders
CREATE TABLE IF NOT EXISTS `orders` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `UserId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `TotalPrice` decimal(65,30) NOT NULL,
  `Status` int NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_Orders_UserId` (`UserId`),
  CONSTRAINT `FK_Orders_AspNetUsers_UserId` FOREIGN KEY (`UserId`) REFERENCES `aspnetusers` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.orders: ~8 rows (approximately)
INSERT INTO `orders` (`Id`, `UserId`, `CreatedAt`, `TotalPrice`, `Status`) VALUES
	(1, '6012befa-f8e9-4484-8f03-853672c8ea37', '2026-02-13 20:41:13.586689', 67.000000000000000000000000000000, 2),
	(2, '6012befa-f8e9-4484-8f03-853672c8ea37', '2026-02-13 20:41:28.031114', 67.000000000000000000000000000000, 2),
	(3, '6012befa-f8e9-4484-8f03-853672c8ea37', '2026-02-13 20:45:09.403868', 1800.000000000000000000000000000000, 0),
	(4, '6012befa-f8e9-4484-8f03-853672c8ea37', '2026-02-13 20:47:03.264185', 4200.000000000000000000000000000000, 0),
	(5, '08bd7faf-b01c-4708-a521-7fe6e4fb01f3', '2026-02-13 20:52:51.713189', 4000.000000000000000000000000000000, 0),
	(6, '6012befa-f8e9-4484-8f03-853672c8ea37', '2026-02-14 10:43:44.388754', 2200.000000000000000000000000000000, 0),
	(7, '6012befa-f8e9-4484-8f03-853672c8ea37', '2026-02-14 10:44:09.462058', 3800.000000000000000000000000000000, 4),
	(8, '4e1f6b97-183b-4aa5-99da-5f7915d40baa', '2026-02-14 10:46:58.569374', 1500.000000000000000000000000000000, 2);

-- Dumping structure for table eventix.tickets
CREATE TABLE IF NOT EXISTS `tickets` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `EventId` int NOT NULL,
  `Price` decimal(65,30) NOT NULL,
  `Quantity` int NOT NULL,
  `Type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedDate` datetime(6) NOT NULL DEFAULT '0001-01-01 00:00:00.000000',
  PRIMARY KEY (`Id`),
  KEY `IX_Tickets_EventId` (`EventId`),
  CONSTRAINT `FK_Tickets_Events_EventId` FOREIGN KEY (`EventId`) REFERENCES `events` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.tickets: ~5 rows (approximately)
INSERT INTO `tickets` (`Id`, `EventId`, `Price`, `Quantity`, `Type`, `CreatedDate`) VALUES
	(1, 2, 500.000000000000000000000000000000, 50, 'VIP', '2026-02-11 00:28:22.892880'),
	(2, 2, 67.000000000000000000000000000000, 149, 'Normal person ong', '2026-02-11 00:28:51.265121'),
	(4, 2, 0.600000000000000000000000000000, 10000, 'chovekj', '2026-02-11 11:23:39.117068'),
	(5, 1, 200.000000000000000000000000000000, 0, 'asd', '2026-02-11 11:54:52.141103'),
	(6, 4, 100.000000000000000000000000000000, 0, 'asd', '2026-02-14 10:43:13.121318');

-- Dumping structure for table eventix.__efmigrationshistory
CREATE TABLE IF NOT EXISTS `__efmigrationshistory` (
  `MigrationId` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProductVersion` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`MigrationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table eventix.__efmigrationshistory: ~4 rows (approximately)
INSERT INTO `__efmigrationshistory` (`MigrationId`, `ProductVersion`) VALUES
	('20260206204216_InitialMigration', '8.0.2'),
	('20260210214001_OrganizerAppUser', '8.0.2'),
	('20260210221850_InitialTicketsMig', '8.0.2'),
	('20260213182556_order', '8.0.2');

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
