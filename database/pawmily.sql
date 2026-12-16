-- MySQL dump 10.13  Distrib 8.4.3, for Win64 (x86_64)
--
-- Host: localhost    Database: pawmily
-- ------------------------------------------------------
-- Server version	8.4.3

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `pawmily`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `pawmily` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `pawmily`;

--
-- Table structure for table `adoption_applications`
--

DROP TABLE IF EXISTS `adoption_applications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `adoption_applications` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `pet_id` bigint unsigned NOT NULL,
  `status` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'submitted',
  `answers` json NOT NULL,
  `contact_method` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `commitment_accepted` tinyint(1) NOT NULL DEFAULT '0',
  `decision_note` text COLLATE utf8mb4_unicode_ci,
  `decided_at` timestamp NULL DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `cancelled_at` timestamp NULL DEFAULT NULL,
  `pickup_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `certificate_number` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `adoption_applications_pickup_code_unique` (`pickup_code`),
  UNIQUE KEY `adoption_applications_certificate_number_unique` (`certificate_number`),
  KEY `adoption_applications_user_id_foreign` (`user_id`),
  KEY `adoption_applications_pet_id_status_index` (`pet_id`,`status`),
  KEY `adoption_applications_status_index` (`status`),
  CONSTRAINT `adoption_applications_pet_id_foreign` FOREIGN KEY (`pet_id`) REFERENCES `pets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `adoption_applications_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `adoption_applications`
--

