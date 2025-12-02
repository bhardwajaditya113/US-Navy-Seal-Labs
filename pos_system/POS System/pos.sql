-- phpMyAdmin SQL Dump
-- version 5.1.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jan 21, 2023 at 11:42 PM
-- Server version: 10.4.22-MariaDB
-- PHP Version: 8.1.2

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `pos`
--

-- --------------------------------------------------------

--
-- Table structure for table `advance_salaries`
--

CREATE TABLE IF NOT EXISTS `advance_salaries` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `employee_id` int(11) NOT NULL,
  `month` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `year` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `advance_salary` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `advance_salaries`
--

INSERT INTO `advance_salaries` (`id`, `employee_id`, `month`, `year`, `advance_salary`, `created_at`, `updated_at`) VALUES
(1, 1, 'January', '2023', '3000', '2022-12-26 14:57:18', '2022-12-26 14:57:18'),
(2, 8, 'January', '2023', '5000', '2022-12-26 14:09:06', NULL),
(3, 7, 'January', '2023', '10000', '2022-12-26 14:09:26', NULL),
(4, 5, 'January', '2023', '15000', '2022-12-26 14:09:42', NULL),
(5, 4, 'January', '2022', NULL, '2022-12-26 15:53:09', NULL),
(6, 3, 'January', '2023', NULL, '2022-12-26 15:53:24', NULL),
(7, 6, 'January', '2023', NULL, '2022-12-26 15:54:04', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `attendences`
--

CREATE TABLE IF NOT EXISTS `attendences` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `employee_id` int(11) NOT NULL,
  `date` date NOT NULL,
  `attend_status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=64 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `attendences`
--

INSERT INTO `attendences` (`id`, `employee_id`, `date`, `attend_status`, `created_at`, `updated_at`) VALUES
(8, 1, '2022-12-26', 'present', '2022-12-27 15:45:55', '2022-12-27 15:45:55'),
(9, 3, '2022-12-26', 'present', '2022-12-27 15:45:55', '2022-12-27 15:45:55'),
(10, 4, '2022-12-26', 'Leave', '2022-12-27 15:45:55', '2022-12-27 15:45:55'),
(11, 5, '2022-12-26', 'Leave', '2022-12-27 15:45:55', '2022-12-27 15:45:55'),
(12, 6, '2022-12-26', 'Absent', '2022-12-27 15:45:55', '2022-12-27 15:45:55'),
(13, 7, '2022-12-26', 'Absent', '2022-12-27 15:45:55', '2022-12-27 15:45:55'),
(14, 8, '2022-12-26', 'present', '2022-12-27 15:45:55', '2022-12-27 15:45:55'),
(43, 1, '2022-12-27', 'present', '2022-12-27 16:31:54', '2022-12-27 16:31:54'),
(44, 3, '2022-12-27', 'present', '2022-12-27 16:31:54', '2022-12-27 16:31:54'),
(45, 4, '2022-12-27', 'Absent', '2022-12-27 16:31:54', '2022-12-27 16:31:54'),
(46, 5, '2022-12-27', 'Leave', '2022-12-27 16:31:54', '2022-12-27 16:31:54'),
(47, 6, '2022-12-27', 'present', '2022-12-27 16:31:54', '2022-12-27 16:31:54'),
(48, 7, '2022-12-27', 'present', '2022-12-27 16:31:55', '2022-12-27 16:31:55'),
(49, 8, '2022-12-27', 'Absent', '2022-12-27 16:31:55', '2022-12-27 16:31:55'),
(57, 1, '2022-12-28', 'present', '2022-12-27 16:33:02', '2022-12-27 16:33:02'),
(58, 3, '2022-12-28', 'present', '2022-12-27 16:33:02', '2022-12-27 16:33:02'),
(59, 4, '2022-12-28', 'present', '2022-12-27 16:33:03', '2022-12-27 16:33:03'),
(60, 5, '2022-12-28', 'present', '2022-12-27 16:33:03', '2022-12-27 16:33:03'),
(61, 6, '2022-12-28', 'present', '2022-12-27 16:33:03', '2022-12-27 16:33:03'),
(62, 7, '2022-12-28', 'present', '2022-12-27 16:33:03', '2022-12-27 16:33:03'),
(63, 8, '2022-12-28', 'present', '2022-12-27 16:33:03', '2022-12-27 16:33:03');

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE IF NOT EXISTS `categories` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `category_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `category_name`, `created_at`, `updated_at`) VALUES
(2, 'Fruits & Vegetables', '2022-12-28 14:09:20', NULL),
(3, 'Meat & Fish', '2022-12-28 14:09:29', NULL),
(4, 'Cooking', '2022-12-28 14:09:38', NULL),
(5, 'Dairy & Eggs', '2022-12-28 14:09:45', NULL),
(6, 'Breakfast', '2022-12-28 14:09:52', NULL),
(7, 'Snacks', '2022-12-28 14:09:58', NULL),
(8, 'Beverages', '2022-12-28 14:10:05', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `customers`
--

CREATE TABLE IF NOT EXISTS `customers` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `shopname` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `image` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_holder` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `account_number` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bank_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bank_branch` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `customers`
--

INSERT INTO `customers` (`id`, `name`, `email`, `phone`, `address`, `shopname`, `image`, `account_holder`, `account_number`, `bank_name`, `bank_branch`, `city`, `created_at`, `updated_at`) VALUES
(1, 'Kamal', 'kamal@gmail.com', '34343434', 'India', 'Daraz', 'upload/customer/1752489112514854.png', 'Kamal Hasan', '32432432432423', 'UCB', 'Dhili', 'Dhili', '2022-12-17 13:04:16', NULL),
(3, 'George B. Westerfield', 'GeorgeBWesterfield@armyspy.com', '856-764-4897', '4886 Valley Street Riverside Burlington, NJ 08075', 'Larry\'s Markets', 'upload/customer/1753303126593151.png', 'George B. Westerfield', '4916 1957 2796 7831', 'Brack', 'Sagittarius', 'Sagittarius', '2022-12-26 12:42:40', NULL),
(4, 'Harry G. Clore', 'HarryGClore@teleworm.us', '504-663-3866', '4417 Big Indian New Orleans, LA 70112', 'Steak', 'upload/customer/1753303224208732.webp', 'Harry G. Clore', '5548 4235 2723 3888', 'UCB', 'Pisces', 'Pisces', '2022-12-26 12:44:13', NULL),
(5, 'Randy J. Rojas', 'RandyJRojas@teleworm.us', '915-240-5960', '4306 Ward Road El Paso, TX 79906', 'Veramons', 'upload/customer/1753303342366146.jpg', 'Randy J. Rojas', '4929 2346 6470 7846', 'Sonali', 'Pisces', 'Pisces', '2022-12-26 12:46:06', NULL),
(6, 'Larry J. Edwards', 'LarryJEdwards@armyspy.com', '509-438-4341', '4154 Goodwin Avenue Kennewick, WA 99336', 'Sew-Fro Fabrics', 'upload/customer/1753303427594243.webp', 'Larry J. Edwards', '5578 9178 5227 7611', 'CityBank', 'Leo', 'Leo', '2022-12-26 12:47:27', NULL),
(7, 'James S. Williams', 'JamesSWilliams@armyspy.com', '917-408-5228', '1485 Bicetown Road New York, NY 10011', 'Formula Gray', 'upload/customer/1753303498160701.png', 'James S. Williams', '5375 7476 6644 2480', 'CityBank', 'Aquarius', 'Aquarius', '2022-12-26 12:48:35', NULL),
(8, 'Herbert M. Varner', 'HerbertMVarner@teleworm.us', '312-596-2237', '4602 Patterson Fork Road Chicago, IL 60606', 'Datacorp', 'upload/customer/1753303579638180.png', 'Herbert', '5389 8547 6764 4271', 'UCB', 'Pisces', 'Pisces', '2022-12-26 12:49:52', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `employees`
--

CREATE TABLE IF NOT EXISTS `employees` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `experience` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `image` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `salary` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vacation` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `employees`
--

INSERT INTO `employees` (`id`, `name`, `email`, `phone`, `address`, `experience`, `image`, `salary`, `vacation`, `city`, `created_at`, `updated_at`) VALUES
(1, 'Hasan', 'hasan@gmail.com', '2323232', 'Bangaldesh', '3 Year', 'upload/employee/1752226346902969.jpg', '30000', '2', 'Dhaka', '2022-12-14 15:27:43', NULL),
(3, 'Vernon R. Baran', 'VernonRBaran@dayrep.com', '612-300-2910', '1613 Lodgeville Road Minneapolis, MN 55402', '3 Year', 'upload/employee/1753302650496213.webp', '50000', '4', 'Virgo', '2022-12-26 12:35:07', NULL),
(4, 'Willie T. Stark', 'WillieTStark@teleworm.us', '615-361-9115', '4950 Frum Street Nashville, TN 37217', '4 Year', 'upload/employee/1753302722242602.jpg', '40000', '0', 'Capricorn', '2022-12-26 12:36:15', NULL),
(5, 'Don E. Woodall', 'DonEWoodall@jourrapide.com', '608-380-1993', '79 Lauren Drive Madison, WI 53718', '3 Year', 'upload/employee/1753302784937785.png', '30000', '3', 'Pisces', '2022-12-26 12:37:15', NULL),
(6, 'Octavio N. Tanner', 'OctavioNTanner@dayrep.com', '503-897-7974', '1906 Seneca Drive Mill City, OR 97360', '4 Year', 'upload/employee/1753302850413552.webp', '20000', '4', 'Scorpio', '2022-12-26 12:38:17', NULL),
(7, 'Steven C. Richardson', 'StevenCRichardson@dayrep.com', '410-393-0154', '4933 Columbia Boulevard Baltimore, MD 21202', '2 Year', 'upload/employee/1753302909470710.jpg', '50000', '2', 'Pisces', '2022-12-26 12:39:13', NULL),
(8, 'Franklin M. Martin', 'FranklinMMartin@jourrapide.com', '727-581-0697', '2896 Maryland Avenue Largo, FL 34640', '2 Year', 'upload/employee/1753302982215084.jpg', '20000', '2', 'Virgo', '2022-12-26 12:40:23', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `expenses`
--

CREATE TABLE IF NOT EXISTS `expenses` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `details` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `month` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `year` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `date` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `expenses`
--

INSERT INTO `expenses` (`id`, `details`, `amount`, `month`, `year`, `date`, `created_at`, `updated_at`) VALUES
(1, 'Office Rent333', '2000', 'January', '2023', '10-01-2023', '2023-01-10 15:30:03', '2023-01-10 15:30:03'),
(2, 'Table Purchase', '3000', 'January', '2023', '10-01-2023', '2023-01-10 14:50:59', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE IF NOT EXISTS `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE IF NOT EXISTS `migrations` (
  `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '2014_10_12_000000_create_users_table', 1),
(2, '2014_10_12_100000_create_password_resets_table', 1),
(3, '2019_08_19_000000_create_failed_jobs_table', 1),
(4, '2019_12_14_000001_create_personal_access_tokens_table', 1),
(5, '2022_12_13_182617_create_employees_table', 2),
(6, '2022_12_17_182536_create_customers_table', 3),
(7, '2022_12_17_194403_create_suppliers_table', 4),
(8, '2022_12_26_191650_create_advance_salaries_table', 5),
(9, '2022_12_26_211608_create_pay_salaries_table', 6),
(10, '2022_12_27_201127_create_attendences_table', 7),
(11, '2022_12_28_193524_create_categories_table', 8),
(12, '2022_12_28_204312_create_products_table', 9),
(13, '2023_01_10_202141_create_expenses_table', 10),
(14, '2023_01_12_210851_create_orders_table', 11),
(15, '2023_01_12_211315_create_orderdetails_table', 11),
(16, '2023_01_17_192944_create_permission_tables', 12);

-- --------------------------------------------------------

--
-- Table structure for table `model_has_permissions`
--

CREATE TABLE IF NOT EXISTS `model_has_permissions` (
  `permission_id` bigint(20) UNSIGNED NOT NULL,
  `model_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint(20) UNSIGNED NOT NULL,
  PRIMARY KEY (`permission_id`,`model_id`,`model_type`),
  KEY `model_has_permissions_model_id_model_type_index` (`model_id`,`model_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `model_has_roles`
--

CREATE TABLE IF NOT EXISTS `model_has_roles` (
  `role_id` bigint(20) UNSIGNED NOT NULL,
  `model_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint(20) UNSIGNED NOT NULL,
  PRIMARY KEY (`role_id`,`model_id`,`model_type`),
  KEY `model_has_roles_model_id_model_type_index` (`model_id`,`model_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `model_has_roles`
--

INSERT INTO `model_has_roles` (`role_id`, `model_type`, `model_id`) VALUES
(1, 'App\\Models\\User', 1),
(3, 'App\\Models\\User', 2),
(4, 'App\\Models\\User', 5);

-- --------------------------------------------------------

--
-- Table structure for table `orderdetails`
--

CREATE TABLE IF NOT EXISTS `orderdetails` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `unitcost` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `total` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `orderdetails`
--

INSERT INTO `orderdetails` (`id`, `order_id`, `product_id`, `quantity`, `unitcost`, `total`, `created_at`, `updated_at`) VALUES
(5, 3, 14, '3', '300', '1089', NULL, NULL),
(6, 3, 9, '2', '120', '290.4', NULL, NULL),
(7, 4, 14, '3', '300', '1089', NULL, NULL),
(8, 4, 10, '1', '600', '726', NULL, NULL),
(9, 4, 3, '1', '300', '363', NULL, NULL),
(10, 5, 17, '5', '60', '363', NULL, NULL),
(11, 6, 16, '4', '70', '338.8', NULL, NULL),
(12, 7, 17, '2', '60', '145.2', NULL, NULL),
(13, 7, 15, '1', '30', '36.3', NULL, NULL),
(14, 8, 17, '4', '60', '290.4', NULL, NULL),
(15, 8, 16, '2', '70', '169.4', NULL, NULL),
(16, 9, 17, '4', '60', '290.4', NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE IF NOT EXISTS `orders` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `customer_id` int(11) NOT NULL,
  `order_date` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `order_status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_products` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sub_total` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vat` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `invoice_no` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `total` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `payment_status` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pay` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `due` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`id`, `customer_id`, `order_date`, `order_status`, `total_products`, `sub_total`, `vat`, `invoice_no`, `total`, `payment_status`, `pay`, `due`, `created_at`, `updated_at`) VALUES
(3, 1, '12-January-2023', 'pending', '5', '1,140.00', '239.40', 'EPOS31078066', '1,379.40', 'HandCash', '1300', '79', '2023-01-12 15:56:55', NULL),
(4, 5, '12-January-2023', 'complete', '5', '1,800.00', '378.00', 'EPOS47504519', '2,178.00', 'Cheque', '2000', '178', '2023-01-12 15:58:42', '2023-01-13 12:35:23'),
(5, 4, '13-January-2023', 'complete', '5', '300.00', '63.00', 'EPOS48983068', '363.00', 'HandCash', '363', '0', '2023-01-13 13:02:58', '2023-01-13 13:11:12'),
(6, 7, '13-January-2023', 'complete', '4', '280.00', '58.80', 'EPOS94329552', '338.80', 'HandCash', '338', '0', '2023-01-13 13:12:34', '2023-01-13 13:12:50'),
(7, 7, '21-January-2023', 'pending', '3', '150.00', '31.50', 'EPOS93491719', '181.50', 'HandCash', '170', '11.5', '2023-01-21 14:51:54', NULL),
(8, 1, '21-January-2023', 'pending', '6', '380.00', '79.80', 'EPOS15585699', '459.80', 'HandCash', '450', '9.8', '2023-01-21 14:53:25', NULL),
(9, 4, '21-January-2023', 'pending', '4', '240.00', '50.40', 'EPOS33770727', '290.40', 'HandCash', '200', '90.4', '2023-01-21 15:11:21', '2023-01-21 16:12:25');

-- --------------------------------------------------------

--
-- Table structure for table `password_resets`
--

CREATE TABLE IF NOT EXISTS `password_resets` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  KEY `password_resets_email_index` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `pay_salaries`
--

CREATE TABLE IF NOT EXISTS `pay_salaries` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `employee_id` int(11) NOT NULL,
  `salary_month` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `paid_amount` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `advance_salary` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `due_salary` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `pay_salaries`
--

INSERT INTO `pay_salaries` (`id`, `employee_id`, `salary_month`, `paid_amount`, `advance_salary`, `due_salary`, `created_at`, `updated_at`) VALUES
(1, 8, 'November', '20000', '5000', '15000', '2022-12-26 16:46:55', NULL),
(2, 7, 'November', '50000', '10000', '40000', '2022-12-26 16:47:25', NULL),
(3, 6, 'November', '20000', NULL, '20000', '2022-12-26 16:47:37', NULL),
(4, 5, 'November', '30000', '15000', '15000', '2022-12-26 16:47:45', NULL),
(5, 4, 'November', '40000', NULL, '40000', '2022-12-26 16:48:04', NULL),
(6, 3, 'November', '50000', NULL, '50000', '2022-12-26 16:48:10', NULL),
(7, 1, 'November', '30000', '3000', '27000', '2022-12-26 16:48:16', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `permissions`
--

CREATE TABLE IF NOT EXISTS `permissions` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `group_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `permissions_name_guard_name_unique` (`name`,`guard_name`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `permissions`
--

INSERT INTO `permissions` (`id`, `name`, `guard_name`, `group_name`, `created_at`, `updated_at`) VALUES
(1, 'pos.menu', 'web', 'pos', '2023-01-17 14:48:42', '2023-01-17 14:48:42'),
(2, 'employee.menu', 'web', 'employee', '2023-01-17 14:49:01', '2023-01-17 14:49:01'),
(3, 'employee.all', 'web', 'employee', '2023-01-17 14:49:14', '2023-01-17 14:49:14'),
(4, 'employee.add', 'web', 'employee', '2023-01-17 14:49:26', '2023-01-17 14:49:26'),
(5, 'employee.edit', 'web', 'employee', '2023-01-17 14:49:36', '2023-01-17 14:49:36'),
(6, 'employee.delete', 'web', 'employee', '2023-01-17 14:49:50', '2023-01-17 14:49:50'),
(7, 'customer.menu', 'web', 'customer', '2023-01-17 15:03:36', '2023-01-17 15:03:36'),
(8, 'customer.all', 'web', 'customer', '2023-01-17 15:03:45', '2023-01-17 15:03:45'),
(9, 'customer.add', 'web', 'customer', '2023-01-17 15:03:55', '2023-01-17 15:03:55'),
(10, 'customer.edit', 'web', 'customer', '2023-01-17 15:04:08', '2023-01-17 15:04:08'),
(11, 'customer.delete', 'web', 'customer', '2023-01-17 15:04:18', '2023-01-17 15:04:18'),
(12, 'supplier.menu', 'web', 'supplier', '2023-01-17 15:04:30', '2023-01-17 15:04:30'),
(13, 'supplier.all', 'web', 'supplier', '2023-01-17 15:04:39', '2023-01-17 15:04:39'),
(14, 'supplier.add', 'web', 'supplier', '2023-01-17 15:04:47', '2023-01-17 15:04:47'),
(15, 'supplier.edit', 'web', 'supplier', '2023-01-17 15:05:03', '2023-01-17 15:05:03'),
(16, 'supplier.delete', 'web', 'supplier', '2023-01-17 15:05:12', '2023-01-17 15:05:12'),
(17, 'salary.menu', 'web', 'salary', '2023-01-17 15:05:23', '2023-01-17 15:05:23'),
(18, 'salary.add', 'web', 'salary', '2023-01-17 15:05:35', '2023-01-17 15:05:35'),
(19, 'salary.all', 'web', 'salary', '2023-01-17 15:05:44', '2023-01-17 15:05:44'),
(20, 'salary.pay', 'web', 'salary', '2023-01-17 15:05:53', '2023-01-17 15:05:53'),
(21, 'salary.paid', 'web', 'salary', '2023-01-17 15:06:02', '2023-01-17 15:06:02'),
(22, 'attendence.menu', 'web', 'attendence', '2023-01-17 15:06:11', '2023-01-17 15:06:11'),
(23, 'category.menu', 'web', 'category', '2023-01-17 15:06:20', '2023-01-17 15:06:20'),
(24, 'product.menu', 'web', 'product', '2023-01-17 15:06:29', '2023-01-17 15:06:29'),
(25, 'expense.menu', 'web', 'expense', '2023-01-17 15:06:39', '2023-01-17 15:06:39'),
(26, 'orders.menu', 'web', 'orders', '2023-01-17 15:06:47', '2023-01-17 15:06:47'),
(27, 'stock.menu', 'web', 'stock', '2023-01-17 15:06:57', '2023-01-17 15:06:57'),
(28, 'roles.menu', 'web', 'roles', '2023-01-17 15:07:07', '2023-01-17 15:07:07'),
(30, 'admin.menu', 'web', 'roles', '2023-01-20 15:44:04', '2023-01-20 15:44:04');

-- --------------------------------------------------------

--
-- Table structure for table `personal_access_tokens`
--

CREATE TABLE IF NOT EXISTS `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE IF NOT EXISTS `products` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `product_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_id` int(11) NOT NULL,
  `supplier_id` int(11) NOT NULL,
  `product_code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `product_garage` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `product_image` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `product_store` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `buying_date` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `expire_date` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `buying_price` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `selling_price` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `product_name`, `category_id`, `supplier_id`, `product_code`, `product_garage`, `product_image`, `product_store`, `buying_date`, `expire_date`, `buying_price`, `selling_price`, `created_at`, `updated_at`) VALUES
(1, 'Solid Men Round Neck', 4, 5, '234234', 'A', 'upload/product/1753495798287734.webp', '2', '2022-12-28', '2023-01-31', '500', '600', '2022-12-28 15:45:07', NULL),
(3, 'Shagor Kola', 2, 6, '234234', 'A', 'upload/product/1753533886897874.webp', '3', '2022-12-29', '2023-01-05', '200', '300', '2022-12-29 01:50:31', NULL),
(4, 'test product', 6, 6, 'PC43', 'A', 'upload/product/1753536420571124.webp', '3', '2022-12-29', '2023-02-24', '500', '600', '2022-12-29 02:30:47', NULL),
(5, 'SmartBuy K921T', 7, 4, 'PC44', 'A', 'upload/product/1754745487426162.webp', '2', '2022-12-29', '2022-12-17', '800', '1000', '2023-01-11 10:48:23', '2023-01-11 10:48:23'),
(6, 'this is test', 4, 5, 'PC45', 'B', 'upload/product/kishwan-aromatic-rice-1-kg.webp', '2', '2022-12-28', '2023-01-31', '200', '300', '2022-12-29 15:46:39', '2022-12-29 15:46:39'),
(7, 'Khejur Gur', 4, 6, 'PC46', 'A', 'upload/product/1754744587416127.webp', '20', '2023-01-11', '2023-02-28', '250', '280', '2023-01-11 10:34:06', NULL),
(8, 'Molla Super Salt', 4, 5, 'PC47', 'C', 'upload/product/1754744676263158.webp', '500', '2023-01-10', '2023-02-28', '50', '80', '2023-01-11 10:35:29', NULL),
(9, 'Teer Sugar', 4, 6, 'PC48', 'C', 'upload/product/1754744734519912.webp', '20', '2023-01-10', '2023-02-28', '100', '120', '2023-01-11 10:36:25', NULL),
(10, 'Chinigura Rice', 4, 4, 'PC49', 'B', 'upload/product/1754744809970980.webp', '50', '2023-01-10', '2023-03-29', '500', '600', '2023-01-11 10:37:37', NULL),
(11, 'Ispahani Mirzapore', 6, 6, 'PC50', 'A', 'upload/product/1754744907599644.webp', '500', '2023-01-11', '2023-05-25', '200', '250', '2023-01-11 10:39:10', NULL),
(12, 'Nestle Nescafe', 6, 6, 'PC51', 'E', 'upload/product/1754744960463604.webp', '70', '2023-01-11', '2023-02-22', '500', '600', '2023-01-11 10:40:00', NULL),
(13, 'Instant Coffee Jar', 6, 4, 'PC52', 'A', 'upload/product/1754745048126263.webp', '50', '2023-01-11', '2023-03-23', '500', '550', '2023-01-11 10:41:24', NULL),
(14, 'Ultra Sour Curd', 5, 6, 'PC53', 'E', 'upload/product/1754745116924821.webp', '20', '2023-01-22', '2023-03-24', '250', '300', '2023-01-11 10:42:29', NULL),
(15, 'Haque Mr. Cookie', 7, 6, 'PC54', 'E', 'upload/product/1754745178690478.webp', '500', '2023-01-11', '2023-04-20', '20', '30', '2023-01-11 10:43:28', NULL),
(16, 'Danish Lexus', 7, 5, 'PC55', 'E', 'upload/product/1754745307176101.webp', '46', '2023-01-11', '2023-04-06', '50', '70', '2023-01-11 10:45:31', '2023-01-13 13:12:50'),
(17, 'Pepsi Diet', 8, 6, 'PC56', 'A', 'upload/product/1754745426689713.webp', '45', '2023-01-11', '2023-04-19', '50', '60', '2023-01-11 10:47:25', '2023-01-13 13:11:12');

-- --------------------------------------------------------

--
-- Table structure for table `roles`
--

CREATE TABLE IF NOT EXISTS `roles` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `roles_name_guard_name_unique` (`name`,`guard_name`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `roles`
--

INSERT INTO `roles` (`id`, `name`, `guard_name`, `created_at`, `updated_at`) VALUES
(1, 'SuperAdmin', 'web', '2023-01-17 16:41:03', '2023-01-17 16:41:03'),
(2, 'Admin', 'web', '2023-01-17 16:41:15', '2023-01-17 16:41:15'),
(3, 'Account', 'web', '2023-01-17 16:41:27', '2023-01-17 16:41:27'),
(4, 'Manager', 'web', '2023-01-17 16:41:52', '2023-01-17 16:41:52');

-- --------------------------------------------------------

--
-- Table structure for table `role_has_permissions`
--

CREATE TABLE IF NOT EXISTS `role_has_permissions` (
  `permission_id` bigint(20) UNSIGNED NOT NULL,
  `role_id` bigint(20) UNSIGNED NOT NULL,
  PRIMARY KEY (`permission_id`,`role_id`),
  KEY `role_has_permissions_role_id_foreign` (`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `role_has_permissions`
--

INSERT INTO `role_has_permissions` (`permission_id`, `role_id`) VALUES
(1, 1),
(2, 1),
(2, 2),
(2, 4),
(3, 1),
(3, 2),
(3, 4),
(4, 1),
(4, 2),
(5, 1),
(5, 2),
(6, 1),
(6, 2),
(7, 1),
(7, 2),
(7, 4),
(8, 1),
(8, 2),
(8, 4),
(9, 1),
(9, 2),
(10, 1),
(10, 2),
(11, 1),
(11, 2),
(12, 1),
(13, 1),
(14, 1),
(15, 1),
(16, 1),
(17, 1),
(18, 1),
(19, 1),
(20, 1),
(21, 1),
(22, 1),
(22, 3),
(23, 1),
(23, 3),
(24, 1),
(25, 1),
(26, 1),
(27, 1),
(28, 1),
(30, 1);

-- --------------------------------------------------------

--
-- Table structure for table `suppliers`
--

CREATE TABLE IF NOT EXISTS `suppliers` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `shopname` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `image` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `account_holder` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `account_number` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bank_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bank_branch` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `suppliers`
--

INSERT INTO `suppliers` (`id`, `name`, `email`, `phone`, `address`, `shopname`, `image`, `type`, `account_holder`, `account_number`, `bank_name`, `bank_branch`, `city`, `created_at`, `updated_at`) VALUES
(1, 'Jhon', 'jhon@gmail.com', '34343434', 'usa', 'Unique', 'upload/supplier/1752492889016075.png', 'Distributor', 'Jhon', '23232323', 'UCB', 'paltan', 'Dhaka', '2022-12-17 14:04:18', NULL),
(3, 'Bosundora Cement', 'bosundora@gmail.com', '01711225588', 'Suleman Plaza (2nd floor) 3/3 B,', 'Bosundora', 'upload/supplier/1753303981692122.jpg', 'Distributor', 'Bosundora Cement', '32432432432423', 'UCB', 'Paltan', 'Dhaka', '2022-12-26 12:56:16', NULL),
(4, 'Akij Group', 'akij@gmail.com', '0175566889', '585 Oakmound Road', 'Akij Shop', 'upload/supplier/1753304061000541.jpg', 'Whole Seller', 'Akij Group', '32432432432423', 'UCB', 'Paltan', 'Dhaka', '2022-12-26 12:57:31', NULL),
(5, 'Navana Group', 'navana@gmail.com', '01788966555', '2548 Elk Creek Road', 'Navana', 'upload/supplier/1753304154114158.webp', 'Whole Seller', 'Navana', '2323232351515', 'CityBank', 'Rampura', 'Dhaka', '2022-12-26 12:59:00', NULL),
(6, 'Chaldal', 'chaldal@gmail.com', '23232323', 'Suleman Plaza (2nd floor) 3/3 B,', 'Chaldal', 'upload/supplier/1753533819800506.webp', 'Distributor', 'Chaldal', '23232323232434', 'CityBank', 'Paltan', 'Dhaka', '2022-12-29 01:49:27', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE IF NOT EXISTS `users` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `photo` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `phone`, `photo`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'Admin', 'admin@gmail.com', '232323', '2022121220300bfc3c5b20c439c4972383592e1c26bc.jpg', NULL, '$2y$10$K54qwtz9nmSROVqTwwWwHeE13Adb3vN8FW6H.FiOQjXytOGjk22YK', NULL, '2022-12-10 13:54:09', '2022-12-12 15:34:04'),
(2, 'Raju', 'raju@gmail.com', '017112233', NULL, NULL, '$2y$10$cvM9DB6sOlpmEI35LcwSTeDCedzcYa8Z2p76S/B/3axmkdGO5FANO', NULL, '2022-12-10 14:09:43', '2022-12-10 14:09:43'),
(5, 'Khan', 'khan@gmail.com', '3434344', '202301192138121859823-male-avatar-icon-or-portrait-handsome-young-man-face-with-beard-vector-illustration-.jpg', NULL, '$2y$10$qLSjB57OV0giwJLNk.rtE.qFVE1pbazu.5Tg5vNlfbRHAuMeSyRB2', NULL, '2023-01-19 15:37:02', '2023-01-19 15:38:16');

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
-- Constraints for table `role_has_permissions`
--
ALTER TABLE `role_has_permissions`
  ADD CONSTRAINT `role_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `role_has_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
