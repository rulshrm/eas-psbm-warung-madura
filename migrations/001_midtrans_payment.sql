-- Jalankan satu kali setelah backup database warung_madura_db.
-- Menambah kepemilikan pesanan dan metadata pembayaran tanpa menghapus data lama.
ALTER TABLE orders
  ADD COLUMN user_id INT NULL AFTER id,
  ADD COLUMN payment_status VARCHAR(30) NOT NULL DEFAULT 'unpaid' AFTER status,
  ADD COLUMN snap_token VARCHAR(255) NULL AFTER payment_status,
  ADD COLUMN snap_redirect_url TEXT NULL AFTER snap_token,
  ADD COLUMN transaction_id VARCHAR(100) NULL AFTER snap_redirect_url,
  ADD COLUMN payment_type VARCHAR(50) NULL AFTER transaction_id,
  ADD COLUMN paid_at DATETIME NULL AFTER payment_type,
  ADD COLUMN payment_expires_at DATETIME NULL AFTER paid_at,
  ADD COLUMN stock_released_at DATETIME NULL AFTER payment_expires_at,
  ADD INDEX idx_orders_user_created (user_id, created_at),
  ADD UNIQUE KEY uq_orders_transaction_id (transaction_id);

-- Kaitkan pesanan lama ke akun berdasarkan email yang tersimpan.
UPDATE orders o JOIN users u ON LOWER(u.email)=LOWER(o.customer_email)
SET o.user_id=u.id WHERE o.user_id IS NULL;

-- Pesanan lama yang belum mempunyai metadata pembayaran.
UPDATE orders SET payment_status =
  CASE WHEN status IN ('Selesai','Diproses','Dikirim') THEN 'settlement'
       ELSE 'unpaid' END
WHERE payment_status='unpaid';

-- Tambahkan foreign key setelah backfill. Baris lama tanpa akun tetap NULL.
ALTER TABLE orders ADD CONSTRAINT fk_orders_user
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL;