LOCK TABLES `adoption_applications` WRITE;
/*!40000 ALTER TABLE `adoption_applications` DISABLE KEYS */;
INSERT INTO `adoption_applications` VALUES (1,2,1,'completed','{\"living\": {\"tenure\": \"Owned\", \"home_type\": \"House\", \"other_pets\": \"None\", \"household_agrees\": \"Yes\"}, \"personal\": {\"age\": 25, \"city\": \"Surabaya\", \"email\": \"adopter@pawmily.test\", \"phone\": \"08123456789\", \"address\": \"Jl. Contoh 1\", \"full_name\": \"Demo Adopter\"}, \"experience\": {\"reason\": \"I love cats\", \"care_costs\": \"Yes\", \"experience\": \"Some\", \"time_alone\": \"4 hours\", \"travel_plan\": \"Pet sitter\"}, \"commitments\": {\"long_term\": true, \"food_costs\": true, \"emergency_costs\": true, \"routine_checkups\": true, \"no_abandon_no_sale\": true}}','whatsapp',1,NULL,'2026-12-15 21:31:31','2026-12-15 22:41:23',NULL,'PM-ADOPT-0001','PM-CERT-2026-0001','2026-12-15 21:27:11','2026-12-15 22:41:23'),(2,2,2,'completed','{\"living\": {\"tenure\": \"I own it\", \"home_type\": \"House with a yard\", \"other_pets\": \"No other pets\", \"household_agrees\": \"Just me\"}, \"personal\": {\"age\": 24, \"city\": \"55874\", \"email\": \"adopter@pawmily.test\", \"phone\": \"082133657112\", \"address\": \"jalan tunjungan 65 a\", \"full_name\": \"Cello SI G 24\"}, \"experience\": {\"reason\": \"coocmelon yea\", \"care_costs\": \"Yes, I can cover it\", \"experience\": \"Had pets before\", \"time_alone\": \"Up to 4 hours\", \"travel_plan\": \"Pet sitter or boarding\"}, \"commitments\": {\"home_visit_ok\": true, \"information_true\": true, \"no_guarantee_ack\": true}}','whatsapp',1,NULL,'2026-12-16 03:07:54','2026-12-16 03:13:57',NULL,'PM-ADOPT-0002','PM-CERT-2026-0002','2026-12-16 02:58:32','2026-12-16 03:13:57');
/*!40000 ALTER TABLE `adoption_applications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `adoption_costs`
--

DROP TABLE IF EXISTS `adoption_costs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `adoption_costs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `pet_id` bigint unsigned NOT NULL,
  `health_document_id` bigint unsigned DEFAULT NULL,
  `type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'expense',
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `date_label` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amount` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `adoption_costs_pet_id_foreign` (`pet_id`),
  KEY `adoption_costs_health_document_id_foreign` (`health_document_id`),
  CONSTRAINT `adoption_costs_health_document_id_foreign` FOREIGN KEY (`health_document_id`) REFERENCES `health_documents` (`id`) ON DELETE SET NULL,
  CONSTRAINT `adoption_costs_pet_id_foreign` FOREIGN KEY (`pet_id`) REFERENCES `pets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=177 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `adoption_costs`
--

LOCK TABLES `adoption_costs` WRITE;
/*!40000 ALTER TABLE `adoption_costs` DISABLE KEYS */;
INSERT INTO `adoption_costs` VALUES (89,1,1,'expense','Vaccination','Oct 2026',155000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(90,1,NULL,'expense','Health check-up','Oct 2026',50000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(91,1,NULL,'expense','Deworming','Oct 2026',15000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(92,1,NULL,'expense','Food & care','Oct 2026',80000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(93,2,3,'expense','Vaccination','Oct 2026',310000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(94,2,NULL,'expense','Health check-up','Oct 2026',100000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(95,2,NULL,'expense','Deworming','Oct 2026',30000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(96,2,NULL,'expense','Food & care','Oct 2026',160000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(97,3,5,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(98,3,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(99,3,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(100,3,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(101,4,7,'expense','Vaccination','Oct 2026',155000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(102,4,NULL,'expense','Health check-up','Oct 2026',50000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(103,4,NULL,'expense','Deworming','Oct 2026',15000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(104,4,NULL,'expense','Food & care','Oct 2026',80000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(105,5,9,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(106,5,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(107,5,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(108,5,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(109,6,11,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(110,6,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(111,6,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(112,6,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(113,7,13,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(114,7,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(115,7,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(116,7,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(117,8,15,'expense','Vaccination','Oct 2026',155000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(118,8,NULL,'expense','Health check-up','Oct 2026',50000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(119,8,NULL,'expense','Deworming','Oct 2026',15000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(120,8,NULL,'expense','Food & care','Oct 2026',80000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(121,9,17,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(122,9,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(123,9,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(124,9,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(125,10,19,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(126,10,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(127,10,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(128,10,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(129,11,21,'expense','Vaccination','Oct 2026',310000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(130,11,NULL,'expense','Health check-up','Oct 2026',100000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(131,11,NULL,'expense','Deworming','Oct 2026',30000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(132,11,NULL,'expense','Food & care','Oct 2026',160000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(133,12,23,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(134,12,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(135,12,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(136,12,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(137,13,25,'expense','Vaccination','Oct 2026',155000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(138,13,NULL,'expense','Health check-up','Oct 2026',50000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(139,13,NULL,'expense','Deworming','Oct 2026',15000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(140,13,NULL,'expense','Food & care','Oct 2026',80000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(141,14,27,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(142,14,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(143,14,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(144,14,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(145,15,29,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(146,15,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(147,15,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(148,15,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(149,16,31,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(150,16,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(151,16,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(152,16,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(153,17,33,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(154,17,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(155,17,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(156,17,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(157,18,35,'expense','Vaccination','Oct 2026',310000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(158,18,NULL,'expense','Health check-up','Oct 2026',100000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(159,18,NULL,'expense','Deworming','Oct 2026',30000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(160,18,NULL,'expense','Food & care','Oct 2026',160000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(161,19,37,'expense','Vaccination','Oct 2026',310000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(162,19,NULL,'expense','Health check-up','Oct 2026',100000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(163,19,NULL,'expense','Deworming','Oct 2026',30000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(164,19,NULL,'expense','Food & care','Oct 2026',160000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(165,20,39,'expense','Vaccination','Oct 2026',155000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(166,20,NULL,'expense','Health check-up','Oct 2026',50000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(167,20,NULL,'expense','Deworming','Oct 2026',15000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(168,20,NULL,'expense','Food & care','Oct 2026',80000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(169,21,41,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(170,21,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(171,21,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(172,21,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(173,22,43,'expense','Vaccination','Oct 2026',235000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(174,22,NULL,'expense','Health check-up','Oct 2026',75000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(175,22,NULL,'expense','Deworming','Oct 2026',25000,'2026-12-15 23:43:39','2026-12-15 23:43:39'),(176,22,NULL,'expense','Food & care','Oct 2026',115000,'2026-12-15 23:43:39','2026-12-15 23:43:39');
/*!40000 ALTER TABLE `adoption_costs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `application_status_histories`
--

DROP TABLE IF EXISTS `application_status_histories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `application_status_histories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `adoption_application_id` bigint unsigned NOT NULL,
  `from_status` varchar(24) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `to_status` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL,
  `actor_id` bigint unsigned DEFAULT NULL,
  `note` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `application_status_histories_adoption_application_id_foreign` (`adoption_application_id`),
  KEY `application_status_histories_actor_id_foreign` (`actor_id`),
  CONSTRAINT `application_status_histories_actor_id_foreign` FOREIGN KEY (`actor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `application_status_histories_adoption_application_id_foreign` FOREIGN KEY (`adoption_application_id`) REFERENCES `adoption_applications` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `application_status_histories`
--

LOCK TABLES `application_status_histories` WRITE;
/*!40000 ALTER TABLE `application_status_histories` DISABLE KEYS */;
INSERT INTO `application_status_histories` VALUES (1,1,NULL,'submitted',2,'Application submitted','2026-12-15 21:27:11'),(2,1,'submitted','under_review',1,NULL,'2026-12-15 21:30:13'),(3,1,'under_review','approved',1,NULL,'2026-12-15 21:31:31'),(4,1,'approved','completed',1,'Handover confirmed','2026-12-15 22:41:23'),(5,2,NULL,'submitted',2,'Application submitted','2026-12-16 02:58:32'),(6,2,'submitted','under_review',1,NULL,'2026-12-16 03:07:39'),(7,2,'under_review','approved',1,NULL,'2026-12-16 03:07:54'),(8,2,'approved','completed',1,'Handover confirmed','2026-12-16 03:13:57');
/*!40000 ALTER TABLE `application_status_histories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `articles`
--

DROP TABLE IF EXISTS `articles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `articles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `excerpt` text COLLATE utf8mb4_unicode_ci,
  `body` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `author` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `source_url` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hero_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `articles`
--

LOCK TABLES `articles` WRITE;
/*!40000 ALTER TABLE `articles` DISABLE KEYS */;
INSERT INTO `articles` VALUES (1,'First week with your new cat','care','Settling in: a quiet room, a litter box, and patience.','Settling in: a quiet room, a litter box, and patience.\n\nSample content.','PawMily Team',NULL,NULL,'2026-12-15 23:43:39','2026-12-15 18:38:20','2026-12-15 23:43:39'),(2,'Understanding vaccine schedules','health','A plain-language guide. Always ask your vet.','A plain-language guide. Always ask your vet.\n\nSample content.','PawMily Team',NULL,NULL,'2026-12-15 23:43:39','2026-12-15 18:38:20','2026-12-15 23:43:39'),(3,'Preparing your home for a puppy','care','Safe spaces, routines, and the first vet visit.','Safe spaces, routines, and the first vet visit.\n\nSample content.','PawMily Team',NULL,NULL,'2026-12-15 23:43:39','2026-12-15 18:38:20','2026-12-15 23:43:39');
/*!40000 ALTER TABLE `articles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cache`
--

DROP TABLE IF EXISTS `cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache`
--

LOCK TABLES `cache` WRITE;
/*!40000 ALTER TABLE `cache` DISABLE KEYS */;
INSERT INTO `cache` VALUES ('laravel-cache-5c785c036466adea360111aa28563bfd556b5fba','i:1;',1797416518),('laravel-cache-5c785c036466adea360111aa28563bfd556b5fba:timer','i:1797416518;',1797416518),('laravel-cache-da4b9237bacccdf19c0760cab7aec4a8359010b0','i:1;',1797415857),('laravel-cache-da4b9237bacccdf19c0760cab7aec4a8359010b0:timer','i:1797415857;',1797415857);
/*!40000 ALTER TABLE `cache` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cache_locks`
--

DROP TABLE IF EXISTS `cache_locks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache_locks` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache_locks`
--

LOCK TABLES `cache_locks` WRITE;
/*!40000 ALTER TABLE `cache_locks` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache_locks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `clinics`
--

DROP TABLE IF EXISTS `clinics`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinics` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hours` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clinics`
--

LOCK TABLES `clinics` WRITE;
/*!40000 ALTER TABLE `clinics` DISABLE KEYS */;
INSERT INTO `clinics` VALUES (1,'Klinik Hewan Surabaya','Jl. Raya Darmo No. 45, Surabaya','Surabaya','+62 31 5550 142','Mon–Sat, 09:00–17:00','2026-12-15 18:38:19','2026-12-15 18:38:19');
/*!40000 ALTER TABLE `clinics` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `failed_jobs`
--

DROP TABLE IF EXISTS `failed_jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `failed_jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `failed_jobs`
--

LOCK TABLES `failed_jobs` WRITE;
/*!40000 ALTER TABLE `failed_jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `failed_jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `favorites`
--

DROP TABLE IF EXISTS `favorites`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `favorites` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `pet_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `favorites_user_id_pet_id_unique` (`user_id`,`pet_id`),
  KEY `favorites_pet_id_foreign` (`pet_id`),
  CONSTRAINT `favorites_pet_id_foreign` FOREIGN KEY (`pet_id`) REFERENCES `pets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `favorites_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `favorites`
--

LOCK TABLES `favorites` WRITE;
/*!40000 ALTER TABLE `favorites` DISABLE KEYS */;
INSERT INTO `favorites` VALUES (1,2,2,'2026-12-15 23:26:54','2026-12-15 23:26:54'),(2,2,3,'2026-12-15 23:28:37','2026-12-15 23:28:37');
/*!40000 ALTER TABLE `favorites` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `followup_reports`
--

DROP TABLE IF EXISTS `followup_reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `followup_reports` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `adoption_application_id` bigint unsigned NOT NULL,
  `day` smallint unsigned NOT NULL,
  `condition` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL,
  `signs` json DEFAULT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `photo_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `submitted_at` timestamp NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `followup_reports_adoption_application_id_day_unique` (`adoption_application_id`,`day`),
  CONSTRAINT `followup_reports_adoption_application_id_foreign` FOREIGN KEY (`adoption_application_id`) REFERENCES `adoption_applications` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `followup_reports`
--

LOCK TABLES `followup_reports` WRITE;
/*!40000 ALTER TABLE `followup_reports` DISABLE KEYS */;
INSERT INTO `followup_reports` VALUES (1,2,7,'healthy','[\"Eating well\"]','ceria dan menyenangkan','followups/2/4BHM3mhPmcNl9o5fPN5lrjuY66FjK5aAgb4cebjj.jpg','2026-12-16 03:21:50','2026-12-16 03:21:50','2026-12-16 03:21:50');
/*!40000 ALTER TABLE `followup_reports` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `health_documents`
--

DROP TABLE IF EXISTS `health_documents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `health_documents` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `pet_id` bigint unsigned NOT NULL,
  `kind` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `issued_on` date NOT NULL,
  `issuer` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `vet_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vaccine` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dose_dates` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `next_due` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `findings` text COLLATE utf8mb4_unicode_ci,
  `file_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'document_reviewed',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `health_documents_pet_id_foreign` (`pet_id`),
  CONSTRAINT `health_documents_pet_id_foreign` FOREIGN KEY (`pet_id`) REFERENCES `pets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=45 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `health_documents`
--

LOCK TABLES `health_documents` WRITE;
/*!40000 ALTER TABLE `health_documents` DISABLE KEYS */;
INSERT INTO `health_documents` VALUES (1,1,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','F3 (Tricat)','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:19','2026-12-15 18:38:19'),(2,1,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:19','2026-12-15 18:38:19'),(3,2,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','DHPPi','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:19','2026-12-15 18:38:19'),(4,2,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:19','2026-12-15 18:38:19'),(5,3,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','DHPPi','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(6,3,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(7,4,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','F3 (Tricat)','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(8,4,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(9,5,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','DHPPi','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(10,5,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(11,6,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','F3 (Tricat)','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(12,6,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(13,7,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','DHPPi','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(14,7,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(15,8,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','F3 (Tricat)','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(16,8,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(17,9,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','F3 (Tricat)','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(18,9,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(19,10,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','DHPPi','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(20,10,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(21,11,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','F3 (Tricat)','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(22,11,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(23,12,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','DHPPi','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(24,12,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(25,13,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','F3 (Tricat)','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(26,13,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(27,14,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','DHPPi','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(28,14,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(29,15,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','F3 (Tricat)','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(30,15,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(31,16,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','DHPPi','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(32,16,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(33,17,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','DHPPi','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(34,17,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(35,18,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','DHPPi','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(36,18,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(37,19,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','DHPPi','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(38,19,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(39,20,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','F3 (Tricat)','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(40,20,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(41,21,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','F3 (Tricat)','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(42,21,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(43,22,'vaccination','Vaccination Certificate','Vaccination','2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','F3 (Tricat)','16 Oct 2026','16 Jan 2027',NULL,NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20'),(44,22,'checkup','Health Check-up','Check-up','2026-11-16','Klinik Hewan Surabaya','drh. Ayu Pratama',NULL,NULL,NULL,'Healthy and active. No signs of illness at the time of examination.',NULL,'document_reviewed','2026-12-15 18:38:20','2026-12-15 18:38:20');
/*!40000 ALTER TABLE `health_documents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `job_batches`
--

DROP TABLE IF EXISTS `job_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `job_batches` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `job_batches`
--

LOCK TABLES `job_batches` WRITE;
/*!40000 ALTER TABLE `job_batches` DISABLE KEYS */;
/*!40000 ALTER TABLE `job_batches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jobs`
--

DROP TABLE IF EXISTS `jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` smallint unsigned NOT NULL,
  `reserved_at` int unsigned DEFAULT NULL,
  `available_at` int unsigned NOT NULL,
  `created_at` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobs`
--

LOCK TABLES `jobs` WRITE;
/*!40000 ALTER TABLE `jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES (1,'0001_01_01_000000_create_users_table',1),(2,'0001_01_01_000001_create_cache_table',1),(3,'0001_01_01_000002_create_jobs_table',1),(4,'2026_12_16_013520_create_personal_access_tokens_table',1),(5,'2026_12_16_000001_add_profile_fields_to_users_table',2),(6,'2026_12_16_000002_create_shelters_table',2),(7,'2026_12_16_000003_create_clinics_table',2),(8,'2026_12_16_000004_create_pets_table',2),(9,'2026_12_16_000005_create_health_documents_table',2),(10,'2026_12_16_000006_create_vaccination_records_table',2),(11,'2026_12_16_000007_create_adoption_costs_table',2),(12,'2026_12_16_000008_create_adoption_applications_table',2),(13,'2026_12_16_000009_create_application_status_histories_table',2),(14,'2026_12_16_000010_create_payments_table',2),(15,'2026_12_16_000011_create_payment_proofs_table',2),(16,'2026_12_16_000012_create_payment_verifications_table',2),(17,'2026_12_16_000013_create_pickup_appointments_table',2),(18,'2026_12_16_000014_create_followup_reports_table',2),(19,'2026_12_16_000015_create_favorites_table',2),(20,'2026_12_16_000016_create_notifications_table',2),(21,'2026_12_16_000017_create_articles_table',2),(22,'2026_12_16_000018_add_photo_fields_to_pets_table',3);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `category` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `target` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'none',
  `adoption_application_id` bigint unsigned DEFAULT NULL,
  `pet_id` bigint unsigned DEFAULT NULL,
  `day` smallint unsigned DEFAULT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `notifications_adoption_application_id_foreign` (`adoption_application_id`),
  KEY `notifications_pet_id_foreign` (`pet_id`),
  KEY `notifications_user_id_read_at_index` (`user_id`,`read_at`),
  CONSTRAINT `notifications_adoption_application_id_foreign` FOREIGN KEY (`adoption_application_id`) REFERENCES `adoption_applications` (`id`) ON DELETE SET NULL,
  CONSTRAINT `notifications_pet_id_foreign` FOREIGN KEY (`pet_id`) REFERENCES `pets` (`id`) ON DELETE SET NULL,
  CONSTRAINT `notifications_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES (1,2,'application','Application sent','Your application #PM-0001 for Orien was sent. Happy Paws Shelter will review it.','tracking',1,1,NULL,NULL,'2026-12-15 21:27:11','2026-12-15 21:27:11'),(2,2,'application','Application approved','Happy Paws Shelter approved your application for Orien.','tracking',1,1,NULL,NULL,'2026-12-15 21:31:31','2026-12-15 21:31:31'),(3,2,'application','Payment code issued','Pay the contribution for Orien within 24 hours using code PMY-261216-SZWYY.','payment',1,1,NULL,NULL,'2026-12-15 21:31:31','2026-12-15 21:31:31'),(4,2,'application','Payment proof sent','Your transfer proof for Orien was received and is waiting for an admin to validate it.','payment',1,1,NULL,NULL,'2026-12-15 22:40:51','2026-12-15 22:40:51'),(5,2,'application','Payment confirmed','An admin confirmed your transfer. Pickup information for Orien is now available.','pickup',1,1,NULL,NULL,'2026-12-15 22:40:58','2026-12-15 22:40:58'),(6,2,'application','Pickup details updated','Pickup information for Orien is ready. Open it to see the clinic and schedule.','pickup',1,1,NULL,NULL,'2026-12-15 22:41:12','2026-12-15 22:41:12'),(7,2,'application','Pickup details updated','Pickup information for Orien is ready. Open it to see the clinic and schedule.','pickup',1,1,NULL,NULL,'2026-12-15 22:41:15','2026-12-15 22:41:15'),(8,2,'application','Adoption completed','Orien is now officially adopted. Your adoption certificate is ready.','certificate',1,1,NULL,NULL,'2026-12-15 22:41:23','2026-12-15 22:41:23'),(9,2,'follow_up','Follow-up reminder','Your first check-in for Orien is around 23 Dec 2026. You can also add a report anytime.','follow_up',1,1,7,NULL,'2026-12-15 22:41:23','2026-12-15 22:41:23'),(10,2,'application','Pickup details updated','Pickup information for Orien is ready. Open it to see the clinic and schedule.','pickup',1,1,NULL,NULL,'2026-12-16 00:38:53','2026-12-16 00:38:53'),(11,2,'application','Application sent','Your application #PM-0002 for Maxim was sent. Happy Paws Shelter will review it.','tracking',2,2,NULL,NULL,'2026-12-16 02:58:32','2026-12-16 02:58:32'),(12,2,'application','Application approved','Happy Paws Shelter approved your application for Maxim.','tracking',2,2,NULL,NULL,'2026-12-16 03:07:54','2026-12-16 03:07:54'),(13,2,'application','Payment code issued','Pay the contribution for Maxim within 24 hours using code PMY-261216-ZAZ4L.','payment',2,2,NULL,NULL,'2026-12-16 03:07:54','2026-12-16 03:07:54'),(14,2,'application','Payment proof sent','Your transfer proof for Maxim was received and is waiting for an admin to validate it.','payment',2,2,NULL,NULL,'2026-12-16 03:09:57','2026-12-16 03:09:57'),(15,2,'application','Payment confirmed','An admin confirmed your transfer. Pickup information for Maxim is now available.','pickup',2,2,NULL,NULL,'2026-12-16 03:12:15','2026-12-16 03:12:15'),(16,2,'application','Pickup details updated','Pickup information for Maxim is ready. Open it to see the clinic and schedule.','pickup',2,2,NULL,NULL,'2026-12-16 03:12:46','2026-12-16 03:12:46'),(17,2,'application','Adoption completed','Maxim is now officially adopted. Your adoption certificate is ready.','certificate',2,2,NULL,NULL,'2026-12-16 03:13:57','2026-12-16 03:13:57'),(18,2,'follow_up','Follow-up reminder','Your first check-in for Maxim is around 23 Dec 2026. You can also add a report anytime.','follow_up',2,2,7,NULL,'2026-12-16 03:13:57','2026-12-16 03:13:57'),(19,2,'follow_up','Day-7 report sent','Thank you! Happy Paws Shelter received your update about Maxim.','none',2,2,NULL,NULL,'2026-12-16 03:21:50','2026-12-16 03:21:50'),(20,2,'follow_up','Reminder: Day-30 report','Your next check-in for Maxim is around 15 Jan 2027.','follow_up',2,2,30,NULL,'2026-12-16 03:21:50','2026-12-16 03:21:50');
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_reset_tokens`
--

DROP TABLE IF EXISTS `password_reset_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_tokens`
--

LOCK TABLES `password_reset_tokens` WRITE;
/*!40000 ALTER TABLE `password_reset_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `password_reset_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment_proofs`
--

DROP TABLE IF EXISTS `payment_proofs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment_proofs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `payment_id` bigint unsigned NOT NULL,
  `path` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `original_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mime` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `size` int unsigned NOT NULL DEFAULT '0',
  `uploaded_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `payment_proofs_payment_id_foreign` (`payment_id`),
  CONSTRAINT `payment_proofs_payment_id_foreign` FOREIGN KEY (`payment_id`) REFERENCES `payments` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment_proofs`
--

LOCK TABLES `payment_proofs` WRITE;
/*!40000 ALTER TABLE `payment_proofs` DISABLE KEYS */;
INSERT INTO `payment_proofs` VALUES (1,1,'payment-proofs/1/4Uu2eSMB0kNXBNtBrlaZustU2UyPsDzcoLoy1BsU.png','bukti.png','image/png',2327126,'2026-12-16 05:40:51'),(2,2,'payment-proofs/2/gTU9JOPGkLjEYX2zZuulxLFTdzXipOawm7jcmsGe.png','scaled_DASHBOARD SWK.png','application/octet-stream',414701,'2026-12-16 10:09:57');
/*!40000 ALTER TABLE `payment_proofs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment_verifications`
--

DROP TABLE IF EXISTS `payment_verifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment_verifications` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `payment_id` bigint unsigned NOT NULL,
  `admin_id` bigint unsigned DEFAULT NULL,
  `decision` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount_matched` tinyint(1) NOT NULL DEFAULT '0',
  `account_matched` tinyint(1) NOT NULL DEFAULT '0',
  `date_valid` tinyint(1) NOT NULL DEFAULT '0',
  `funds_received` tinyint(1) NOT NULL DEFAULT '0',
  `reason` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `payment_verifications_payment_id_foreign` (`payment_id`),
  KEY `payment_verifications_admin_id_foreign` (`admin_id`),
  CONSTRAINT `payment_verifications_admin_id_foreign` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `payment_verifications_payment_id_foreign` FOREIGN KEY (`payment_id`) REFERENCES `payments` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment_verifications`
--

LOCK TABLES `payment_verifications` WRITE;
/*!40000 ALTER TABLE `payment_verifications` DISABLE KEYS */;
INSERT INTO `payment_verifications` VALUES (1,1,1,'paid',1,1,1,1,NULL,'2026-12-16 05:40:58'),(2,2,1,'paid',1,1,1,1,NULL,'2026-12-16 10:12:14');
/*!40000 ALTER TABLE `payment_verifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `adoption_application_id` bigint unsigned NOT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` bigint unsigned NOT NULL,
  `bank_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `account_number` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `account_holder` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending_payment',
  `issued_at` timestamp NOT NULL,
  `expires_at` timestamp NOT NULL,
  `paid_at` timestamp NULL DEFAULT NULL,
  `reject_reason` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `payments_code_unique` (`code`),
  KEY `payments_adoption_application_id_foreign` (`adoption_application_id`),
  KEY `payments_status_index` (`status`),
  KEY `payments_expires_at_index` (`expires_at`),
  CONSTRAINT `payments_adoption_application_id_foreign` FOREIGN KEY (`adoption_application_id`) REFERENCES `adoption_applications` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payments`
--

LOCK TABLES `payments` WRITE;
/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
INSERT INTO `payments` VALUES (1,1,'PMY-261216-SZWYY',300000,'BCA','8830124567','Happy Paws Shelter','paid','2026-12-15 21:31:31','2026-12-16 21:31:31','2026-12-15 22:40:58',NULL,'2026-12-15 21:31:31','2026-12-15 22:40:58'),(2,2,'PMY-261216-ZAZ4L',600000,'BCA','8830124567','Happy Paws Shelter','paid','2026-12-16 03:07:54','2026-12-17 03:07:54','2026-12-16 03:12:15',NULL,'2026-12-16 03:07:54','2026-12-16 03:12:15');
/*!40000 ALTER TABLE `payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `personal_access_tokens`
--

DROP TABLE IF EXISTS `personal_access_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint unsigned NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `personal_access_tokens`
--

LOCK TABLES `personal_access_tokens` WRITE;
/*!40000 ALTER TABLE `personal_access_tokens` DISABLE KEYS */;
INSERT INTO `personal_access_tokens` VALUES (1,'App\\Models\\User',2,'mobile','e83063c2ddf3d61274da7ce7f540dc59b2f4f05a26d9d0e2178de6b4fdd06b3c','[\"*\"]','2026-12-15 20:19:44',NULL,'2026-12-15 20:04:24','2026-12-15 20:19:44'),(2,'App\\Models\\User',2,'mobile','60375dd42bc3d5827a0f561d6b8bae82a4da7d69d3b479cad165adfc2ae69702','[\"*\"]',NULL,NULL,'2026-12-15 21:25:23','2026-12-15 21:25:23'),(3,'App\\Models\\User',2,'mobile','23068e8619e1ba386363f2d47583f67cb72ad52be542af77fc8c0e8e4f346813','[\"*\"]','2026-12-15 22:48:53',NULL,'2026-12-15 21:26:53','2026-12-15 22:48:53'),(4,'App\\Models\\User',1,'mobile','433b86eecc91998b4a53a07ed5f00b76bd48e711f74381225a6c379651ad6f28','[\"*\"]','2026-12-15 22:41:22',NULL,'2026-12-15 21:27:28','2026-12-15 22:41:22'),(5,'App\\Models\\User',2,'mobile','5f52bc6ea1dc0f0c208a5361cbb0bff79efb99a338ab3d0123be0d54f3d1dbd7','[\"*\"]','2026-12-15 23:00:58',NULL,'2026-12-15 23:00:55','2026-12-15 23:00:58'),(6,'App\\Models\\User',2,'mobile','ff0bac3dd6af3cee507ed4bb21c8b02a5c5a824da438a838e36e31b7c5e70663','[\"*\"]','2026-12-15 23:07:51',NULL,'2026-12-15 23:07:47','2026-12-15 23:07:51'),(7,'App\\Models\\User',2,'mobile','9170eb618cabbe33345919b2a72271dd880cf45258e2d430e7b5e5441011753c','[\"*\"]','2026-12-15 23:25:11',NULL,'2026-12-15 23:17:38','2026-12-15 23:25:11'),(8,'App\\Models\\User',2,'mobile','b17685cc13657d6ca81ca91a67be88f27894ce91013d1c4c97bfd3bc230fd63d','[\"*\"]','2026-12-15 23:30:21',NULL,'2026-12-15 23:26:27','2026-12-15 23:30:21'),(9,'App\\Models\\User',2,'mobile','3856ddb9c880232e40f8b66f3d7825928ffa5ed6e767dc99721cebeced0f660a','[\"*\"]','2026-12-15 23:51:19',NULL,'2026-12-15 23:51:07','2026-12-15 23:51:19'),(10,'App\\Models\\User',2,'mobile','4f852c4fa1f66c707a1bf371afc2fed0c350964660df14a8d6b9ee803b2abeff','[\"*\"]','2026-12-15 23:55:56',NULL,'2026-12-15 23:51:58','2026-12-15 23:55:56'),(11,'App\\Models\\User',2,'mobile','c2ff2ec808bbe44c58724d0155b727fd2854f3f2bea7f875a1235d57109eaee6','[\"*\"]','2026-12-16 00:43:01',NULL,'2026-12-16 00:29:39','2026-12-16 00:43:01'),(12,'App\\Models\\User',1,'mobile','fa080f053aa1f1e375179ecfa7bb6f05ac0f71655794724eb7ae2fc812a08c1b','[\"*\"]','2026-12-16 00:42:07',NULL,'2026-12-16 00:33:01','2026-12-16 00:42:07'),(13,'App\\Models\\User',2,'mobile','acd87d85c86be4dec3e4088e05a1249ff12871112bab8bef854bad45b1438350','[\"*\"]','2026-12-16 00:47:19',NULL,'2026-12-16 00:47:02','2026-12-16 00:47:19'),(14,'App\\Models\\User',1,'mobile','4f369ca4bf9a8aece1980a75eb695b8f70c5710e53c33130299832717d366e9c','[\"*\"]',NULL,NULL,'2026-12-16 00:47:09','2026-12-16 00:47:09'),(15,'App\\Models\\User',2,'mobile','b3e58a1163788e328648728a284caf3b8c6f03bcc629ae75774f0f91c00e0852','[\"*\"]',NULL,NULL,'2026-12-16 02:48:50','2026-12-16 02:48:50'),(16,'App\\Models\\User',2,'mobile','d26f7710f52d42ce94f4ff2c77e693912c787b40498e7b80114403abfd75e0d6','[\"*\"]','2026-12-16 02:53:50',NULL,'2026-12-16 02:48:52','2026-12-16 02:53:50'),(17,'App\\Models\\User',2,'mobile','035366f7cc7c1852560825bd649a10c962283d437df9b08cfd8e44f9128cccc7','[\"*\"]','2026-12-16 03:14:33',NULL,'2026-12-16 02:56:30','2026-12-16 03:14:33'),(18,'App\\Models\\User',1,'mobile','0da43e765305c8edacaa009e19fb6205ca9fa872d12f98253bfd1d5cfe4508c6','[\"*\"]','2026-12-16 03:13:57',NULL,'2026-12-16 02:59:44','2026-12-16 03:13:57'),(19,'App\\Models\\User',2,'mobile','8d8e487a07a7bca8fcab0c218c1236b99dc0c8c000c4c0b43e360bd572eb8d87','[\"*\"]','2026-12-16 03:22:27',NULL,'2026-12-16 03:20:58','2026-12-16 03:22:27');
/*!40000 ALTER TABLE `personal_access_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pets`
--

DROP TABLE IF EXISTS `pets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pets` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `slug` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `shelter_id` bigint unsigned NOT NULL,
  `clinic_id` bigint unsigned DEFAULT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `species` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  `breed` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gender` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  `age_months` smallint unsigned NOT NULL,
  `size` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'medium',
  `location` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `summary` text COLLATE utf8mb4_unicode_ci,
  `photo_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `featured_photo_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `card_photo_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hero_color` varchar(9) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'available',
  `listing_status` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'published',
  `health_verified` tinyint(1) NOT NULL DEFAULT '0',
  `vet_assessment` text COLLATE utf8mb4_unicode_ci,
  `temperament` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'calm',
  `energy` tinyint unsigned NOT NULL DEFAULT '1',
  `company_need` tinyint unsigned NOT NULL DEFAULT '1',
  `grooming` tinyint unsigned NOT NULL DEFAULT '1',
  `special_care` tinyint unsigned NOT NULL DEFAULT '0',
  `monthly_cost` tinyint unsigned NOT NULL DEFAULT '1',
  `experience_needed` tinyint unsigned NOT NULL DEFAULT '0',
  `shedding` tinyint unsigned NOT NULL DEFAULT '1',
  `noise` tinyint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pets_slug_unique` (`slug`),
  KEY `pets_shelter_id_foreign` (`shelter_id`),
  KEY `pets_clinic_id_foreign` (`clinic_id`),
  KEY `pets_species_status_index` (`species`,`status`),
  KEY `pets_status_index` (`status`),
  KEY `pets_listing_status_index` (`listing_status`),
  CONSTRAINT `pets_clinic_id_foreign` FOREIGN KEY (`clinic_id`) REFERENCES `clinics` (`id`) ON DELETE SET NULL,
  CONSTRAINT `pets_shelter_id_foreign` FOREIGN KEY (`shelter_id`) REFERENCES `shelters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pets`
--

LOCK TABLES `pets` WRITE;
/*!40000 ALTER TABLE `pets` DISABLE KEYS */;
INSERT INTO `pets` VALUES (1,'orien',1,1,'Orien','cat','Munchkin','female',8,'small','Surabaya, Jawa Timur',NULL,'pets/orien/photo.webp','pets/orien/featured.webp',NULL,'#D2C7B6','adopted','published',1,'Healthy and active at the last check-up.','calm',1,1,1,0,0,0,1,0,'2026-12-15 18:38:19','2026-12-15 23:43:39'),(2,'maxim',1,1,'Maxim','dog','Golden','male',3,'large','Sidoarjo, Jawa Timur',NULL,'pets/maxim/photo.webp','pets/maxim/featured.webp',NULL,'#FFC48B','adopted','published',1,'Healthy and active at the last check-up.','playful',2,2,2,1,2,1,2,1,'2026-12-15 18:38:19','2026-12-16 03:13:57'),(3,'dominic',1,1,'Dominic','dog','Cockapoo','male',4,'medium','Malang, Jawa Timur',NULL,'pets/dominic/photo.webp','pets/dominic/featured.webp',NULL,'#DBC6AD','available','published',1,'Healthy and active at the last check-up.','playful',2,2,2,1,1,1,0,1,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(4,'luke',1,1,'Luke','cat','Tabby','male',2,'small','Gresik, Jawa Timur',NULL,'pets/luke/photo.webp','pets/luke/featured.webp',NULL,'#968B7F','available','published',1,'Healthy and active at the last check-up.','playful',2,1,0,1,0,1,1,1,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(5,'lucie',1,1,'Lucie','dog','Aussie','male',4,'medium','Sidoarjo, Jawa Timur','Lucie is a sweet, curious 4-month-old puppy rescued in Sidoarjo with a playful and gentle heart. He loves outdoor play, human companionship, and learning new things. Since he is still growing, he needs a patient, caring home ready to guide him with basic house routines and daily walks.','pets/lucie/photo.webp',NULL,NULL,'#ECDED1','available','published',1,'Healthy and active at the last check-up.','playful',2,2,2,1,2,1,2,1,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(6,'mowie',1,1,'Mowie','cat','Golden','female',3,'medium','Mojokerto, Jawa Timur',NULL,'pets/mowie/photo.webp',NULL,NULL,'#3C3533','available','published',1,'Healthy and active at the last check-up.','independent',1,0,2,1,1,1,2,0,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(7,'bobon',1,1,'Bobon','dog','Golden','male',3,'medium','Sidoarjo, Jawa Timur',NULL,'pets/bobon/photo.webp',NULL,NULL,'#EDE0D9','available','published',1,'Healthy and active at the last check-up.','playful',2,2,0,0,1,1,1,2,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(8,'snowie',1,1,'Snowie','cat','Golden','female',3,'small','Sidoarjo, Jawa Timur',NULL,'pets/snowie/photo.webp',NULL,NULL,'#B2A7A4','available','published',1,'Healthy and active at the last check-up.','playful',2,1,0,1,0,0,1,1,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(9,'catthie',1,1,'Catthie','cat','Golden','female',3,'medium','Sidoarjo, Jawa Timur',NULL,'pets/catthie/photo.webp',NULL,NULL,'#E0DAD5','available','published',1,'Healthy and active at the last check-up.','calm',0,1,2,1,1,1,2,0,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(10,'monie',1,1,'Monie','dog','Golden','female',3,'medium','Sidoarjo, Jawa Timur',NULL,'pets/monie/photo.webp',NULL,NULL,'#ECDED1','available','published',1,'Healthy and active at the last check-up.','playful',2,2,1,0,1,2,1,1,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(11,'mochi',1,1,'Mochi','cat','Maine Coon','female',12,'large','Surabaya, Jawa Timur',NULL,'pets/mochi/photo.webp',NULL,NULL,'#3C3533','available','published',1,'Healthy and active at the last check-up.','calm',1,0,2,1,2,1,2,0,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(12,'cooper',1,1,'Cooper','dog','Beagle','male',4,'medium','Gresik, Jawa Timur',NULL,'pets/cooper/photo.webp',NULL,NULL,'#EDE0D9','available','published',1,'Healthy and active at the last check-up.','playful',2,2,0,0,1,1,1,2,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(13,'luna',1,1,'Luna','cat','Domestic','female',2,'small','Malang, Jawa Timur',NULL,'pets/luna/photo.webp',NULL,NULL,'#B2A7A4','available','published',1,'Healthy and active at the last check-up.','playful',2,1,0,1,0,0,1,1,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(14,'ollie',1,1,'Ollie','dog','Aussie','male',5,'medium','Sidoarjo, Jawa Timur',NULL,'pets/ollie/photo.webp',NULL,NULL,'#ECDED1','available','published',1,'Healthy and active at the last check-up.','playful',2,2,1,0,1,2,1,1,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(15,'cleo',1,1,'Cleo','cat','Persian','female',24,'medium','Surabaya, Jawa Timur',NULL,'pets/cleo/photo.webp',NULL,NULL,'#E0DAD5','available','published',1,'Healthy and active at the last check-up.','independent',0,1,2,1,1,1,2,0,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(16,'bruno',1,1,'Bruno','dog','Beagle','male',12,'medium','Mojokerto, Jawa Timur',NULL,'pets/bruno/photo.webp',NULL,NULL,'#EDE0D9','available','published',1,'Healthy and active at the last check-up.','independent',2,1,0,0,1,1,1,2,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(17,'collie',1,1,'Collie','dog','Maltipoo','female',3,'small','Sidoarjo, Jawa Timur',NULL,'pets/collie/photo.webp',NULL,'pets/collie/card.webp','#4B3734','available','published',1,'Healthy and active at the last check-up.','playful',1,2,1,0,1,0,0,1,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(18,'kyla',1,1,'Kyla','dog','Labrador','female',15,'large','Surabaya, Jawa Timur',NULL,'pets/kyla/photo.webp',NULL,'pets/kyla/card.webp','#D2BEAE','available','published',1,'Healthy and active at the last check-up.','calm',2,1,1,0,2,1,2,1,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(19,'jasper',1,1,'Jasper','dog','Labrador','male',1,'large','Malang, Jawa Timur',NULL,'pets/jasper/photo.webp',NULL,'pets/jasper/card.webp','#B19A8B','available','published',1,'Healthy and active at the last check-up.','playful',2,2,1,1,2,1,2,1,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(20,'choco',1,1,'Choco','cat','Domestic Shorthair','male',18,'medium','Gresik, Jawa Timur',NULL,'pets/choco/photo.webp',NULL,'pets/choco/card.webp','#D2BEAE','available','published',1,'Healthy and active at the last check-up.','calm',0,0,0,0,0,0,1,0,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(21,'ginger',1,1,'Ginger','cat','Orange Tabby','female',24,'medium','Sidoarjo, Jawa Timur',NULL,'pets/ginger/photo.webp',NULL,'pets/ginger/card.webp','#D0B0A2','available','published',1,'Healthy and active at the last check-up.','playful',1,1,1,0,1,0,1,1,'2026-12-15 18:38:20','2026-12-15 23:43:39'),(22,'misty',1,1,'Misty','cat','Russian Blue','male',36,'small','Surabaya, Jawa Timur',NULL,'pets/misty/photo.webp',NULL,'pets/misty/card.webp','#E8DCD2','available','published',1,'Healthy and active at the last check-up.','independent',0,1,1,0,1,0,1,0,'2026-12-15 18:38:20','2026-12-15 23:43:39');
/*!40000 ALTER TABLE `pets` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pickup_appointments`
--

DROP TABLE IF EXISTS `pickup_appointments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pickup_appointments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `adoption_application_id` bigint unsigned NOT NULL,
  `clinic_id` bigint unsigned NOT NULL,
  `scheduled_at` timestamp NULL DEFAULT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pickup_appointments_adoption_application_id_unique` (`adoption_application_id`),
  KEY `pickup_appointments_clinic_id_foreign` (`clinic_id`),
  CONSTRAINT `pickup_appointments_adoption_application_id_foreign` FOREIGN KEY (`adoption_application_id`) REFERENCES `adoption_applications` (`id`) ON DELETE CASCADE,
  CONSTRAINT `pickup_appointments_clinic_id_foreign` FOREIGN KEY (`clinic_id`) REFERENCES `clinics` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pickup_appointments`
--

LOCK TABLES `pickup_appointments` WRITE;
/*!40000 ALTER TABLE `pickup_appointments` DISABLE KEYS */;
INSERT INTO `pickup_appointments` VALUES (1,1,1,'2026-12-22 03:00:00','Bawa kode adopsi dan KTP.','2026-12-15 22:41:12','2026-12-16 00:38:53'),(2,2,1,NULL,'Bring your ID.','2026-12-16 03:12:46','2026-12-16 03:12:46');
/*!40000 ALTER TABLE `pickup_appointments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions`
--

LOCK TABLES `sessions` WRITE;
/*!40000 ALTER TABLE `sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shelters`
--

DROP TABLE IF EXISTS `shelters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shelters` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'shelter',
  `city` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `location` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `whatsapp` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `verified` tinyint(1) NOT NULL DEFAULT '0',
  `authority_checked` tinyint(1) NOT NULL DEFAULT '0',
  `bank_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `account_number` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `account_holder` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shelters`
--

LOCK TABLES `shelters` WRITE;
/*!40000 ALTER TABLE `shelters` DISABLE KEYS */;
INSERT INTO `shelters` VALUES (1,'Happy Paws Shelter','shelter','Surabaya','Surabaya, Jawa Timur','+62 31 5550 100',NULL,1,1,'BCA','8830124567','Happy Paws Shelter','2026-12-15 18:38:19','2026-12-15 18:38:19');
/*!40000 ALTER TABLE `shelters` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `address` text COLLATE utf8mb4_unicode_ci,
  `photo_path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'adopter',
  `preferences` json DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`),
  UNIQUE KEY `users_username_unique` (`username`),
  KEY `users_role_index` (`role`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'PawMily Admin','admin','admin@pawmily.test',NULL,NULL,'$2y$12$zNSmJx.KNeQI4oWAu5EcaeZ62VvPo7pyGKYuTY48ZI2InU7l5wKie',NULL,'2026-12-15 18:38:19','2026-12-15 23:43:38',NULL,NULL,'admin',NULL),(2,'Demo Adopter','demo_adopter','adopter@pawmily.test','+628123456789',NULL,'$2y$12$DOYtNVnorY8MZH.9f.j.ve8CeXHwoB4L7f5Wpaozj9dIwcf7dz.A6',NULL,'2026-12-15 18:38:19','2026-12-15 23:43:38',NULL,'profile-photos/ITKsoyzIlT7atay49bcTzNnk6EC5Cfh8NmfA9ptM.jpg','adopter','{\"followup_reminders\": true}');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vaccination_records`
--

DROP TABLE IF EXISTS `vaccination_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vaccination_records` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `pet_id` bigint unsigned NOT NULL,
  `health_document_id` bigint unsigned DEFAULT NULL,
  `vaccine_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dose_number` tinyint unsigned NOT NULL DEFAULT '1',
  `administered_on` date NOT NULL,
  `clinic` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vet_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `next_due_on` date DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `vaccination_records_pet_id_foreign` (`pet_id`),
  KEY `vaccination_records_health_document_id_foreign` (`health_document_id`),
  CONSTRAINT `vaccination_records_health_document_id_foreign` FOREIGN KEY (`health_document_id`) REFERENCES `health_documents` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vaccination_records_pet_id_foreign` FOREIGN KEY (`pet_id`) REFERENCES `pets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vaccination_records`
--

LOCK TABLES `vaccination_records` WRITE;
/*!40000 ALTER TABLE `vaccination_records` DISABLE KEYS */;
INSERT INTO `vaccination_records` VALUES (1,1,1,'F3 (Tricat)',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:19','2026-12-15 18:38:19'),(2,2,3,'DHPPi',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(3,3,5,'DHPPi',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(4,4,7,'F3 (Tricat)',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(5,5,9,'DHPPi',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(6,6,11,'F3 (Tricat)',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(7,7,13,'DHPPi',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(8,8,15,'F3 (Tricat)',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(9,9,17,'F3 (Tricat)',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(10,10,19,'DHPPi',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(11,11,21,'F3 (Tricat)',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(12,12,23,'DHPPi',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(13,13,25,'F3 (Tricat)',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(14,14,27,'DHPPi',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(15,15,29,'F3 (Tricat)',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(16,16,31,'DHPPi',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(17,17,33,'DHPPi',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(18,18,35,'DHPPi',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(19,19,37,'DHPPi',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(20,20,39,'F3 (Tricat)',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(21,21,41,'F3 (Tricat)',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20'),(22,22,43,'F3 (Tricat)',1,'2026-10-16','Klinik Hewan Surabaya','drh. Ayu Pratama','2027-01-16','2026-12-15 18:38:20','2026-12-15 18:38:20');
/*!40000 ALTER TABLE `vaccination_records` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-16 18:16:45
