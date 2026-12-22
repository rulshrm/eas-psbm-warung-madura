-- Instalasi baru: jalankan setelah migrations/000_warung_madura_core.sql.
-- Membuat tabel pesanan, detail pesanan, quote ongkir, dan pengiriman yang
-- dipakai checkout, riwayat, invoice, dan pembayaran Midtrans.
-- Jangan jalankan migrations/001_midtrans_payment.sql setelah file ini;
-- migrasi 001 hanya untuk database lama yang tabel orders-nya sudah ada
-- sebelum kolom pembayaran ditambahkan.

USE warung_madura_db;

CREATE TABLE IF NOT EXISTS orders (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id INT UNSIGNED NULL,
  order_code VARCHAR(50) NOT NULL,
  customer_name VARCHAR(150) NOT NULL,
  customer_email VARCHAR(190) NOT NULL,
  customer_phone VARCHAR(25) NOT NULL,
  shipping_address TEXT NOT NULL,
  total_amount DECIMAL(14,2) UNSIGNED NOT NULL DEFAULT 0,
  payment_method VARCHAR(40) NOT NULL DEFAULT 'Midtrans',
  status VARCHAR(50) NOT NULL DEFAULT 'Menunggu Pembayaran',
  payment_status VARCHAR(30) NOT NULL DEFAULT 'unpaid',
  snap_token VARCHAR(255) NULL,
  snap_redirect_url TEXT NULL,
  transaction_id VARCHAR(100) NULL,
  payment_type VARCHAR(50) NULL,
  paid_at DATETIME NULL,
  payment_expires_at DATETIME NULL,
  stock_released_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_orders_order_code (order_code),
  UNIQUE KEY uq_orders_transaction_id (transaction_id),
  KEY idx_orders_user_created (user_id, created_at),
  CONSTRAINT fk_orders_user
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS order_items (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id INT UNSIGNED NOT NULL,
  product_id INT UNSIGNED NULL,
  product_name VARCHAR(190) NOT NULL,
  price DECIMAL(12,2) UNSIGNED NOT NULL DEFAULT 0,
  quantity INT UNSIGNED NOT NULL DEFAULT 1,
  subtotal DECIMAL(14,2) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_order_items_order (order_id),
  KEY idx_order_items_product (product_id),
  CONSTRAINT fk_order_items_order
    FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
  CONSTRAINT fk_order_items_product
    FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS wm_quotes (
  quote_id CHAR(48) NOT NULL,
  user_id INT UNSIGNED NOT NULL,
  fingerprint CHAR(64) NOT NULL,
  rates JSON NOT NULL,
  expires_at DATETIME NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (quote_id),
  KEY idx_wm_quotes_user (user_id),
  KEY idx_wm_quotes_expires (expires_at),
  CONSTRAINT fk_wm_quotes_user
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS wm_shipping (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id INT UNSIGNED NOT NULL,
  user_id INT UNSIGNED NULL,
  origin INT NOT NULL,
  destination INT NOT NULL,
  destination_label VARCHAR(500) NOT NULL,
  weight_grams INT UNSIGNED NOT NULL DEFAULT 100,
  courier VARCHAR(40) NOT NULL,
  service VARCHAR(100) NOT NULL,
  etd VARCHAR(50) NULL,
  shipping_cost DECIMAL(14,2) UNSIGNED NOT NULL DEFAULT 0,
  subtotal DECIMAL(14,2) UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_wm_shipping_order (order_id),
  KEY idx_wm_shipping_user (user_id),
  CONSTRAINT fk_wm_shipping_order
    FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
  CONSTRAINT fk_wm_shipping_user
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
