-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jul 20, 2024 at 10:31 AM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `food`
--

-- --------------------------------------------------------

--
-- Table structure for table `admins`
--

CREATE TABLE `admins` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `token` varchar(255) DEFAULT NULL,
  `photo` varchar(255) DEFAULT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `role` varchar(255) NOT NULL DEFAULT 'admin',
  `status` varchar(255) NOT NULL DEFAULT '1',
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `admins`
--

INSERT INTO `admins` (`id`, `name`, `email`, `email_verified_at`, `password`, `token`, `photo`, `phone`, `address`, `role`, `status`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'Admin', 'admin@gmail.com', NULL, '$2y$12$sCsqSW7.21DKm6kPCou/kuT2H5E1iG3Qe9in7PpkX6p9thSH/mI9W', 'bf3f58a9c661014ba1ff59cd54639ed69eb47692ecffec50052145e379036514', '1715692038.jpg', '323232322', 'Uttara Dhaka', 'admin', '1', NULL, '2024-05-12 09:05:31', '2024-05-14 08:18:03'),
(4, 'Admin1133', 'admin1@gmail.com', NULL, '$2y$12$r3hnOB3vbFpDM5KV/1NJbO7H134ZYcByYiPfh9Aye4P8Aq3tvz2V6', NULL, '1718353982.jpg', '012233', 'Uttara Dhaka', 'admin', '1', NULL, '2024-06-13 17:00:16', '2024-06-14 02:56:46');

-- --------------------------------------------------------

--
-- Table structure for table `banners`
--

CREATE TABLE `banners` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `image` varchar(255) NOT NULL,
  `url` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `banners`
--

INSERT INTO `banners` (`id`, `image`, `url`, `created_at`, `updated_at`) VALUES
(1, 'upload/banner/1800521848963538.webp', 'http://127.0.0.1:8000/44', '2024-05-30 17:24:03', '2024-05-31 04:57:06'),
(2, 'upload/banner/1800521934332371.jpg', 'http://127.0.0.1:8000/33', '2024-05-30 17:25:25', '2024-05-31 04:57:02'),
(4, 'upload/banner/1800565481145888.jpg', 'http://127.0.0.1:8000/444', '2024-05-31 04:57:34', '2024-05-31 04:57:34'),
(5, 'upload/banner/1800565499173036.jpg', 'http://127.0.0.1:8000/55', '2024-05-31 04:57:51', '2024-05-31 04:57:51');

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('spatie.permission.cache', 'a:3:{s:5:\"alias\";a:5:{s:1:\"a\";s:2:\"id\";s:1:\"b\";s:4:\"name\";s:1:\"c\";s:10:\"guard_name\";s:1:\"d\";s:10:\"group_name\";s:1:\"r\";s:5:\"roles\";}s:11:\"permissions\";a:20:{i:0;a:5:{s:1:\"a\";i:2;s:1:\"b\";s:12:\"category.all\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:8:\"Category\";s:1:\"r\";a:1:{i:0;i:4;}}i:1;a:5:{s:1:\"a\";i:4;s:1:\"b\";s:13:\"category.edit\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:8:\"Category\";s:1:\"r\";a:2:{i:0;i:3;i:1;i:4;}}i:2;a:5:{s:1:\"a\";i:5;s:1:\"b\";s:13:\"category.menu\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:8:\"Category\";s:1:\"r\";a:2:{i:0;i:3;i:1;i:4;}}i:3;a:5:{s:1:\"a\";i:6;s:1:\"b\";s:15:\"category.delete\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:8:\"Category\";s:1:\"r\";a:1:{i:0;i:4;}}i:4;a:5:{s:1:\"a\";i:7;s:1:\"b\";s:9:\"city.menu\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:4:\"City\";s:1:\"r\";a:2:{i:0;i:2;i:1;i:4;}}i:5;a:5:{s:1:\"a\";i:8;s:1:\"b\";s:8:\"city.all\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:4:\"City\";s:1:\"r\";a:2:{i:0;i:2;i:1;i:4;}}i:6;a:4:{s:1:\"a\";i:9;s:1:\"b\";s:12:\"product.menu\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:7:\"Product\";}i:7;a:4:{s:1:\"a\";i:10;s:1:\"b\";s:11:\"product.all\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:7:\"Product\";}i:8;a:4:{s:1:\"a\";i:11;s:1:\"b\";s:11:\"product.add\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:7:\"Product\";}i:9;a:4:{s:1:\"a\";i:12;s:1:\"b\";s:12:\"product.edit\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:7:\"Product\";}i:10;a:4:{s:1:\"a\";i:13;s:1:\"b\";s:14:\"product.delete\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:7:\"Product\";}i:11;a:4:{s:1:\"a\";i:14;s:1:\"b\";s:15:\"restaurant.menu\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:10:\"Restaurant\";}i:12;a:4:{s:1:\"a\";i:15;s:1:\"b\";s:18:\"pending.restaurant\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:10:\"Restaurant\";}i:13;a:4:{s:1:\"a\";i:16;s:1:\"b\";s:18:\"approve.restaurant\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:10:\"Restaurant\";}i:14;a:5:{s:1:\"a\";i:17;s:1:\"b\";s:11:\"banner.menu\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:6:\"Banner\";s:1:\"r\";a:1:{i:0;i:2;}}i:15;a:5:{s:1:\"a\";i:18;s:1:\"b\";s:10:\"banner.all\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:6:\"Banner\";s:1:\"r\";a:1:{i:0;i:2;}}i:16;a:5:{s:1:\"a\";i:19;s:1:\"b\";s:10:\"order.menu\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:5:\"Order\";s:1:\"r\";a:1:{i:0;i:2;}}i:17;a:4:{s:1:\"a\";i:20;s:1:\"b\";s:12:\"reports.menu\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:7:\"Reports\";}i:18;a:4:{s:1:\"a\";i:21;s:1:\"b\";s:11:\"review.menu\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:6:\"Review\";}i:19;a:5:{s:1:\"a\";i:22;s:1:\"b\";s:12:\"category.add\";s:1:\"c\";s:5:\"admin\";s:1:\"d\";s:8:\"Category\";s:1:\"r\";a:1:{i:0;i:3;}}}s:5:\"roles\";a:3:{i:0;a:3:{s:1:\"a\";i:4;s:1:\"b\";s:11:\"Super Admin\";s:1:\"c\";s:5:\"admin\";}i:1;a:3:{s:1:\"a\";i:3;s:1:\"b\";s:5:\"Admin\";s:1:\"c\";s:5:\"admin\";}i:2;a:3:{s:1:\"a\";i:2;s:1:\"b\";s:7:\"Manager\";s:1:\"c\";s:5:\"admin\";}}}', 1718454021);

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `category_name` varchar(255) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `category_name`, `image`, `created_at`, `updated_at`) VALUES
(1, 'The Pizza', 'upload/category/1799507542302804.webp', '2024-05-19 09:56:30', '2024-05-19 12:42:05'),
(4, 'Burger', 'upload/category/1799507600095757.webp', '2024-05-19 12:43:00', '2024-05-19 12:43:00'),
(5, 'Cake', 'upload/category/1799507614373783.webp', '2024-05-19 12:43:14', '2024-05-19 12:43:14'),
(6, 'Chicken', 'upload/category/1799507635015655.webp', '2024-05-19 12:43:33', '2024-05-19 12:43:33'),
(7, 'Cafe', 'upload/category/1799507652365580.webp', '2024-05-19 12:43:50', '2024-05-19 12:43:50'),
(8, 'Scoop Haven', 'upload/category/1799507671727552.webp', '2024-05-19 12:44:08', '2024-05-19 12:44:08');

