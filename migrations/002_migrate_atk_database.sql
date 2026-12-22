-- Import migrations/000_warung_madura_core.sql first.
-- This one-time migration copies existing account/catalog data to the new schema.
INSERT INTO warung_madura_db.users
  (id, name, email, phone, password, created_at)
SELECT id, name, email, phone, password, created_at
FROM atk_store_db.users;

INSERT INTO warung_madura_db.products
  (id, name, category, description, price, stock, image_url, created_at)
SELECT id, name, category, description, price, stock, image_url, created_at
FROM atk_store_db.products;

INSERT INTO warung_madura_db.wm_sessions (token_hash, user_id, expires_at)
SELECT token_hash, user_id, expires_at
FROM atk_store_db.atk_sessions;

INSERT INTO warung_madura_db.wm_cart (user_id, product_id, quantity)
SELECT user_id, product_id, quantity
FROM atk_store_db.atk_cart;

INSERT INTO warung_madura_db.wm_weights (product_id, grams)
SELECT product_id, grams
FROM atk_store_db.atk_weights;

-- Compare row counts in both schemas before dropping the old database.
