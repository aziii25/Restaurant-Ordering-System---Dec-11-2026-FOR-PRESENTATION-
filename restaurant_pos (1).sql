-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 12, 2026 at 02:40 AM
-- Server version: 10.11.19-MariaDB
-- PHP Version: 8.5.13

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `restaurant_pos`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_get_order_summary` (IN `p_orderid` INT)   BEGIN
    SELECT 
        o.orderid,
        o.orderdate,
        o.totalamount,
        o.status,
        c.name as customer_name,
        c.contactnumber,
        s.name as staff_name,
        s.position,
        d.name as discount_name,
        d.discountpercent,
        p.paymentmethod,
        p.amountpaid,
        p.paymentstatus
    FROM orders o
    LEFT JOIN customer c ON o.customerid = c.customerid
    LEFT JOIN staff s ON o.staffid = s.staffid
    LEFT JOIN discounttype d ON o.discounttypeid = d.discounttypeid
    LEFT JOIN payment p ON o.orderid = p.orderid
    WHERE o.orderid = p_orderid;
    
    SELECT 
        od.orderdetailid,
        od.quantity,
        od.itemnotes,
        m.itemname,
        m.price,
        (od.quantity * m.price) as subtotal
    FROM orderdetail od
    LEFT JOIN menuitem m ON od.itemid = m.itemid
    WHERE od.orderid = p_orderid;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `category`
--

CREATE TABLE `category` (
  `categoryid` int(11) NOT NULL,
  `categoryname` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `category`
--

INSERT INTO `category` (`categoryid`, `categoryname`) VALUES
(1, 'Breakfast'),
(2, 'Lunch'),
(3, 'Supper'),
(4, 'Desserts'),
(5, 'Beverages');

-- --------------------------------------------------------

--
-- Table structure for table `customer`
--

CREATE TABLE `customer` (
  `customerid` int(11) NOT NULL,
  `name` varchar(200) NOT NULL,
  `contactnumber` varchar(50) NOT NULL,
  `email` varchar(255) DEFAULT NULL,
  `email_enabled` tinyint(1) DEFAULT 1,
  `sms_enabled` tinyint(1) DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `customer`
--

INSERT INTO `customer` (`customerid`, `name`, `contactnumber`, `email`, `email_enabled`, `sms_enabled`, `created_at`) VALUES
(3, 'Azer Jade Dazo', '09666178954', NULL, 1, 1, '2026-12-06 07:06:31'),
(12, 'RJ Rio', '09273533743', NULL, 1, 1, '2026-12-12 01:32:00');

-- --------------------------------------------------------

--
-- Table structure for table `customer_favorites`
--

CREATE TABLE `customer_favorites` (
  `favoriteid` int(11) NOT NULL,
  `customerid` int(11) NOT NULL,
  `itemid` int(11) NOT NULL,
  `added_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `customer_loyalty`
--