-- --------------------------------------------------------

--
-- Table structure for table `cities`
--

CREATE TABLE `cities` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `city_name` varchar(255) NOT NULL,
  `city_slug` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cities`
--

INSERT INTO `cities` (`id`, `city_name`, `city_slug`, `created_at`, `updated_at`) VALUES
(1, 'Adabor', 'adabor', '2024-05-19 14:21:38', '2024-05-19 14:21:38'),
(2, 'Cantonment area', 'cantonment-area', '2024-05-19 14:22:13', '2024-05-19 14:22:13'),
(4, 'Uttara', 'uttara', '2024-05-19 14:42:09', '2024-05-19 14:42:09'),
(5, 'Mirpur', 'mirpur', '2024-05-19 14:42:14', '2024-05-19 14:42:14'),
(6, 'Pallabi', 'pallabi', '2024-05-19 14:42:25', '2024-05-19 14:42:25'),
(7, 'Banani', 'banani', '2024-05-19 14:42:32', '2024-05-19 14:42:32'),
(8, 'Gulshan', 'gulshan', '2024-05-19 14:42:39', '2024-05-19 14:42:39');

-- --------------------------------------------------------

--
-- Table structure for table `clients`
--

CREATE TABLE `clients` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `token` varchar(255) DEFAULT NULL,
  `photo` varchar(255) DEFAULT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `city_id` int(255) DEFAULT NULL,
  `shop_info` text DEFAULT NULL,
  `cover_photo` varchar(255) DEFAULT NULL,
  `role` varchar(255) NOT NULL DEFAULT 'client',
  `status` varchar(255) NOT NULL DEFAULT '1',
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `clients`
--

INSERT INTO `clients` (`id`, `name`, `email`, `email_verified_at`, `password`, `token`, `photo`, `phone`, `address`, `city_id`, `shop_info`, `cover_photo`, `role`, `status`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'Cream son2', 'cream@gmail.com', NULL, '$2y$12$Y1myGblPdt8E3oN4wKmIzeoRNmXNw/dFpSs51sS89T9dEL4qnhSZu', NULL, '1717075641.webp', '23232323', 'Near Model Town, Ludhiana, PUNJAB', 7, 'platform to accept orders. Create a digital menu for your Restaurant or Bar. Share with your clients and let them order via Mobile', '1716232240.webp', 'client', '1', NULL, NULL, '2024-05-31 14:01:24'),
(2, 'The Pizza', 'client@gmail.com', NULL, '$2y$12$au6dXSeKycPgwVfVqHU1QOpORRLDtNGMmG/Ttc4fWA1RwSg2FcXZC', NULL, '1717076089.jpg', '012233', 'Uttara Dhaka', 8, 'Delivering Pizza Perfection to Your Doorstep', '1717076137.webp', 'client', '1', NULL, NULL, '2024-05-30 16:19:32'),
(3, 'Cake Shop', 'cake@gmail.com', NULL, '$2y$12$loMz4DIK97oF2Dc9FRkkPevyew1yjmpEsDVIq1fCLtC8AtvWMiMHC', NULL, '1718380885.webp', '012233', 'Uttara Dhaka', 8, 'asdsadsad', NULL, 'client', '1', NULL, NULL, '2024-06-14 10:02:02'),
(4, 'Chicken Shop', 'chicken@gmail.com', NULL, '$2y$12$hMW8BQNqRIn29AUF0bQgaecE5PKI7YJfqy3ctUXaJJJaUpbimpLde', NULL, '1718381219.webp', '012233', 'Uttara Dhaka', 5, 'sadsdadsas', NULL, 'client', '1', NULL, NULL, '2024-06-14 10:06:59');

-- --------------------------------------------------------

--
-- Table structure for table `coupons`
--

CREATE TABLE `coupons` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `coupon_name` varchar(255) NOT NULL,
  `coupon_desc` text DEFAULT NULL,
  `discount` int(11) DEFAULT NULL,
  `validity` varchar(255) DEFAULT NULL,
  `client_id` varchar(255) DEFAULT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `coupons`
--

INSERT INTO `coupons` (`id`, `coupon_name`, `coupon_desc`, `discount`, `validity`, `client_id`, `status`, `created_at`, `updated_at`) VALUES
(2, 'CRAM', 'Share with your clients', 10, '2024-06-30', '1', 1, '2024-05-20 17:14:30', '2024-05-20 17:14:30'),
(3, 'CLIENT', '1platform to accept orders.', 20, '2024-07-31', '2', 1, '2024-05-30 08:05:48', '2024-05-30 08:05:48');

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `glleries`
--

CREATE TABLE `glleries` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `client_id` varchar(255) DEFAULT NULL,
  `gallery_img` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `glleries`
--

INSERT INTO `glleries` (`id`, `client_id`, `gallery_img`, `created_at`, `updated_at`) VALUES
(6, '2', 'upload/gallery/1800486590104531.webp', NULL, NULL),
(7, '2', 'upload/gallery/1800486590178166.webp', NULL, NULL),
(8, '1', 'upload/gallery/1800599281645838.webp', NULL, NULL),
(9, '1', 'upload/gallery/1800599282736010.webp', NULL, NULL),
(10, '1', 'upload/gallery/1800599282870854.webp', NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `menus`
--

CREATE TABLE `menus` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `menu_name` varchar(255) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `client_id` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `menus`
--

INSERT INTO `menus` (`id`, `menu_name`, `image`, `client_id`, `created_at`, `updated_at`) VALUES
(1, 'Vegan Pizza', 'upload/menu/1799522376256405.png', 1, '2024-05-19 16:37:52', '2024-05-19 16:37:52'),
(3, 'Garlic Bread', 'upload/menu/1799523055479292.png', 1, '2024-05-19 16:48:39', '2024-05-19 16:48:39'),
(4, 'Dips', 'upload/menu/1799523064389580.png', 1, '2024-05-19 16:48:48', '2024-05-19 16:48:48'),
(5, 'Jumbo Slice', 'upload/menu/1799523073966756.png', 1, '2024-05-19 16:48:57', '2024-05-19 16:48:57'),
(6, 'Lasagne', 'upload/menu/1799523085127577.png', 1, '2024-05-19 16:49:08', '2024-05-19 16:49:08'),
(7, 'Pastas', 'upload/menu/1799612657222923.png', 1, '2024-05-19 16:49:19', '2024-05-20 16:32:50'),
(8, 'Pasta', 'upload/menu/1800485663460450.png', 2, '2024-05-30 07:48:54', '2024-05-30 07:48:54'),
(9, 'Beverages', 'upload/menu/1800485714589662.png', 2, '2024-05-30 07:49:43', '2024-05-30 07:49:43'),
(10, 'Kebab', 'upload/menu/1800485731858299.png', 2, '2024-05-30 07:49:59', '2024-05-30 07:49:59'),
(11, 'Fruit Cake', 'upload/menu/1801853071212187.webp', 3, '2024-06-14 10:03:16', '2024-06-14 10:05:08'),
(12, 'Anniversary', 'upload/menu/1801853108954598.webp', 3, '2024-06-14 10:03:52', '2024-06-14 10:05:00'),
(13, 'Pasta', 'upload/menu/1801853351798570.webp', 4, '2024-06-14 10:07:43', '2024-06-14 10:07:43');

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2024_05_12_144235_create_admins_table', 2),
(5, '2024_05_14_185648_create_clients_table', 3),
(6, '2024_05_19_133557_create_categories_table', 4),
(7, '2024_05_19_191228_create_cities_table', 5),
(8, '2024_05_19_195534_create_cities_table', 6),
(9, '2024_05_19_213124_create_menus_table', 7),
(10, '2024_05_19_230358_create_products_table', 8),
(11, '2024_05_20_154118_create_glleries_table', 9),
(12, '2024_05_20_220559_create_coupons_table', 10),
(13, '2024_05_30_224233_create_banners_table', 11),
(14, '2024_05_31_202601_create_wishlists_table', 12),
(15, '2024_06_05_222708_create_orders_table', 13),
(16, '2024_06_05_222726_create_order_items_table', 13),
(17, '2024_06_11_082250_create_reviews_table', 14),
(18, '2024_06_12_194104_create_permission_tables', 15),
(19, '2024_06_14_130509_create_notifications_table', 16);

-- --------------------------------------------------------

--
-- Table structure for table `model_has_permissions`
--

CREATE TABLE `model_has_permissions` (
  `permission_id` bigint(20) UNSIGNED NOT NULL,
  `model_type` varchar(255) NOT NULL,
  `model_id` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `model_has_roles`
--

CREATE TABLE `model_has_roles` (
  `role_id` bigint(20) UNSIGNED NOT NULL,
  `model_type` varchar(255) NOT NULL,
  `model_id` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `model_has_roles`
--

INSERT INTO `model_has_roles` (`role_id`, `model_type`, `model_id`) VALUES
(3, 'App\\Models\\Admin', 4),
(4, 'App\\Models\\Admin', 1);

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` char(36) NOT NULL,
  `type` varchar(255) NOT NULL,
  `notifiable_type` varchar(255) NOT NULL,
  `notifiable_id` bigint(20) UNSIGNED NOT NULL,
  `data` text NOT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`id`, `type`, `notifiable_type`, `notifiable_id`, `data`, `read_at`, `created_at`, `updated_at`) VALUES
