-- ============================================================
-- Магазин обуви «Каблучок» — база данных
-- Файл: db/create_v1.sql
-- Назначение: структура БД, полученная Forward Engineering из модели
--             db/kabluchok.mwb (MySQL Workbench).
-- СУБД: MySQL 8.0, InnoDB, utf8mb4. Запускать на чистом сервере.
-- ============================================================

DROP DATABASE IF EXISTS `kabluchok_db`;
CREATE DATABASE `kabluchok_db` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `kabluchok_db`;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
SET sql_mode = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION';

-- ----------------------------------------------------------------------
-- Категории обуви
-- ----------------------------------------------------------------------
CREATE TABLE `categories` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_categories_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Категории обуви';

-- ----------------------------------------------------------------------
-- Производители
-- ----------------------------------------------------------------------
CREATE TABLE `manufacturers` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_manufacturers_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Производители';

-- ----------------------------------------------------------------------
-- Поставщики
-- ----------------------------------------------------------------------
CREATE TABLE `suppliers` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_suppliers_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Поставщики';

-- ----------------------------------------------------------------------
-- Товары
-- ----------------------------------------------------------------------
CREATE TABLE `products` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `article` VARCHAR(10) NOT NULL,
  `name` VARCHAR(50) NOT NULL,
  `unit` VARCHAR(10) NOT NULL DEFAULT 'шт.',
  `price` DECIMAL(10,2) NOT NULL,
  `discount` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `stock_qty` INT UNSIGNED NOT NULL DEFAULT 0,
  `description` VARCHAR(255) NULL,
  `photo` VARCHAR(100) NULL,
  `category_id` INT UNSIGNED NOT NULL,
  `manufacturer_id` INT UNSIGNED NOT NULL,
  `supplier_id` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_products_article` (`article`),
  KEY `ix_products_name` (`name`),
  KEY `ix_products_supplier` (`supplier_id`),
  CONSTRAINT `chk_products_price` CHECK (price >= 0),
  CONSTRAINT `chk_products_discount` CHECK (discount BETWEEN 0 AND 100),
  CONSTRAINT `chk_products_stock` CHECK (stock_qty >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Товары';

-- ----------------------------------------------------------------------
-- Роли пользователей
-- ----------------------------------------------------------------------
CREATE TABLE `roles` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(30) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_roles_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Роли пользователей';

-- ----------------------------------------------------------------------
-- Пользователи
-- ----------------------------------------------------------------------
CREATE TABLE `users` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(60) NOT NULL,
  `login` VARCHAR(50) NOT NULL,
  `password` VARCHAR(30) NOT NULL,
  `role_id` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_login` (`login`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Пользователи';

-- ----------------------------------------------------------------------
-- Пункты выдачи
-- ----------------------------------------------------------------------
CREATE TABLE `pvz` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `postcode` CHAR(6) NOT NULL,
  `city` VARCHAR(30) NOT NULL,
  `street` VARCHAR(30) NOT NULL,
  `house` VARCHAR(5) NULL,
  PRIMARY KEY (`id`),
  KEY `ix_pvz_city` (`city`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Пункты выдачи';

-- ----------------------------------------------------------------------
-- Статусы заказа
-- ----------------------------------------------------------------------
CREATE TABLE `orderstatus` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_orderstatus_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Статусы заказа';

-- ----------------------------------------------------------------------
-- Заказы
-- ----------------------------------------------------------------------
CREATE TABLE `orders` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_date` DATETIME NOT NULL,
  `delivery_date` DATETIME NULL,
  `pvz_id` INT UNSIGNED NOT NULL,
  `user_id` INT UNSIGNED NOT NULL,
  `receive_code` VARCHAR(10) NOT NULL,
  `status_id` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_orders_receive_code` (`receive_code`),
  KEY `ix_orders_user` (`user_id`),
  KEY `ix_orders_status` (`status_id`),
  CONSTRAINT `chk_orders_dates` CHECK (delivery_date IS NULL OR delivery_date >= order_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Заказы';

-- ----------------------------------------------------------------------
-- Строки заказов
-- ----------------------------------------------------------------------
CREATE TABLE `prodorders` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id` INT UNSIGNED NOT NULL,
  `product_id` INT UNSIGNED NOT NULL,
  `qty` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_prodorders_pair` (`order_id`, `product_id`),
  KEY `ix_prodorders_product` (`product_id`),
  CONSTRAINT `chk_prodorders_qty` CHECK (qty > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Строки заказов';

-- ----------------------------------------------------------------------
-- Внешние ключи (ссылочная целостность)
-- ----------------------------------------------------------------------
ALTER TABLE `products` ADD CONSTRAINT `fk_products_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `products` ADD CONSTRAINT `fk_products_manufacturer` FOREIGN KEY (`manufacturer_id`) REFERENCES `manufacturers` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `products` ADD CONSTRAINT `fk_products_supplier` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `users` ADD CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `orders` ADD CONSTRAINT `fk_orders_pvz` FOREIGN KEY (`pvz_id`) REFERENCES `pvz` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `orders` ADD CONSTRAINT `fk_orders_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `orders` ADD CONSTRAINT `fk_orders_status` FOREIGN KEY (`status_id`) REFERENCES `orderstatus` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `prodorders` ADD CONSTRAINT `fk_prodorders_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `prodorders` ADD CONSTRAINT `fk_prodorders_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

SET FOREIGN_KEY_CHECKS = 1;

-- Проверка: 10 таблиц в схеме
SELECT table_name, table_rows FROM information_schema.tables
WHERE table_schema = 'kabluchok_db' ORDER BY table_name;
