-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 21, 2026 at 04:38 PM
-- Server version: 10.11.16-MariaDB
-- PHP Version: 8.4.27

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `warung_madura_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(190) NOT NULL,
  `category` varchar(100) NOT NULL,
  `description` text NOT NULL,
  `price` decimal(12,2) UNSIGNED NOT NULL DEFAULT 0.00,
  `stock` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `image_url` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(150) NOT NULL,
  `email` varchar(190) NOT NULL,
  `phone` varchar(15) NOT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `phone`, `password`, `created_at`) VALUES
(2, 'dika', 'okjon4567@gmail.com', '089504740099', '$2y$12$JqMyu06LU7AMyVrAFjQmaechnJa5z9BAatdzW1Jsaq/liakECC4pe', '2026-12-21 14:57:51');

-- --------------------------------------------------------

--
-- Table structure for table `wm_cart`
--

CREATE TABLE `wm_cart` (
  `user_id` int(10) UNSIGNED NOT NULL,
  `product_id` int(10) UNSIGNED NOT NULL,
  `quantity` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `wm_sessions`
--

CREATE TABLE `wm_sessions` (
  `token_hash` char(64) NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `expires_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `wm_sessions`
--

INSERT INTO `wm_sessions` (`token_hash`, `user_id`, `expires_at`) VALUES
('d28225c5413d13a8de990ca12b1bd476afa25b6ccfb16cb2ab6f0dbdb529732d', 2, '2026-12-22 22:16:12'),
('08b49e0fbc94f365f150585d1e67009625d3922865f6d035760009f2a20e7b35', 2, '2026-12-22 22:26:59'),
('c02603d0538324af9c9a8ad5d03d821ad3ad450a450d90355f425f9f30856f7a', 2, '2026-12-22 22:32:14'),
('e55238d593fb1dbf532df217379cea4db1fd54e57a5775cbd4a0755f0c10b126', 2, '2026-12-22 22:35:58');

-- --------------------------------------------------------

--
-- Table structure for table `wm_weights`
--

CREATE TABLE `wm_weights` (
  `product_id` int(10) UNSIGNED NOT NULL,
  `grams` int(10) UNSIGNED NOT NULL DEFAULT 100
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_products_category` (`category`),
  ADD KEY `idx_products_name` (`name`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_users_email` (`email`);

--
-- Indexes for table `wm_cart`
--
ALTER TABLE `wm_cart`
  ADD PRIMARY KEY (`user_id`,`product_id`),
  ADD KEY `fk_wm_cart_product` (`product_id`);

--
-- Indexes for table `wm_sessions`
--
ALTER TABLE `wm_sessions`
  ADD PRIMARY KEY (`token_hash`),
  ADD KEY `idx_wm_sessions_user_expires` (`user_id`,`expires_at`);

--
-- Indexes for table `wm_weights`
--
ALTER TABLE `wm_weights`
  ADD PRIMARY KEY (`product_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `wm_cart`
--
ALTER TABLE `wm_cart`
  ADD CONSTRAINT `fk_wm_cart_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_wm_cart_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `wm_sessions`
--
ALTER TABLE `wm_sessions`
  ADD CONSTRAINT `fk_wm_sessions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `wm_weights`
--
ALTER TABLE `wm_weights`
  ADD CONSTRAINT `fk_wm_weights_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