('641b3238-7d81-4104-ba12-f5e4f686e81d', 'App\\Notifications\\OrderComplete', 'App\\Models\\Admin', 1, '{\"message\":\"New Order Added in Shop\"}', '2024-06-14 07:55:59', '2024-06-14 07:55:42', '2024-06-14 07:55:59'),
('c8968771-58f2-4a11-a0a0-00f2549395d5', 'App\\Notifications\\OrderComplete', 'App\\Models\\Admin', 1, '{\"message\":\"New Order Added in Shop\"}', '2024-06-14 07:54:38', '2024-06-14 07:36:20', '2024-06-14 07:54:38'),
('cf485e49-ecbc-4d70-95b8-337840114de2', 'App\\Notifications\\OrderComplete', 'App\\Models\\Admin', 4, '{\"message\":\"New Order Added in Shop\"}', NULL, '2024-06-14 07:36:20', '2024-06-14 07:36:20'),
('d5fcff93-2ef5-4836-ab00-2a153420593f', 'App\\Notifications\\OrderComplete', 'App\\Models\\Admin', 4, '{\"message\":\"New Order Added in Shop\"}', NULL, '2024-06-14 07:55:42', '2024-06-14 07:55:42');

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `phone` varchar(255) NOT NULL,
  `address` text NOT NULL,
  `payment_type` varchar(255) DEFAULT NULL,
  `payment_method` varchar(255) DEFAULT NULL,
  `transaction_id` varchar(255) DEFAULT NULL,
  `currency` varchar(255) DEFAULT NULL,
  `amount` float NOT NULL,
  `total_amount` float NOT NULL,
  `order_number` varchar(255) DEFAULT NULL,
  `invoice_no` varchar(255) DEFAULT NULL,
  `order_date` varchar(255) DEFAULT NULL,
  `order_month` varchar(255) DEFAULT NULL,
  `order_year` varchar(255) DEFAULT NULL,
  `confirmed_date` varchar(255) DEFAULT NULL,
  `processing_date` varchar(255) DEFAULT NULL,
  `shipped_date` varchar(255) DEFAULT NULL,
  `delivered_date` varchar(255) DEFAULT NULL,
  `status` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`id`, `user_id`, `name`, `email`, `phone`, `address`, `payment_type`, `payment_method`, `transaction_id`, `currency`, `amount`, `total_amount`, `order_number`, `invoice_no`, `order_date`, `order_month`, `order_year`, `confirmed_date`, `processing_date`, `shipped_date`, `delivered_date`, `status`, `created_at`, `updated_at`) VALUES
