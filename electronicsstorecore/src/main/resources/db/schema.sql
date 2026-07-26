-- =============================================================================
-- Electronics Store - Database Schema
-- MySQL 8.0+  |  Engine: InnoDB  |  Charset: utf8mb4
-- =============================================================================
-- Drop order respects FK dependencies (children first, then parents)
-- =============================================================================

SET FOREIGN_KEY_CHECKS = 0;

-- ── Transactional / leaf tables ───────────────────────────────────────────────
DROP TABLE IF EXISTS `reviews`;
DROP TABLE IF EXISTS `order_entries`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `wishlists`;
DROP TABLE IF EXISTS `cart_entries`;
DROP TABLE IF EXISTS `carts`;
DROP TABLE IF EXISTS `addresses`;
DROP TABLE IF EXISTS `inventory`;

-- ── Core reference tables ─────────────────────────────────────────────────────
DROP TABLE IF EXISTS `products`;
DROP TABLE IF EXISTS `coupons`;
DROP TABLE IF EXISTS `customers`;
DROP TABLE IF EXISTS `categories`;
DROP TABLE IF EXISTS `brands`;

SET FOREIGN_KEY_CHECKS = 1;

-- =============================================================================
-- 1. brands
-- =============================================================================
CREATE TABLE `brands` (
    `id`          BIGINT        NOT NULL AUTO_INCREMENT,
    `name`        VARCHAR(100)  NOT NULL,
    `slug`        VARCHAR(150)  NULL,
    `logo_url`    VARCHAR(500)  NULL,
    `description` TEXT          NULL,
    `country`     VARCHAR(100)  NULL,
    `active`      TINYINT       NOT NULL DEFAULT 1,
    `created_at`  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`  TIMESTAMP     NULL     ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `pk_brands`      PRIMARY KEY (`id`),
    CONSTRAINT `uq_brands_slug` UNIQUE (`slug`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Registered product brands';

-- =============================================================================
-- 2. categories  (self-referencing tree)
-- =============================================================================
CREATE TABLE `categories` (
    `id`                 BIGINT       NOT NULL AUTO_INCREMENT,
    `name`               VARCHAR(100) NOT NULL,
    `slug`               VARCHAR(150) NOT NULL,
    `description`        TEXT         NULL,
    `image_url`          VARCHAR(500) NULL,
    `parent_category_id` BIGINT       NULL,
    `sort_order`         INT          NOT NULL DEFAULT 0,
    `active`             TINYINT      NOT NULL DEFAULT 1,
    `created_at`         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`         TIMESTAMP    NULL     ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `pk_categories`      PRIMARY KEY (`id`),
    CONSTRAINT `uq_categories_slug` UNIQUE (`slug`),
    CONSTRAINT `fk_categories_parent`
        FOREIGN KEY (`parent_category_id`)
        REFERENCES `categories` (`id`)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Product category tree (self-referencing)';

-- =============================================================================
-- 3. products
-- =============================================================================
CREATE TABLE `products` (
    `id`                BIGINT          NOT NULL AUTO_INCREMENT,
    `name`              VARCHAR(300)    NOT NULL,
    `slug`              VARCHAR(350)    NOT NULL,
    `sku`               VARCHAR(100)    NOT NULL,
    `description`       TEXT            NULL,
    `short_description` VARCHAR(500)    NULL,
    `brand_id`          BIGINT          NULL,
    `category_id`       BIGINT          NULL,
    `regular_price`     DECIMAL(10, 2)  NOT NULL,
    `sale_price`        DECIMAL(10, 2)  NULL,
    `discount_percent`  INT             NULL,
    `main_image_url`    VARCHAR(500)    NULL,
    `image_urls`        TEXT            NULL COMMENT 'Comma-separated or JSON array of additional image URLs',
    `specifications`    TEXT            NULL COMMENT 'JSON object of product technical specifications',
    `ram`               VARCHAR(50)     NULL,
    `storage`           VARCHAR(50)     NULL,
    `processor`         VARCHAR(200)    NULL,
    `screen_size`       VARCHAR(50)     NULL,
    `color`             VARCHAR(100)    NULL,
    `connectivity`      VARCHAR(200)    NULL,
    `weight`            VARCHAR(50)     NULL,
    `featured`          TINYINT         NOT NULL DEFAULT 0,
    `active`            TINYINT         NOT NULL DEFAULT 1,
    `total_ratings`     INT             NOT NULL DEFAULT 0,
    `average_rating`    DECIMAL(3, 2)   NOT NULL DEFAULT 0.00,
    `view_count`        BIGINT          NOT NULL DEFAULT 0,
    `created_at`        TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`        TIMESTAMP       NULL     ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `pk_products`      PRIMARY KEY (`id`),
    CONSTRAINT `uq_products_slug` UNIQUE (`slug`),
    CONSTRAINT `uq_products_sku`  UNIQUE (`sku`),
    CONSTRAINT `fk_products_brand`
        FOREIGN KEY (`brand_id`)
        REFERENCES `brands` (`id`)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT `fk_products_category`
        FOREIGN KEY (`category_id`)
        REFERENCES `categories` (`id`)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Product catalogue';

-- =============================================================================
-- 4. inventory
-- =============================================================================
CREATE TABLE `inventory` (
    `id`                  BIGINT       NOT NULL AUTO_INCREMENT,
    `product_id`          BIGINT       NOT NULL,
    `stock_quantity`      INT          NOT NULL DEFAULT 0,
    `reserved_quantity`   INT          NOT NULL DEFAULT 0,
    `reorder_level`       INT          NOT NULL DEFAULT 10,
    `warehouse_location`  VARCHAR(200) NULL,
    `last_restocked_at`   TIMESTAMP    NULL,
    `updated_at`          TIMESTAMP    NULL     ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `pk_inventory`            PRIMARY KEY (`id`),
    CONSTRAINT `uq_inventory_product_id` UNIQUE (`product_id`),
    CONSTRAINT `fk_inventory_product`
        FOREIGN KEY (`product_id`)
        REFERENCES `products` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Stock levels per product';

-- =============================================================================
-- 5. customers
-- =============================================================================
CREATE TABLE `customers` (
    `id`                BIGINT       NOT NULL AUTO_INCREMENT,
    `first_name`        VARCHAR(100) NOT NULL,
    `last_name`         VARCHAR(100) NOT NULL,
    `email`             VARCHAR(255) NOT NULL,
    `password`          VARCHAR(255) NOT NULL,
    `phone`             VARCHAR(15)  NULL,
    `role`              VARCHAR(50)  NOT NULL DEFAULT 'ROLE_CUSTOMER',
    `profile_image_url` VARCHAR(500) NULL,
    `date_of_birth`     DATE         NULL,
    `gender`            VARCHAR(20)  NULL,
    `active`            TINYINT      NOT NULL DEFAULT 1,
    `email_verified`    TINYINT      NOT NULL DEFAULT 0,
    `created_at`        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`        TIMESTAMP    NULL     ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `pk_customers`       PRIMARY KEY (`id`),
    CONSTRAINT `uq_customers_email` UNIQUE (`email`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Registered store customers and staff';

-- =============================================================================
-- 6. addresses
-- =============================================================================
CREATE TABLE `addresses` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT,
    `customer_id`   BIGINT       NOT NULL,
    `full_name`     VARCHAR(200) NOT NULL,
    `phone`         VARCHAR(15)  NOT NULL,
    `address_line1` VARCHAR(300) NOT NULL,
    `address_line2` VARCHAR(300) NULL,
    `city`          VARCHAR(100) NOT NULL,
    `state`         VARCHAR(100) NOT NULL,
    `pincode`       VARCHAR(20)  NOT NULL,
    `country`       VARCHAR(100) NOT NULL DEFAULT 'India',
    `address_type`  VARCHAR(20)  NOT NULL DEFAULT 'HOME',
    `is_default`    TINYINT      NOT NULL DEFAULT 0,
    `created_at`    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `pk_addresses` PRIMARY KEY (`id`),
    CONSTRAINT `fk_addresses_customer`
        FOREIGN KEY (`customer_id`)
        REFERENCES `customers` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Customer delivery and billing addresses';

-- =============================================================================
-- 7. coupons
-- =============================================================================
CREATE TABLE `coupons` (
    `id`                  BIGINT         NOT NULL AUTO_INCREMENT,
    `code`                VARCHAR(50)    NOT NULL,
    `description`         VARCHAR(500)   NULL,
    `discount_type`       VARCHAR(20)    NOT NULL COMMENT 'PERCENT | FIXED',
    `discount_value`      DECIMAL(10, 2) NOT NULL,
    `minimum_order_value` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    `maximum_discount`    DECIMAL(10, 2) NULL,
    `usage_limit`         INT            NULL,
    `used_count`          INT            NOT NULL DEFAULT 0,
    `valid_from`          TIMESTAMP      NULL,
    `valid_to`            TIMESTAMP      NULL,
    `active`              TINYINT        NOT NULL DEFAULT 1,
    `created_at`          TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `pk_coupons`      PRIMARY KEY (`id`),
    CONSTRAINT `uq_coupons_code` UNIQUE (`code`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Promotional discount coupons';

-- =============================================================================
-- 8. carts
-- =============================================================================
CREATE TABLE `carts` (
    `id`              BIGINT         NOT NULL AUTO_INCREMENT,
    `customer_id`     BIGINT         NULL,
    `session_id`      VARCHAR(200)   NULL,
    `coupon_code`     VARCHAR(50)    NULL,
    `discount_amount` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    `created_at`      TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`      TIMESTAMP      NULL     ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `pk_carts`              PRIMARY KEY (`id`),
    CONSTRAINT `uq_carts_customer_id`  UNIQUE (`customer_id`),
    CONSTRAINT `uq_carts_session_id`   UNIQUE (`session_id`),
    CONSTRAINT `fk_carts_customer`
        FOREIGN KEY (`customer_id`)
        REFERENCES `customers` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Shopping carts (persisted + guest)';

-- =============================================================================
-- 9. cart_entries
-- =============================================================================
CREATE TABLE `cart_entries` (
    `id`         BIGINT         NOT NULL AUTO_INCREMENT,
    `cart_id`    BIGINT         NOT NULL,
    `product_id` BIGINT         NOT NULL,
    `quantity`   INT            NOT NULL DEFAULT 1,
    `unit_price` DECIMAL(10, 2) NULL,
    `added_at`   TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `pk_cart_entries`                   PRIMARY KEY (`id`),
    CONSTRAINT `uq_cart_entries_cart_product`       UNIQUE (`cart_id`, `product_id`),
    CONSTRAINT `fk_cart_entries_cart`
        FOREIGN KEY (`cart_id`)
        REFERENCES `carts` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT `fk_cart_entries_product`
        FOREIGN KEY (`product_id`)
        REFERENCES `products` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Line items in a shopping cart';

-- =============================================================================
-- 10. wishlists
-- =============================================================================
CREATE TABLE `wishlists` (
    `id`          BIGINT    NOT NULL AUTO_INCREMENT,
    `customer_id` BIGINT    NOT NULL,
    `product_id`  BIGINT    NOT NULL,
    `added_at`    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `pk_wishlists`                      PRIMARY KEY (`id`),
    CONSTRAINT `uq_wishlists_customer_product`      UNIQUE (`customer_id`, `product_id`),
    CONSTRAINT `fk_wishlists_customer`
        FOREIGN KEY (`customer_id`)
        REFERENCES `customers` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT `fk_wishlists_product`
        FOREIGN KEY (`product_id`)
        REFERENCES `products` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Customer product wishlists';

-- =============================================================================
-- 11. orders
-- =============================================================================
CREATE TABLE `orders` (
    `id`                  BIGINT         NOT NULL AUTO_INCREMENT,
    `order_code`          VARCHAR(50)    NOT NULL,
    `customer_id`         BIGINT         NOT NULL,
    `shipping_address_id` BIGINT         NULL,
    `billing_address_id`  BIGINT         NULL,
    `order_status`        VARCHAR(50)    NOT NULL DEFAULT 'PENDING',
    `payment_status`      VARCHAR(50)    NOT NULL DEFAULT 'PENDING',
    `payment_method`      VARCHAR(50)    NULL,
    `subtotal`            DECIMAL(10, 2) NULL,
    `discount_amount`     DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    `shipping_charges`    DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    `total_amount`        DECIMAL(10, 2) NOT NULL,
    `coupon_code`         VARCHAR(50)    NULL,
    `tracking_number`     VARCHAR(100)   NULL,
    `estimated_delivery`  DATE           NULL,
    `placed_at`           TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`          TIMESTAMP      NULL     ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `pk_orders`           PRIMARY KEY (`id`),
    CONSTRAINT `uq_orders_code`      UNIQUE (`order_code`),
    CONSTRAINT `fk_orders_customer`
        FOREIGN KEY (`customer_id`)
        REFERENCES `customers` (`id`)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT `fk_orders_shipping_addr`
        FOREIGN KEY (`shipping_address_id`)
        REFERENCES `addresses` (`id`)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT `fk_orders_billing_addr`
        FOREIGN KEY (`billing_address_id`)
        REFERENCES `addresses` (`id`)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Customer orders';

-- =============================================================================
-- 12. order_entries
-- =============================================================================
CREATE TABLE `order_entries` (
    `id`                BIGINT         NOT NULL AUTO_INCREMENT,
    `order_id`          BIGINT         NOT NULL,
    `product_id`        BIGINT         NULL COMMENT 'Nullable to survive product deletion',
    `quantity`          INT            NOT NULL,
    `unit_price`        DECIMAL(10, 2) NOT NULL,
    `total_price`       DECIMAL(10, 2) NOT NULL,
    `product_name`      VARCHAR(300)   NULL COMMENT 'Snapshot of name at time of order',
    `product_image_url` VARCHAR(500)   NULL COMMENT 'Snapshot of image at time of order',
    CONSTRAINT `pk_order_entries` PRIMARY KEY (`id`),
    CONSTRAINT `fk_order_entries_order`
        FOREIGN KEY (`order_id`)
        REFERENCES `orders` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT `fk_order_entries_product`
        FOREIGN KEY (`product_id`)
        REFERENCES `products` (`id`)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Line items within an order';

-- =============================================================================
-- 13. reviews
-- =============================================================================
CREATE TABLE `reviews` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT,
    `product_id`  BIGINT       NOT NULL,
    `customer_id` BIGINT       NOT NULL,
    `rating`      INT          NOT NULL,
    `title`       VARCHAR(200) NULL,
    `comment`     TEXT         NULL,
    `verified`    TINYINT      NOT NULL DEFAULT 0 COMMENT '1 = verified purchase',
    `approved`    TINYINT      NOT NULL DEFAULT 1,
    `created_at`  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `pk_reviews`                   PRIMARY KEY (`id`),
    CONSTRAINT `uq_reviews_product_customer`   UNIQUE (`product_id`, `customer_id`),
    CONSTRAINT `chk_reviews_rating`            CHECK (`rating` BETWEEN 1 AND 5),
    CONSTRAINT `fk_reviews_product`
        FOREIGN KEY (`product_id`)
        REFERENCES `products` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT `fk_reviews_customer`
        FOREIGN KEY (`customer_id`)
        REFERENCES `customers` (`id`)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Customer product reviews and ratings';

-- =============================================================================
-- INDEXES
-- =============================================================================

-- brands
CREATE INDEX `idx_brands_active`  ON `brands` (`active`);
CREATE INDEX `idx_brands_country` ON `brands` (`country`);

-- categories
CREATE INDEX `idx_categories_parent`  ON `categories` (`parent_category_id`);
CREATE INDEX `idx_categories_active`  ON `categories` (`active`);
CREATE INDEX `idx_categories_sort`    ON `categories` (`sort_order`);

-- products
CREATE INDEX `idx_products_brand`          ON `products` (`brand_id`);
CREATE INDEX `idx_products_category`       ON `products` (`category_id`);
CREATE INDEX `idx_products_featured`       ON `products` (`featured`);
CREATE INDEX `idx_products_active`         ON `products` (`active`);
CREATE INDEX `idx_products_sale_price`     ON `products` (`sale_price`);
CREATE INDEX `idx_products_avg_rating`     ON `products` (`average_rating`);
CREATE INDEX `idx_products_view_count`     ON `products` (`view_count`);
CREATE INDEX `idx_products_created_at`     ON `products` (`created_at`);
CREATE FULLTEXT INDEX `idx_products_fts`   ON `products` (`name`, `short_description`);

-- inventory
CREATE INDEX `idx_inventory_stock`   ON `inventory` (`stock_quantity`);

-- customers
CREATE INDEX `idx_customers_role`        ON `customers` (`role`);
CREATE INDEX `idx_customers_active`      ON `customers` (`active`);
CREATE INDEX `idx_customers_created_at`  ON `customers` (`created_at`);

-- addresses
CREATE INDEX `idx_addresses_customer`     ON `addresses` (`customer_id`);
CREATE INDEX `idx_addresses_is_default`   ON `addresses` (`is_default`);

-- coupons
CREATE INDEX `idx_coupons_active`      ON `coupons` (`active`);
CREATE INDEX `idx_coupons_valid_to`    ON `coupons` (`valid_to`);

-- carts
CREATE INDEX `idx_carts_updated_at` ON `carts` (`updated_at`);

-- cart_entries
CREATE INDEX `idx_cart_entries_cart`    ON `cart_entries` (`cart_id`);
CREATE INDEX `idx_cart_entries_product` ON `cart_entries` (`product_id`);

-- wishlists
CREATE INDEX `idx_wishlists_customer` ON `wishlists` (`customer_id`);
CREATE INDEX `idx_wishlists_product`  ON `wishlists` (`product_id`);

-- orders
CREATE INDEX `idx_orders_customer`       ON `orders` (`customer_id`);
CREATE INDEX `idx_orders_status`         ON `orders` (`order_status`);
CREATE INDEX `idx_orders_payment_status` ON `orders` (`payment_status`);
CREATE INDEX `idx_orders_placed_at`      ON `orders` (`placed_at`);

-- order_entries
CREATE INDEX `idx_order_entries_order`   ON `order_entries` (`order_id`);
CREATE INDEX `idx_order_entries_product` ON `order_entries` (`product_id`);

-- reviews
CREATE INDEX `idx_reviews_product`   ON `reviews` (`product_id`);
CREATE INDEX `idx_reviews_customer`  ON `reviews` (`customer_id`);
CREATE INDEX `idx_reviews_rating`    ON `reviews` (`rating`);
CREATE INDEX `idx_reviews_approved`  ON `reviews` (`approved`);

-- =============================================================================
-- End of schema.sql
-- =============================================================================