CREATE TABLE `customer_loyalty` (
  `loyaltyid` int(11) NOT NULL,
  `customerid` int(11) NOT NULL,
  `points` int(11) DEFAULT 0,
  `total_earned` int(11) DEFAULT 0,
  `total_redeemed` int(11) DEFAULT 0,
  `last_updated` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `customer_loyalty`
--

INSERT INTO `customer_loyalty` (`loyaltyid`, `customerid`, `points`, `total_earned`, `total_redeemed`, `last_updated`) VALUES
(3, 3, 356, 356, 0, '2026-12-09 08:34:20'),
(19, 12, 11, 311, 300, '2026-12-12 01:32:41');

-- --------------------------------------------------------

--
-- Table structure for table `daily_sales_summary`
--

CREATE TABLE `daily_sales_summary` (
  `summaryid` int(11) NOT NULL,
  `sale_date` date NOT NULL,
  `total_orders` int(11) DEFAULT 0,
  `total_revenue` decimal(10,2) DEFAULT 0.00,
  `total_cash` decimal(10,2) DEFAULT 0.00,
  `total_gcash` decimal(10,2) DEFAULT 0.00,
  `total_card` decimal(10,2) DEFAULT 0.00,
  `average_order_value` decimal(10,2) DEFAULT 0.00,
  `top_selling_item` varchar(255) DEFAULT NULL,
  `top_selling_category` varchar(100) DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `discounttype`
--

CREATE TABLE `discounttype` (
  `discounttypeid` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `discountpercent` decimal(5,2) NOT NULL,
  `isactive` tinyint(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `discounttype`
--

INSERT INTO `discounttype` (`discounttypeid`, `name`, `discountpercent`, `isactive`) VALUES
(1, 'Senior Citizen', 20.00, 1),
(2, 'PWD', 20.00, 1),
(3, 'Student', 10.00, 1),
(4, 'Employee', 15.00, 1);

-- --------------------------------------------------------

--
-- Table structure for table `loyalty_transactions`
--

CREATE TABLE `loyalty_transactions` (
  `transactionid` int(11) NOT NULL,
  `customerid` int(11) NOT NULL,
  `orderid` int(11) DEFAULT NULL,
  `points_change` int(11) NOT NULL,
  `transaction_type` enum('earn','redeem','adjustment') NOT NULL,
  `description` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `loyalty_transactions`
--

INSERT INTO `loyalty_transactions` (`transactionid`, `customerid`, `orderid`, `points_change`, `transaction_type`, `description`, `created_at`) VALUES
(2, 3, 4, 27, 'earn', 'Earned from order #4 (₱270)', '2026-12-06 08:24:54'),
(5, 3, 7, 132, 'earn', 'Earned from order #7 (₱1320)', '2026-12-06 09:45:21'),
(6, 3, 8, 24, 'earn', 'Earned from order #8 (₱240)', '2026-12-06 10:02:38'),
(7, 3, 9, 173, 'earn', 'Earned from order #9 (₱1730)', '2026-12-09 08:34:20'),
(8, 12, 10, 301, 'earn', 'Earned from order #10 (₱3010)', '2026-12-12 01:32:16'),
(9, 12, NULL, -100, 'redeem', 'Redeemed for ₱10 discount', '2026-12-12 01:32:28'),
(10, 12, NULL, -100, 'redeem', 'Redeemed for ₱10 discount', '2026-12-12 01:32:31'),
(11, 12, NULL, -100, 'redeem', 'Redeemed for ₱10 discount', '2026-12-12 01:32:34'),
(12, 12, 11, 10, 'earn', 'Earned from order #11 (₱100)', '2026-12-12 01:32:41');

-- --------------------------------------------------------

--
-- Table structure for table `menuitem`
--

CREATE TABLE `menuitem` (
  `itemid` int(11) NOT NULL,
  `itemname` varchar(200) NOT NULL,
  `categoryid` int(11) DEFAULT NULL,
  `quantity` int(11) NOT NULL DEFAULT 0,
  `price` decimal(10,2) NOT NULL,
  `lowstockthreshold` int(11) DEFAULT 10,
  `stock_alerts_enabled` tinyint(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `menuitem`
--

INSERT INTO `menuitem` (`itemid`, `itemname`, `categoryid`, `quantity`, `price`, `lowstockthreshold`, `stock_alerts_enabled`) VALUES
(1, 'Sunny Side Up Egg with Rice', 1, 9, 30.00, 10, 1),
(2, 'Hotdog and Rice', 1, 4, 55.00, 10, 1),
(3, 'Bread with Butter', 1, 87, 40.00, 10, 1),
(4, 'Pancakes with Syrup', 1, 84, 75.00, 10, 1),
(5, 'Tocino and Rice', 1, 85, 80.00, 10, 1),
(6, 'Fried Chicken with Rice', 2, 97, 95.00, 10, 1),
(7, 'Pork Adobo', 2, 99, 90.00, 10, 1),
(8, 'Beef Steak', 2, 97, 120.00, 10, 1),
(10, 'Vegetables with Rice', 2, 100, 70.00, 10, 1),
(11, 'Tortang Talong', 3, 100, 65.00, 10, 1),
(12, 'Lugaw with Egg', 3, 100, 50.00, 10, 1),
(13, 'Spaghetti', 3, 100, 80.00, 10, 1),
(14, 'Tinolang Manok', 3, 100, 95.00, 10, 1),
(16, 'Chocolate Ice Cream', 4, 98, 55.00, 10, 1),
(17, 'Slice of Cake', 4, 99, 65.00, 10, 1),
(18, 'Halo-Halo', 4, 98, 75.00, 10, 1),
(19, 'Banana Cue', 4, 99, 30.00, 10, 1),
(20, 'Leche Flan', 4, 99, 60.00, 10, 1),
(21, 'Cold Water', 5, 200, 15.00, 10, 1),
(22, 'Orange Juice', 5, 100, 45.00, 10, 1),
(23, 'Soft Drinks', 5, 94, 35.00, 10, 1),
(24, 'Hot Coffee', 5, 99, 50.00, 10, 1),
(25, 'Milk Tea', 5, 99, 65.00, 10, 1),
(26, 'Beer', 5, 99, 55.00, 10, 1),
(32, 'Longganisa with Egg and Rice', 1, 81, 85.00, 10, 1),
(33, 'Ham and Cheese Sandwich', 1, 41, 70.00, 10, 1),
(34, 'Champorado with Milk', 1, 86, 65.00, 10, 1),
(35, 'Corned Beef with Rice', 1, 27, 75.00, 10, 1),
(36, 'Bacon and Egg Meal', 1, 96, 80.00, 10, 1),
(37, 'Tuna Sandwich', 1, 92, 65.00, 10, 1),
(38, 'Garlic Fried Rice with Egg', 1, 94, 55.00, 10, 1),
(39, 'Arroz Caldo', 1, 92, 60.00, 10, 1),
(40, 'Spanish Bread and Coffee', 1, 91, 50.00, 10, 1),
(41, 'Omelette with Rice', 1, 87, 65.00, 10, 1),
(43, 'Peanut Butter Toast', 1, 88, 45.00, 10, 1),
(44, 'Waffles with Honey', 1, 92, 80.00, 10, 1),
(50, 'Sisig Plate', 2, 100, 110.00, 10, 1),
(51, 'Buttered Shrimp', 2, 100, 150.00, 10, 1),
(52, 'Chopsuey', 2, 100, 85.00, 10, 1),
(53, 'Sweet and Sour Fish', 2, 100, 95.00, 10, 1),
(54, 'Chicken Curry', 2, 99, 100.00, 10, 1),
(55, 'Pork Sinigang', 2, 99, 105.00, 10, 1),
(56, 'Grilled Pork Belly', 2, 99, 130.00, 10, 1),
(57, 'Kare-Kare', 2, 99, 115.00, 10, 1),
(58, 'Chicken Teriyaki', 2, 100, 95.00, 10, 1),
(59, 'Beef Caldereta', 2, 100, 125.00, 10, 1),
(60, 'Fried Liempo', 2, 99, 120.00, 10, 1),
(61, 'Garlic Butter Chicken', 2, 98, 100.00, 10, 1),
(62, 'Bicol Express', 2, 98, 110.00, 10, 1),
(63, 'Lumpia Shanghai', 2, 99, 80.00, 10, 1),
(69, 'Burger Steak with Rice', 3, 99, 85.00, 10, 1),
(70, 'Mac and Cheese', 3, 100, 90.00, 10, 1),
(71, 'Carbonara Pasta', 3, 100, 95.00, 10, 1),
(72, 'Pancit Canton', 3, 100, 70.00, 10, 1),
(73, 'Chicken Alfredo Pasta', 3, 100, 100.00, 10, 1),
(74, 'Grilled Cheese Sandwich', 3, 100, 60.00, 10, 1),
(75, 'Fried Chicken Wings', 3, 100, 85.00, 10, 1),
(76, 'Beef Mami', 3, 100, 75.00, 10, 1),
(77, 'Chicken Noodle Soup', 3, 100, 70.00, 10, 1),
(78, 'Shanghai Rice Meal', 3, 100, 80.00, 10, 1),
(79, 'Tuna Pasta', 3, 100, 85.00, 10, 1),
(80, 'Ham Fried Rice', 3, 100, 70.00, 10, 1),
(81, 'Clubhouse Sandwich', 3, 100, 95.00, 10, 1),
(85, 'Mango Float', 4, 100, 70.00, 10, 1),
(87, 'Fruit Salad', 4, 100, 65.00, 10, 1),
(88, 'Brownies with Chocolate Syrup', 4, 99, 70.00, 10, 1),
(89, 'Buko Pandan', 4, 99, 65.00, 10, 1),
(90, 'Cheesecake Slice', 4, 100, 80.00, 10, 1),
(91, 'Donuts', 4, 100, 45.00, 10, 1),
(92, 'Ube Ice Cream', 4, 99, 60.00, 10, 1),
(93, 'Banana Split', 4, 100, 85.00, 10, 1),
(94, 'Cookies and Cream Cake', 4, 100, 75.00, 10, 1),
(95, 'Cassava Cake', 4, 100, 55.00, 10, 1),
(96, 'Turon with Ice Cream', 4, 100, 70.00, 10, 1),
(98, 'Ice Candy', 4, 79, 20.00, 10, 1),
(99, 'Graham Bars', 4, 100, 50.00, 10, 1),
(100, 'Macaroons', 4, 100, 40.00, 10, 1),
(101, 'Chocolate Chip Cookies', 4, 99, 45.00, 10, 1),
(108, 'Iced Tea', 5, 98, 40.00, 10, 1),
(109, 'Lemonade', 5, 99, 45.00, 10, 1),
(110, 'Mango Shake', 5, 100, 70.00, 10, 1),
(111, 'Strawberry Smoothie', 5, 100, 75.00, 10, 1),
(112, 'Pineapple Juice', 5, 100, 50.00, 10, 1),
(113, 'Matcha Latte', 5, 100, 80.00, 10, 1),
(114, 'Hot Chocolate', 5, 97, 60.00, 10, 1),
(115, 'Vanilla Milkshake', 5, 98, 75.00, 10, 1),
(116, 'Coconut Juice', 5, 98, 45.00, 10, 1),
(118, 'Espresso', 5, 97, 55.00, 10, 1),
(119, 'Cookies and Cream Shake', 5, 99, 80.00, 10, 1),
(121, 'Caramel Frappe', 5, 99, 85.00, 10, 1),
(126, 'Green Tea', 5, 20, 20.00, 10, 1),
(127, 'Apple Juice', 5, 79, 27.00, 10, 1),
(128, 'Fried Fish', 2, 50, 39.00, 10, 1),
(129, 'Chicken Siomai Rice', 1, 48, 40.00, 10, 1),
(130, 'Fried Rice Meal', 3, 30, 59.00, 10, 1);

-- --------------------------------------------------------

--
-- Table structure for table `orderdetail`
--

CREATE TABLE `orderdetail` (
  `orderdetailid` int(11) NOT NULL,
  `orderid` int(11) NOT NULL,
  `itemid` int(11) DEFAULT NULL,
  `quantity` int(11) NOT NULL,
  `itemnotes` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orderdetail`
--

INSERT INTO `orderdetail` (`orderdetailid`, `orderid`, `itemid`, `quantity`, `itemnotes`) VALUES
(1, 1, 1, 1, NULL),
(2, 1, 2, 1, NULL),
(3, 1, 3, 1, NULL),
(4, 1, 4, 1, NULL),
(5, 1, 39, 1, NULL),
(6, 1, 18, 1, NULL),
(7, 1, 92, 1, NULL),
(8, 1, 114, 1, NULL),
(9, 1, 24, 1, NULL),
(10, 1, 8, 1, NULL),
(11, 1, 57, 1, NULL),
(12, 1, 116, 2, NULL),
(13, 1, 26, 1, NULL),
(14, 1, 108, 1, NULL),
(15, 2, 6, 1, NULL),
(16, 3, 33, 2, NULL),
(17, 3, 34, 1, NULL),
(18, 3, 35, 1, NULL),
(19, 3, 129, 1, NULL),
(20, 3, 43, 1, NULL),
(21, 3, 44, 1, 'More honey'),
(22, 3, 32, 2, NULL),
(23, 4, 4, 1, 'extra syrup'),
(24, 4, 3, 1, NULL),
(25, 4, 39, 1, NULL),
(26, 4, 6, 1, NULL),
(27, 5, 5, 1, 'tocino little burnt'),
(28, 5, 4, 1, NULL),
(29, 6, 33, 2, NULL),
(30, 6, 2, 2, NULL),
(31, 7, 2, 24, NULL),
(32, 8, 16, 2, NULL),
(33, 8, 20, 1, NULL),
(34, 8, 23, 2, NULL),
(35, 9, 35, 1, NULL),
(36, 9, 34, 1, NULL),
(37, 9, 2, 24, NULL),
(38, 9, 39, 2, NULL),
(39, 9, 4, 2, NULL),
(40, 10, 33, 43, NULL),
(41, 11, 34, 2, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `orderid` int(11) NOT NULL,
  `customerid` int(11) DEFAULT NULL,
  `staffid` int(11) DEFAULT NULL,
  `orderdate` timestamp NULL DEFAULT current_timestamp(),
  `totalamount` decimal(10,2) NOT NULL,
  `status` varchar(50) DEFAULT 'active',
  `status_updated_at` timestamp NULL DEFAULT NULL,
  `status_updated_by` int(11) DEFAULT NULL,
  `discounttypeid` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`orderid`, `customerid`, `staffid`, `orderdate`, `totalamount`, `status`, `status_updated_at`, `status_updated_by`, `discounttypeid`) VALUES
(1, NULL, 1, '2026-12-06 06:13:25', 925.00, 'completed', NULL, NULL, NULL),
(2, NULL, 3, '2026-12-06 06:28:20', 95.00, 'completed', NULL, NULL, NULL),
(3, NULL, 3, '2026-12-06 07:35:10', 615.00, 'completed', NULL, NULL, NULL),
(4, 3, 1, '2026-12-06 08:24:54', 270.00, 'completed', NULL, NULL, NULL),
(5, NULL, 1, '2026-12-06 08:25:58', 155.00, 'completed', NULL, NULL, NULL),
(6, NULL, 1, '2026-12-06 08:31:39', 250.00, 'completed', NULL, NULL, NULL),
(7, 3, 1, '2026-12-06 09:45:21', 1320.00, 'completed', NULL, NULL, NULL),
(8, 3, 1, '2026-12-06 10:02:38', 240.00, 'completed', NULL, NULL, NULL),
(9, 3, 1, '2026-12-09 08:34:20', 1730.00, 'completed', NULL, NULL, NULL),
(10, 12, 1, '2026-12-12 01:32:16', 3010.00, 'completed', NULL, NULL, NULL),
(11, 12, 1, '2026-12-12 01:32:41', 100.00, 'completed', NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `payment`
--

CREATE TABLE `payment` (
  `paymentid` int(11) NOT NULL,
  `orderid` int(11) NOT NULL,
  `paymentmethod` varchar(50) NOT NULL,
  `amountpaid` decimal(10,2) NOT NULL,
  `paymentdate` timestamp NULL DEFAULT current_timestamp(),
  `paymentstatus` varchar(50) DEFAULT 'paid',
  `referencenumber` varchar(100) DEFAULT NULL,
  `receipt_emailed` tinyint(1) DEFAULT 0,
  `email_sent_at` timestamp NULL DEFAULT NULL,
  `receipt_sms` tinyint(1) DEFAULT 0,
  `sms_sent_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `payment`
--

INSERT INTO `payment` (`paymentid`, `orderid`, `paymentmethod`, `amountpaid`, `paymentdate`, `paymentstatus`, `referencenumber`, `receipt_emailed`, `email_sent_at`, `receipt_sms`, `sms_sent_at`) VALUES
(1, 1, 'cash', 1000.00, '2026-12-06 06:13:25', 'paid', NULL, 0, NULL, 0, NULL),
(2, 2, 'cash', 100.00, '2026-12-06 06:28:20', 'paid', NULL, 0, NULL, 0, NULL),
(3, 3, 'cash', 1000.00, '2026-12-06 07:35:10', 'paid', NULL, 0, NULL, 0, NULL),
(4, 4, 'cash', 300.00, '2026-12-06 08:24:54', 'paid', NULL, 0, NULL, 0, NULL),
(5, 5, 'cash', 200.00, '2026-12-06 08:25:58', 'paid', NULL, 0, NULL, 0, NULL),
(6, 6, 'cash', 250.00, '2026-12-06 08:31:39', 'paid', NULL, 0, NULL, 0, NULL),
(7, 7, 'cash', 1500.00, '2026-12-06 09:45:21', 'paid', NULL, 0, NULL, 0, NULL),
(8, 8, 'cash', 240.00, '2026-12-06 10:02:38', 'paid', NULL, 0, NULL, 0, NULL),
(9, 9, 'cash', 2000.00, '2026-12-09 08:34:20', 'paid', NULL, 0, NULL, 0, NULL),
(10, 10, 'cash', 5000.00, '2026-12-12 01:32:16', 'paid', NULL, 0, NULL, 0, NULL),
(11, 11, 'cash', 100.00, '2026-12-12 01:32:41', 'paid', NULL, 0, NULL, 0, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `receipt_templates`
--

CREATE TABLE `receipt_templates` (
  `templateid` int(11) NOT NULL,
  `template_name` varchar(100) NOT NULL,
  `header_text` text DEFAULT NULL,
  `footer_text` text DEFAULT NULL,
  `show_logo` tinyint(1) DEFAULT 1,
  `show_qr_code` tinyint(1) DEFAULT 1,
  `qr_code_url` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `receipt_templates`
--

INSERT INTO `receipt_templates` (`templateid`, `template_name`, `header_text`, `footer_text`, `show_logo`, `show_qr_code`, `qr_code_url`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Default Receipt', 'Thank you for your order!', 'Visit us again soon! Scan QR code to leave feedback.', 1, 1, 'https://forms.gle/feedback', 1, '2026-12-06 07:06:51', '2026-12-06 07:06:51');

-- --------------------------------------------------------

--
-- Table structure for table `staff`
--

CREATE TABLE `staff` (
  `staffid` int(11) NOT NULL,
  `name` varchar(200) NOT NULL,
  `position` varchar(100) DEFAULT NULL,
  `username` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `isactive` tinyint(1) DEFAULT 1,
  `lastlogin` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `staff`
--

INSERT INTO `staff` (`staffid`, `name`, `position`, `username`, `password`, `isactive`, `lastlogin`) VALUES
(1, 'Admin User', 'Manager', 'admin', 'admin123', 1, '2026-12-12 01:29:56'),
(2, 'Test 1', 'Cashier', 'staff', '12345678', 1, NULL),
(3, 'Test 2', 'Waitress', 'staff2', 'password', 1, '2026-12-06 06:26:33');

-- --------------------------------------------------------

--
-- Table structure for table `staff_performance`
--

CREATE TABLE `staff_performance` (
  `performanceid` int(11) NOT NULL,
  `staffid` int(11) NOT NULL,
  `shift_date` date NOT NULL,
  `orders_processed` int(11) DEFAULT 0,
  `total_sales` decimal(10,2) DEFAULT 0.00,
  `average_order_value` decimal(10,2) DEFAULT 0.00,
  `clock_in` timestamp NULL DEFAULT NULL,
  `clock_out` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `stock_history`
--

CREATE TABLE `stock_history` (
  `historyid` int(11) NOT NULL,
  `itemid` int(11) NOT NULL,
  `old_quantity` int(11) NOT NULL,
  `new_quantity` int(11) NOT NULL,
  `change_amount` int(11) NOT NULL,
  `change_type` enum('sale','adjustment','restock','waste') NOT NULL,
  `changed_by` int(11) DEFAULT NULL,
  `orderid` int(11) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `stock_history`
--

INSERT INTO `stock_history` (`historyid`, `itemid`, `old_quantity`, `new_quantity`, `change_amount`, `change_type`, `changed_by`, `orderid`, `notes`, `created_at`) VALUES
(1, 4, 98, 97, -1, 'sale', 1, 4, NULL, '2026-12-06 08:24:54'),
(2, 3, 98, 97, -1, 'sale', 1, 4, NULL, '2026-12-06 08:24:54'),
(3, 39, 98, 97, -1, 'sale', 1, 4, NULL, '2026-12-06 08:24:54'),
(4, 6, 98, 97, -1, 'sale', 1, 4, NULL, '2026-12-06 08:24:54'),
(5, 5, 87, 86, -1, 'sale', 1, 5, NULL, '2026-12-06 08:25:58'),
(6, 4, 87, 86, -1, 'sale', 1, 5, NULL, '2026-12-06 08:25:58'),
(7, 33, 54, 52, -2, 'sale', 1, 6, NULL, '2026-12-06 08:31:39'),
(8, 2, 54, 52, -2, 'sale', 1, 6, NULL, '2026-12-06 08:31:39'),
(9, 2, 52, 28, -24, 'sale', 1, 7, NULL, '2026-12-06 09:45:21'),
(10, 16, 96, 94, -2, 'sale', 1, 8, NULL, '2026-12-06 10:02:38'),
(11, 20, 96, 95, -1, 'sale', 1, 8, NULL, '2026-12-06 10:02:38'),
(12, 23, 96, 94, -2, 'sale', 1, 8, NULL, '2026-12-06 10:02:38'),
(13, 35, 86, 85, -1, 'sale', 1, 9, NULL, '2026-12-09 08:34:20'),
(14, 34, 86, 85, -1, 'sale', 1, 9, NULL, '2026-12-09 08:34:20'),
(15, 2, 86, 62, -24, 'sale', 1, 9, NULL, '2026-12-09 08:34:20'),
(16, 39, 86, 84, -2, 'sale', 1, 9, NULL, '2026-12-09 08:34:20'),
(17, 4, 86, 84, -2, 'sale', 1, 9, NULL, '2026-12-09 08:34:20'),
(18, 33, 84, 41, -43, 'sale', 1, 10, NULL, '2026-12-12 01:32:16'),
(19, 34, 88, 86, -2, 'sale', 1, 11, NULL, '2026-12-12 01:32:41');

-- --------------------------------------------------------

--
-- Table structure for table `system_settings`
--

CREATE TABLE `system_settings` (
  `settingid` int(11) NOT NULL,
  `setting_key` varchar(100) NOT NULL,
  `setting_value` text DEFAULT NULL,
  `setting_type` enum('string','number','boolean','json') DEFAULT 'string',
  `description` text DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `system_settings`
--

INSERT INTO `system_settings` (`settingid`, `setting_key`, `setting_value`, `setting_type`, `description`, `updated_at`) VALUES
(1, 'loyalty_points_rate', '10', 'number', 'Pesos spent per 1 point earned (e.g., 10 = 1 point per 10 pesos)', '2026-12-06 07:06:51'),
(2, 'loyalty_redeem_rate', '100', 'number', 'Points needed to redeem 10 pesos (e.g., 100 points = 10 pesos discount)', '2026-12-06 07:06:51'),
(3, 'low_stock_alert_enabled', 'true', 'boolean', 'Enable low stock alerts', '2026-12-06 07:06:51'),
(4, 'email_enabled', 'false', 'boolean', 'Enable email receipt sending', '2026-12-06 07:06:51'),
(5, 'sms_enabled', 'false', 'boolean', 'Enable SMS receipt sending', '2026-12-06 07:06:51'),
(6, 'order_status_enabled', 'true', 'boolean', 'Enable order status tracking', '2026-12-06 07:06:51'),
(7, 'analytics_enabled', 'true', 'boolean', 'Enable analytics dashboard', '2026-12-06 07:06:51'),
(8, 'restaurant_name', 'OrderHub', 'string', 'Restaurant name for receipts', '2026-12-06 07:06:51'),
(9, 'restaurant_address', 'Consolacion, Cebu', 'string', 'Restaurant address for receipts', '2026-12-06 10:10:36'),
(10, 'restaurant_phone', '+63 9666178954', 'string', 'Restaurant phone for receipts', '2026-12-06 10:10:43'),
(11, 'receipt_footer', 'Thank you for your order!', 'string', 'Receipt footer message', '2026-12-06 07:06:51');

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_customer_order_history`
-- (See below for the actual view)
--
CREATE TABLE `v_customer_order_history` (
`customerid` int(11)
,`customer_name` varchar(200)
,`contactnumber` varchar(50)
,`email` varchar(255)
,`total_orders` bigint(21)
,`total_spent` decimal(32,2)
,`avg_order_value` decimal(14,6)
,`last_order_date` timestamp
,`days_since_last_order` int(8)
,`loyalty_points` int(11)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_low_stock_items`
-- (See below for the actual view)
--
CREATE TABLE `v_low_stock_items` (
`itemid` int(11)
,`itemname` varchar(200)
,`categoryid` int(11)
,`categoryname` varchar(100)
,`quantity` int(11)
,`price` decimal(10,2)
,`lowstockthreshold` int(11)
,`stock_status` varchar(12)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_menu_items`
-- (See below for the actual view)
--
CREATE TABLE `v_menu_items` (
`itemid` int(11)
,`itemname` varchar(200)
,`categoryid` int(11)
,`categoryname` varchar(100)
,`quantity` int(11)
,`price` decimal(10,2)
,`lowstockthreshold` int(11)
,`stock_status` varchar(12)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_staff_performance_summary`
-- (See below for the actual view)
--
CREATE TABLE `v_staff_performance_summary` (
`staffid` int(11)
,`staff_name` varchar(200)
,`position` varchar(100)
,`total_orders` bigint(21)
,`total_sales` decimal(32,2)
,`avg_order_value` decimal(14,6)
,`sale_date` date
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_top_selling_items`
-- (See below for the actual view)
--
CREATE TABLE `v_top_selling_items` (
`itemid` int(11)
,`itemname` varchar(200)
,`categoryname` varchar(100)
,`total_quantity_sold` decimal(32,0)
,`order_count` bigint(21)
,`current_stock` int(11)
);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `category`
--
ALTER TABLE `category`
  ADD PRIMARY KEY (`categoryid`);

--
-- Indexes for table `customer`
--
ALTER TABLE `customer`
  ADD PRIMARY KEY (`customerid`);

--
-- Indexes for table `customer_favorites`
--
ALTER TABLE `customer_favorites`
  ADD PRIMARY KEY (`favoriteid`),
  ADD UNIQUE KEY `unique_favorite` (`customerid`,`itemid`),
  ADD KEY `itemid` (`itemid`),
  ADD KEY `idx_favorites_customer` (`customerid`);

--
-- Indexes for table `customer_loyalty`
--
ALTER TABLE `customer_loyalty`
  ADD PRIMARY KEY (`loyaltyid`),
  ADD UNIQUE KEY `customerid` (`customerid`),
  ADD KEY `idx_loyalty_customer` (`customerid`);

--
-- Indexes for table `daily_sales_summary`
--
ALTER TABLE `daily_sales_summary`
  ADD PRIMARY KEY (`summaryid`),
  ADD UNIQUE KEY `sale_date` (`sale_date`);

--
-- Indexes for table `discounttype`
--
ALTER TABLE `discounttype`
  ADD PRIMARY KEY (`discounttypeid`);

--
-- Indexes for table `loyalty_transactions`
--
ALTER TABLE `loyalty_transactions`
  ADD PRIMARY KEY (`transactionid`),
  ADD KEY `customerid` (`customerid`),
  ADD KEY `orderid` (`orderid`);

--
-- Indexes for table `menuitem`
--
ALTER TABLE `menuitem`
  ADD PRIMARY KEY (`itemid`),
  ADD KEY `idx_menuitem_category` (`categoryid`);

--
-- Indexes for table `orderdetail`
--
ALTER TABLE `orderdetail`
  ADD PRIMARY KEY (`orderdetailid`),
  ADD KEY `itemid` (`itemid`),
  ADD KEY `idx_orderdetail_order` (`orderid`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`orderid`),
  ADD KEY `discounttypeid` (`discounttypeid`),
  ADD KEY `idx_orders_customer` (`customerid`),
  ADD KEY `idx_orders_staff` (`staffid`),
  ADD KEY `idx_orders_date` (`orderdate`);

--
-- Indexes for table `payment`
--
ALTER TABLE `payment`
  ADD PRIMARY KEY (`paymentid`),
  ADD KEY `idx_payment_order` (`orderid`);

--
-- Indexes for table `receipt_templates`
--
ALTER TABLE `receipt_templates`
  ADD PRIMARY KEY (`templateid`);

--
-- Indexes for table `staff`
--
ALTER TABLE `staff`
  ADD PRIMARY KEY (`staffid`),
  ADD UNIQUE KEY `username` (`username`),
  ADD KEY `idx_staff_username` (`username`);

--
-- Indexes for table `staff_performance`
--
ALTER TABLE `staff_performance`
  ADD PRIMARY KEY (`performanceid`),
  ADD UNIQUE KEY `unique_shift` (`staffid`,`shift_date`);

--
-- Indexes for table `stock_history`
--
ALTER TABLE `stock_history`
  ADD PRIMARY KEY (`historyid`),
  ADD KEY `changed_by` (`changed_by`),
  ADD KEY `orderid` (`orderid`),
  ADD KEY `idx_stock_history_item` (`itemid`,`created_at`);

--
-- Indexes for table `system_settings`
--
ALTER TABLE `system_settings`
  ADD PRIMARY KEY (`settingid`),
  ADD UNIQUE KEY `setting_key` (`setting_key`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `category`
--
ALTER TABLE `category`
  MODIFY `categoryid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `customer`
--
ALTER TABLE `customer`
  MODIFY `customerid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `customer_favorites`
--
ALTER TABLE `customer_favorites`
  MODIFY `favoriteid` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `customer_loyalty`
--
ALTER TABLE `customer_loyalty`
  MODIFY `loyaltyid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT for table `daily_sales_summary`
--
ALTER TABLE `daily_sales_summary`
  MODIFY `summaryid` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `discounttype`
--
ALTER TABLE `discounttype`
  MODIFY `discounttypeid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `loyalty_transactions`
--
ALTER TABLE `loyalty_transactions`
  MODIFY `transactionid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `menuitem`
--
ALTER TABLE `menuitem`
  MODIFY `itemid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=131;

--
-- AUTO_INCREMENT for table `orderdetail`
--
ALTER TABLE `orderdetail`
  MODIFY `orderdetailid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=42;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `orderid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `payment`
--
ALTER TABLE `payment`
  MODIFY `paymentid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `receipt_templates`
--
ALTER TABLE `receipt_templates`
  MODIFY `templateid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `staff`
--
ALTER TABLE `staff`
  MODIFY `staffid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `staff_performance`
--
ALTER TABLE `staff_performance`
  MODIFY `performanceid` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `stock_history`
--
ALTER TABLE `stock_history`
  MODIFY `historyid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `system_settings`
--
ALTER TABLE `system_settings`
  MODIFY `settingid` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

-- --------------------------------------------------------

--
-- Structure for view `v_customer_order_history`
--
DROP TABLE IF EXISTS `v_customer_order_history`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_customer_order_history`  AS SELECT `c`.`customerid` AS `customerid`, `c`.`name` AS `customer_name`, `c`.`contactnumber` AS `contactnumber`, `c`.`email` AS `email`, count(distinct `o`.`orderid`) AS `total_orders`, coalesce(sum(`o`.`totalamount`),0) AS `total_spent`, coalesce(avg(`o`.`totalamount`),0) AS `avg_order_value`, max(`o`.`orderdate`) AS `last_order_date`, coalesce(to_days(curdate()) - to_days(max(`o`.`orderdate`)),999) AS `days_since_last_order`, coalesce(`cl`.`points`,0) AS `loyalty_points` FROM ((`customer` `c` left join `orders` `o` on(`c`.`customerid` = `o`.`customerid`)) left join `customer_loyalty` `cl` on(`c`.`customerid` = `cl`.`customerid`)) GROUP BY `c`.`customerid`, `c`.`name`, `c`.`contactnumber`, `c`.`email`, `cl`.`points` ;

-- --------------------------------------------------------

--
-- Structure for view `v_low_stock_items`
--
DROP TABLE IF EXISTS `v_low_stock_items`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_low_stock_items`  AS SELECT `v_menu_items`.`itemid` AS `itemid`, `v_menu_items`.`itemname` AS `itemname`, `v_menu_items`.`categoryid` AS `categoryid`, `v_menu_items`.`categoryname` AS `categoryname`, `v_menu_items`.`quantity` AS `quantity`, `v_menu_items`.`price` AS `price`, `v_menu_items`.`lowstockthreshold` AS `lowstockthreshold`, `v_menu_items`.`stock_status` AS `stock_status` FROM `v_menu_items` WHERE `v_menu_items`.`stock_status` in ('Low Stock','Out of Stock') ORDER BY `v_menu_items`.`quantity` ASC ;

-- --------------------------------------------------------

--
-- Structure for view `v_menu_items`
--
DROP TABLE IF EXISTS `v_menu_items`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_menu_items`  AS SELECT `m`.`itemid` AS `itemid`, `m`.`itemname` AS `itemname`, `m`.`categoryid` AS `categoryid`, `c`.`categoryname` AS `categoryname`, `m`.`quantity` AS `quantity`, `m`.`price` AS `price`, `m`.`lowstockthreshold` AS `lowstockthreshold`, CASE WHEN `m`.`quantity` <= `m`.`lowstockthreshold` THEN 'Low Stock' WHEN `m`.`quantity` = 0 THEN 'Out of Stock' ELSE 'Available' END AS `stock_status` FROM (`menuitem` `m` left join `category` `c` on(`m`.`categoryid` = `c`.`categoryid`)) ;

-- --------------------------------------------------------

--
-- Structure for view `v_staff_performance_summary`
--
DROP TABLE IF EXISTS `v_staff_performance_summary`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_staff_performance_summary`  AS SELECT `s`.`staffid` AS `staffid`, `s`.`name` AS `staff_name`, `s`.`position` AS `position`, count(distinct `o`.`orderid`) AS `total_orders`, coalesce(sum(`o`.`totalamount`),0) AS `total_sales`, coalesce(avg(`o`.`totalamount`),0) AS `avg_order_value`, cast(`o`.`orderdate` as date) AS `sale_date` FROM (`staff` `s` left join `orders` `o` on(`s`.`staffid` = `o`.`staffid`)) WHERE `o`.`orderdate` >= curdate() - interval 30 day GROUP BY `s`.`staffid`, `s`.`name`, `s`.`position`, cast(`o`.`orderdate` as date) ;

-- --------------------------------------------------------

--
-- Structure for view `v_top_selling_items`
--
DROP TABLE IF EXISTS `v_top_selling_items`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_top_selling_items`  AS SELECT `mi`.`itemid` AS `itemid`, `mi`.`itemname` AS `itemname`, `cat`.`categoryname` AS `categoryname`, sum(`od`.`quantity`) AS `total_quantity_sold`, count(distinct `od`.`orderid`) AS `order_count`, `mi`.`quantity` AS `current_stock` FROM (((`orderdetail` `od` join `menuitem` `mi` on(`od`.`itemid` = `mi`.`itemid`)) join `category` `cat` on(`mi`.`categoryid` = `cat`.`categoryid`)) join `orders` `o` on(`od`.`orderid` = `o`.`orderid`)) WHERE `o`.`orderdate` >= curdate() - interval 30 day GROUP BY `mi`.`itemid`, `mi`.`itemname`, `cat`.`categoryname`, `mi`.`quantity` ORDER BY sum(`od`.`quantity`) DESC ;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `customer_favorites`
--
ALTER TABLE `customer_favorites`
  ADD CONSTRAINT `customer_favorites_ibfk_1` FOREIGN KEY (`customerid`) REFERENCES `customer` (`customerid`) ON DELETE CASCADE,
  ADD CONSTRAINT `customer_favorites_ibfk_2` FOREIGN KEY (`itemid`) REFERENCES `menuitem` (`itemid`) ON DELETE CASCADE;

--
-- Constraints for table `customer_loyalty`
--
ALTER TABLE `customer_loyalty`
  ADD CONSTRAINT `customer_loyalty_ibfk_1` FOREIGN KEY (`customerid`) REFERENCES `customer` (`customerid`) ON DELETE CASCADE;

--
-- Constraints for table `loyalty_transactions`
--
ALTER TABLE `loyalty_transactions`
  ADD CONSTRAINT `loyalty_transactions_ibfk_1` FOREIGN KEY (`customerid`) REFERENCES `customer` (`customerid`) ON DELETE CASCADE,
  ADD CONSTRAINT `loyalty_transactions_ibfk_2` FOREIGN KEY (`orderid`) REFERENCES `orders` (`orderid`) ON DELETE SET NULL;

--
-- Constraints for table `menuitem`
--
ALTER TABLE `menuitem`
  ADD CONSTRAINT `menuitem_ibfk_1` FOREIGN KEY (`categoryid`) REFERENCES `category` (`categoryid`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `orderdetail`
--
ALTER TABLE `orderdetail`
  ADD CONSTRAINT `orderdetail_ibfk_1` FOREIGN KEY (`orderid`) REFERENCES `orders` (`orderid`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `orderdetail_ibfk_2` FOREIGN KEY (`itemid`) REFERENCES `menuitem` (`itemid`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`customerid`) REFERENCES `customer` (`customerid`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `orders_ibfk_2` FOREIGN KEY (`staffid`) REFERENCES `staff` (`staffid`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `orders_ibfk_3` FOREIGN KEY (`discounttypeid`) REFERENCES `discounttype` (`discounttypeid`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `payment`
--
ALTER TABLE `payment`
  ADD CONSTRAINT `payment_ibfk_1` FOREIGN KEY (`orderid`) REFERENCES `orders` (`orderid`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `staff_performance`
--
ALTER TABLE `staff_performance`
  ADD CONSTRAINT `staff_performance_ibfk_1` FOREIGN KEY (`staffid`) REFERENCES `staff` (`staffid`) ON DELETE CASCADE;

--
-- Constraints for table `stock_history`
--
ALTER TABLE `stock_history`
  ADD CONSTRAINT `stock_history_ibfk_1` FOREIGN KEY (`itemid`) REFERENCES `menuitem` (`itemid`) ON DELETE CASCADE,
  ADD CONSTRAINT `stock_history_ibfk_2` FOREIGN KEY (`changed_by`) REFERENCES `staff` (`staffid`) ON DELETE SET NULL,
  ADD CONSTRAINT `stock_history_ibfk_3` FOREIGN KEY (`orderid`) REFERENCES `orders` (`orderid`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