(1, 5, 'User', 'user@gmail.com', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'Cash On Delivery', 'Cash On Delivery', NULL, 'USD', 520, 468, NULL, 'easyshop75958177', '06 June 2024', 'June', '2024', NULL, NULL, NULL, NULL, 'Pending', '2024-06-06 06:03:11', NULL),
(2, 5, 'User', 'user@gmail.com', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'Cash On Delivery', 'Cash On Delivery', NULL, 'USD', 300, 300, NULL, 'easyshop76348306', '06 June 2024', 'June', '2024', NULL, NULL, NULL, NULL, 'deliverd', '2024-06-06 06:06:29', '2024-06-06 13:43:45'),
(3, 5, 'User', 'user@gmail.com', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'Cash On Delivery', 'Cash On Delivery', NULL, 'USD', 200, 200, NULL, 'easyshop55221509', '06 June 2024', 'June', '2024', NULL, NULL, NULL, NULL, 'Pending', '2024-06-06 14:37:38', NULL),
(4, 5, 'User', 'user@gmail.com', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'Cash On Delivery', 'Cash On Delivery', NULL, 'USD', 320, 320, NULL, 'easyshop76940736', '06 June 2024', 'June', '2024', NULL, NULL, NULL, NULL, 'Pending', '2024-06-06 14:38:08', NULL),
(5, 5, 'User', 'user@gmail.com', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'Cash On Delivery', 'Cash On Delivery', NULL, 'USD', 220, 198, NULL, 'easyshop64796644', '10 June 2024', 'June', '2024', NULL, NULL, NULL, NULL, 'Pending', '2024-06-10 13:09:46', NULL),
(6, 5, 'User', 'user@gmail.com', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'Cash On Delivery', 'Cash On Delivery', NULL, 'USD', 540, 432, NULL, 'easyshop42293555', '10 June 2024', 'June', '2024', NULL, NULL, NULL, NULL, 'Pending', '2024-06-10 13:10:50', NULL),
(7, 5, 'User', 'user@gmail.com', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'card_1PQwmqGAwoXiNtjJrOnIlLS7', 'Stripe', 'txn_3PQwmsGAwoXiNtjJ1sP7YtVe', 'usd', 200, 180, '6735', 'easyshop91982336', '12 June 2024', 'June', '2024', NULL, NULL, NULL, NULL, 'Pending', '2024-06-12 13:24:46', NULL),
(8, 5, 'User', 'user@gmail.com', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'card_1PQwqCGAwoXiNtjJ27bnf38d', 'Stripe', 'txn_3PQwqEGAwoXiNtjJ1OKse7ol', 'usd', 420, 420, '6735', 'easyshop19512622', '12 June 2024', 'June', '2024', NULL, NULL, NULL, NULL, 'Pending', '2024-06-12 13:28:12', NULL),
(9, 5, 'User', 'user@gmail.com', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'Cash On Delivery', 'Cash On Delivery', NULL, 'USD', 100, 100, NULL, 'easyshop69083141', '14 June 2024', 'June', '2024', NULL, NULL, NULL, NULL, 'Pending', '2024-06-14 07:33:52', NULL),
(10, 5, 'User', 'user@gmail.com', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'Cash On Delivery', 'Cash On Delivery', NULL, 'USD', 100, 100, NULL, 'easyshop12358055', '14 June 2024', 'June', '2024', NULL, NULL, NULL, NULL, 'Pending', '2024-06-14 07:36:19', NULL),
(11, 5, 'User', 'user@gmail.com', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'Cash On Delivery', 'Cash On Delivery', NULL, 'USD', 100, 100, NULL, 'easyshop82778762', '14 June 2024', 'June', '2024', NULL, NULL, NULL, NULL, 'Pending', '2024-06-14 07:55:42', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `order_id` bigint(20) UNSIGNED NOT NULL,
  `product_id` bigint(20) UNSIGNED NOT NULL,
  `client_id` varchar(255) DEFAULT NULL,
  `qty` varchar(255) NOT NULL,
  `price` float NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`id`, `order_id`, `product_id`, `client_id`, `qty`, `price`, `created_at`, `updated_at`) VALUES
(1, 1, 7, '1', '2', 100, '2024-06-06 06:03:11', NULL),
(2, 1, 6, '1', '1', 120, '2024-06-06 06:03:11', NULL),
(3, 1, 4, '1', '2', 100, '2024-06-06 06:03:11', NULL),
(4, 2, 7, '1', '1', 100, '2024-06-06 06:06:29', NULL),
(5, 2, 4, '1', '1', 100, '2024-06-06 06:06:29', NULL),
(6, 2, 10, '2', '1', 100, '2024-06-06 06:06:29', NULL),
(7, 3, 7, '1', '1', 100, '2024-06-06 14:37:38', NULL),
(8, 3, 4, '1', '1', 100, '2024-06-06 14:37:38', NULL),
(9, 4, 10, '2', '1', 100, '2024-06-06 14:38:08', NULL),
(10, 4, 11, '2', '1', 220, '2024-06-06 14:38:08', NULL),
(11, 5, 1, '1', '1', 100, '2024-06-10 13:09:46', NULL),
(12, 5, 6, '1', '1', 120, '2024-06-10 13:09:46', NULL),
(13, 6, 11, '2', '2', 220, '2024-06-10 13:10:51', NULL),
(14, 6, 10, '2', '1', 100, '2024-06-10 13:10:51', NULL),
(15, 7, 1, '1', '1', 100, '2024-06-12 13:24:46', NULL),
(16, 7, 4, '1', '1', 100, '2024-06-12 13:24:46', NULL),
(17, 8, 10, '2', '2', 100, '2024-06-12 13:28:12', NULL),
(18, 8, 11, '2', '1', 220, '2024-06-12 13:28:12', NULL),
(19, 9, 1, '1', '1', 100, '2024-06-14 07:33:52', NULL),
(20, 10, 1, '1', '1', 100, '2024-06-14 07:36:19', NULL),
(21, 11, 4, '1', '1', 100, '2024-06-14 07:55:42', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `permissions`
--

CREATE TABLE `permissions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `guard_name` varchar(255) NOT NULL,
  `group_name` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `permissions`
--

INSERT INTO `permissions` (`id`, `name`, `guard_name`, `group_name`, `created_at`, `updated_at`) VALUES
(2, 'category.all', 'admin', 'Category', '2024-06-12 15:07:36', '2024-06-12 15:07:36'),
(4, 'category.edit', 'admin', 'Category', '2024-06-12 16:41:40', '2024-06-12 16:41:40'),
(5, 'category.menu', 'admin', 'Category', '2024-06-13 03:08:35', '2024-06-13 03:08:35'),
(6, 'category.delete', 'admin', 'Category', '2024-06-13 03:08:47', '2024-06-13 03:08:47'),
(7, 'city.menu', 'admin', 'City', '2024-06-13 03:09:18', '2024-06-13 03:09:18'),
(8, 'city.all', 'admin', 'City', '2024-06-13 03:09:26', '2024-06-13 03:09:26'),
(9, 'product.menu', 'admin', 'Product', '2024-06-13 03:09:33', '2024-06-13 03:09:33'),
(10, 'product.all', 'admin', 'Product', '2024-06-13 03:09:40', '2024-06-13 03:09:40'),
(11, 'product.add', 'admin', 'Product', '2024-06-13 03:09:48', '2024-06-13 03:09:48'),
(12, 'product.edit', 'admin', 'Product', '2024-06-13 03:09:54', '2024-06-13 03:09:54'),
(13, 'product.delete', 'admin', 'Product', '2024-06-13 03:10:01', '2024-06-13 03:10:01'),
(14, 'restaurant.menu', 'admin', 'Restaurant', '2024-06-13 03:10:09', '2024-06-13 03:10:09'),
(15, 'pending.restaurant', 'admin', 'Restaurant', '2024-06-13 03:10:17', '2024-06-13 03:10:17'),
(16, 'approve.restaurant', 'admin', 'Restaurant', '2024-06-13 03:10:23', '2024-06-13 03:10:23'),
(17, 'banner.menu', 'admin', 'Banner', '2024-06-13 03:10:31', '2024-06-13 03:10:31'),
(18, 'banner.all', 'admin', 'Banner', '2024-06-13 03:10:37', '2024-06-13 03:10:37'),
(19, 'order.menu', 'admin', 'Order', '2024-06-13 03:10:44', '2024-06-13 03:10:44'),
(20, 'reports.menu', 'admin', 'Reports', '2024-06-13 03:10:51', '2024-06-13 03:10:51'),
(21, 'review.menu', 'admin', 'Review', '2024-06-13 03:10:59', '2024-06-13 03:10:59'),
(22, 'category.add', 'admin', 'Category', '2024-06-14 05:56:15', '2024-06-14 05:56:15');

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) DEFAULT NULL,
  `category_id` int(11) NOT NULL,
  `city_id` int(11) NOT NULL,
  `menu_id` int(11) NOT NULL,
  `code` varchar(255) DEFAULT NULL,
  `qty` varchar(255) DEFAULT NULL,
  `size` varchar(255) DEFAULT NULL,
  `price` varchar(255) DEFAULT NULL,
  `discount_price` varchar(255) DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `client_id` varchar(255) DEFAULT NULL,
  `most_populer` varchar(255) DEFAULT NULL,
  `best_seller` varchar(255) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `name`, `slug`, `category_id`, `city_id`, `menu_id`, `code`, `qty`, `size`, `price`, `discount_price`, `image`, `client_id`, `most_populer`, `best_seller`, `status`, `created_at`, `updated_at`) VALUES
(1, 'Jackfruit And Herbs Roasted Potatoes', 'jackfruit-and-herbs-roasted-potatoes', 1, 8, 1, 'PC001', '51', '50', '120', '100', 'upload/product/1799580803340356.webp', '1', NULL, '1', '1', '2024-05-20 08:06:32', '2024-05-20 09:32:22'),
(3, 'Mughlai Masti Mac N Cheese Pasta', 'mughlai-masti-mac-n-cheese-pasta', 4, 7, 7, 'PC003', '40', NULL, '200', NULL, 'upload/product/1799581071979789.webp', '1', '1', NULL, '1', '2024-05-20 08:10:48', '2024-05-20 09:32:19'),
(4, 'Grilled Mushroom And Olive', 'grilled-mushroom-and-olive', 1, 7, 1, 'PC004', '51', '120', '120', '100', 'upload/product/1799586377652493.webp', '1', '1', NULL, '1', '2024-05-20 09:35:29', '2024-05-20 09:35:29'),
(5, 'Naples - Margherita Pizza', 'naples---margherita-pizza', 1, 7, 1, 'PC005', '40', '120', '250', '120', 'upload/product/1799586442924204.webp', '1', NULL, NULL, '1', '2024-05-20 09:36:10', '2024-05-20 09:36:10'),
(6, 'Mix Vegetable With Vegan', 'mix-vegetable-with-vegan', 1, 7, 1, 'PC006', '511', '23', '120', NULL, 'upload/product/1799586483848536.webp', '1', NULL, NULL, '1', '2024-05-20 09:36:49', '2024-05-20 09:36:49'),
(7, 'Garlic Herbs', 'garlic-herbs', 1, 7, 4, 'PC007', '101', '20', '120', '100', 'upload/product/1799586523664746.webp', '1', NULL, '1', '1', '2024-05-31 12:57:30', '2024-05-31 12:57:30'),
(8, 'Cheese Dip', 'cheese-dip', 1, 7, 4, 'PC008', '511', '23', '120', '100', 'upload/product/1799586559410378.webp', '1', NULL, NULL, '1', '2024-05-20 09:38:01', '2024-05-20 09:38:01'),
(9, 'Meatburst Mac N Cheese Pasta', 'meatburst-mac-n-cheese-pasta', 1, 7, 7, 'PC009', '51', NULL, '500', '450', 'upload/product/1799586597057336.webp', '1', '1', '1', '1', '2024-05-31 12:57:06', '2024-05-31 12:57:06'),
(10, 'Bihari Kabab', 'bihari-kabab', 6, 8, 10, 'PC010', '51', '120', '120', '100', 'upload/product/1800486193816548.webp', '2', NULL, '1', '1', '2024-05-30 07:57:20', '2024-05-30 16:18:22'),
(11, 'Fettuccine Pasta', 'fettuccine-pasta', 7, 7, 8, 'PC011', '511', '23', '250', '220', 'upload/product/1800486248529476.webp', '2', '1', NULL, '1', '2024-05-30 07:58:12', '2024-05-30 15:32:01'),
(13, 'CS - 03', 'cs---03', 7, 8, 12, 'PC012', '511', '120', '120', '110', 'upload/product/1801853230573826.webp', '3', NULL, '1', '1', '2024-06-14 10:05:48', '2024-06-14 10:05:48'),
(14, 'Fettuccine Pasta', 'fettuccine-pasta', 6, 8, 13, 'PC013', '51', '120', '120', '99', 'upload/product/1801853393738003.webp', '4', '1', '1', '1', '2024-06-14 10:08:23', '2024-06-14 10:08:23');

-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `client_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `comment` text DEFAULT NULL,
  `rating` varchar(255) DEFAULT NULL,
  `status` varchar(255) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `reviews`
--

INSERT INTO `reviews` (`id`, `client_id`, `user_id`, `comment`, `rating`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 5, 'Contrary to popular belief, Lorem Ipsum is not simply random', '1', '1', '2024-06-11 04:21:02', NULL),
(2, 1, 5, 't Hampden-Sydney College in Virginia, looked up one of the more obscure Latin words, consectetur,', '4', '1', '2024-06-11 04:22:37', NULL),
(3, 1, 5, 't Hampden-Sydney College in Virginia, looked up one of the more obscure Latin words,', '4', '1', '2024-06-11 11:29:16', NULL),
(4, 2, 5, 't Hampden-Sydney College in Virginia, looked up one of the more obscure Latin words,', '5', '0', '2024-06-11 11:30:09', '2024-06-11 12:32:48'),
(5, 2, 5, 'College in Virginia, looked up one of the more obscure Latin words,', '4', '1', '2024-06-11 11:39:39', '2024-06-11 12:32:58'),
(6, 1, 5, 'mpden-Sydney College in Virginia, looked up one of the more obscure Latin words, co', '5', '1', '2024-06-11 15:36:01', '2024-06-11 15:36:24');

-- --------------------------------------------------------

--
-- Table structure for table `roles`
--

CREATE TABLE `roles` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `guard_name` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `roles`
--

INSERT INTO `roles` (`id`, `name`, `guard_name`, `created_at`, `updated_at`) VALUES
(2, 'Manager', 'admin', '2024-06-13 03:23:47', '2024-06-13 03:23:47'),
(3, 'Admin', 'admin', '2024-06-13 03:44:23', '2024-06-13 03:44:23'),
(4, 'Super Admin', 'admin', '2024-06-13 03:44:30', '2024-06-13 03:44:30');

-- --------------------------------------------------------

--
-- Table structure for table `role_has_permissions`
--

CREATE TABLE `role_has_permissions` (
  `permission_id` bigint(20) UNSIGNED NOT NULL,
  `role_id` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `role_has_permissions`
--

INSERT INTO `role_has_permissions` (`permission_id`, `role_id`) VALUES
(2, 4),
(4, 3),
(4, 4),
(5, 3),
(5, 4),
(6, 4),
(7, 2),
(7, 4),
(8, 2),
(8, 4),
(17, 2),
(18, 2),
(19, 2),
(22, 3);

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('xSEjiOkJbatCQrOtr4diTWeZgCFbKQC5vwXQltU0', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36', 'YTo0OntzOjY6Il90b2tlbiI7czo0MDoiWW1vUFZrdG43SW5RcG5wM2t3aFRFY1A5U2ZXQlN3U2xWYWd1bkFRdCI7czo0OiJjYXJ0IjthOjA6e31zOjY6Il9mbGFzaCI7YToyOntzOjM6Im5ldyI7YTowOnt9czozOiJvbGQiO2E6MDp7fX1zOjk6Il9wcmV2aW91cyI7YToxOntzOjM6InVybCI7czo0MjoiaHR0cDovLzEyNy4wLjAuMTo4MDAwL3Jlc3RhdXJhbnQvZGV0YWlscy8xIjt9fQ==', 1721405510);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `photo` varchar(255) DEFAULT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `role` varchar(255) NOT NULL DEFAULT 'user',
  `status` varchar(255) NOT NULL DEFAULT '1',
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `email_verified_at`, `password`, `photo`, `phone`, `address`, `role`, `status`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'test', 'test@gmail.com', NULL, '$2y$12$OapSr.NqFtGoz0ZZldbIYOQiMqFJ62z/ufONXSEcTkO0ya0iAIkGG', NULL, NULL, NULL, 'user', '1', NULL, '2024-05-09 15:55:47', '2024-05-09 15:55:47'),
(2, 'Khan', 'khan@gmail.com', '2024-05-12 04:54:44', '$2y$12$JOrHz/z7vE61pYs8qBnnVu42UvTscaPYXXAvMwaFrRsgODa3RTNqG', NULL, NULL, NULL, 'user', '1', 'cjj41Mc8mZskKLpgixGTfgHuMzCOjFVkv2KhUGNDwJfiiz7DQJ0z6c019TW0', '2024-05-12 04:52:56', '2024-05-12 05:02:51'),
(3, 'Test User', 'test@example.com', '2024-05-12 09:05:32', '$2y$12$UtdmS7humhF6FMb8MdFbtupdYLKanw1X34LCUHfLwtm6SzbxEu5Eq', NULL, NULL, NULL, 'user', '1', '6Lo59QsBCF', '2024-05-12 09:05:32', '2024-05-12 09:05:32'),
(5, 'User', 'user@gmail.com', NULL, '$2y$12$VIwqQbJjbzrnNyqn23.gt.FmCa0X/RSlXimawsfd/x.U6RMCVZ0vC', '1716070801.jpg', '012233', 'Pritm Nagar, Model Town, Ludhiana, Punjab 141002,', 'user', '1', NULL, '2024-05-18 07:43:39', '2024-06-05 14:06:32');

-- --------------------------------------------------------

--
-- Table structure for table `wishlists`
--

CREATE TABLE `wishlists` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `client_id` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `wishlists`
--

INSERT INTO `wishlists` (`id`, `user_id`, `client_id`, `created_at`, `updated_at`) VALUES
(5, 5, 1, '2024-06-04 15:26:43', NULL);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admins`
--
ALTER TABLE `admins`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `admins_email_unique` (`email`);

--
-- Indexes for table `banners`
--
ALTER TABLE `banners`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `cities`
--
ALTER TABLE `cities`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `clients`
--
ALTER TABLE `clients`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `clients_email_unique` (`email`);

--
-- Indexes for table `coupons`
--
ALTER TABLE `coupons`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indexes for table `glleries`
--
ALTER TABLE `glleries`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `menus`
--
ALTER TABLE `menus`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `model_has_permissions`
--
ALTER TABLE `model_has_permissions`
  ADD PRIMARY KEY (`permission_id`,`model_id`,`model_type`),
  ADD KEY `model_has_permissions_model_id_model_type_index` (`model_id`,`model_type`);

--
-- Indexes for table `model_has_roles`
--
ALTER TABLE `model_has_roles`
  ADD PRIMARY KEY (`role_id`,`model_id`,`model_type`),
  ADD KEY `model_has_roles_model_id_model_type_index` (`model_id`,`model_type`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `notifications_notifiable_type_notifiable_id_index` (`notifiable_type`,`notifiable_id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_items_order_id_foreign` (`order_id`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `permissions`
--
ALTER TABLE `permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `permissions_name_guard_name_unique` (`name`,`guard_name`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`id`),
  ADD KEY `reviews_client_id_foreign` (`client_id`),
  ADD KEY `reviews_user_id_foreign` (`user_id`);

--
-- Indexes for table `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `roles_name_guard_name_unique` (`name`,`guard_name`);

--
-- Indexes for table `role_has_permissions`
--
ALTER TABLE `role_has_permissions`
  ADD PRIMARY KEY (`permission_id`,`role_id`),
  ADD KEY `role_has_permissions_role_id_foreign` (`role_id`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`);

--
-- Indexes for table `wishlists`
--
ALTER TABLE `wishlists`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admins`
--
ALTER TABLE `admins`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `banners`
--
ALTER TABLE `banners`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `cities`
--
ALTER TABLE `cities`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `clients`
--
ALTER TABLE `clients`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `coupons`
--
ALTER TABLE `coupons`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `glleries`
--
ALTER TABLE `glleries`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `menus`
--
ALTER TABLE `menus`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- AUTO_INCREMENT for table `permissions`
--
ALTER TABLE `permissions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=23;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `roles`
--
ALTER TABLE `roles`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `wishlists`
--
ALTER TABLE `wishlists`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `model_has_permissions`
--
ALTER TABLE `model_has_permissions`
  ADD CONSTRAINT `model_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `model_has_roles`
--
ALTER TABLE `model_has_roles`
  ADD CONSTRAINT `model_has_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `reviews_client_id_foreign` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `reviews_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `role_has_permissions`
--
ALTER TABLE `role_has_permissions`
  ADD CONSTRAINT `role_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `role_has_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
