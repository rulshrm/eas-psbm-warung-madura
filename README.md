# Warung Madura

> Tugas EAS mata kuliah **Pengembangan Sistem Berbasis Mobile** â€” aplikasi
> e-commerce berbasis mobile dengan registrasi dan login (REST API), CRUD
> barang, ongkos kirim RajaOngkir, pembayaran Midtrans, riwayat pembelian,
> dan invoice.
Aplikasi Flutter untuk katalog dan pemesanan kebutuhan harian Warung Madura.
Fitur yang tersedia mencakup akun pelanggan, katalog produk, keranjang,
pengiriman, pembayaran, riwayat pesanan, dan invoice.

## Menjalankan aplikasi

1. Pasang dependensi Flutter dengan `flutter pub get`.
2. Jalankan Apache dan MySQL melalui XAMPP. Salin atau tautkan folder
   `warung_madura_api` ke `C:\xampp\htdocs\warung_madura_api`.
3. Buat database baru dengan mengimpor `migrations/000_warung_madura_core.sql`
   melalui phpMyAdmin.
   Untuk instalasi baru, lanjutkan dengan mengimpor
   `migrations/003_orders_shipping.sql` agar tabel pesanan, quote ongkir,
   dan pengiriman tersedia. Migrasi `001` hanya untuk database lama;
   jangan menjalankannya setelah migrasi `003`. Untuk memindahkan data dari database ATK lama, jalankan
   `migrations/002_migrate_atk_database.sql`, cocokkan jumlah baris pada kedua
   database, lalu hapus database lama hanya setelah datanya terverifikasi.
   Konfigurasi koneksi database berada di
   `warung_madura_api/config/database.php`. Belum ada akun bawaan; daftar akun
   dari aplikasi sebelum mencoba login.
4. Jalankan aplikasi dengan alamat API yang sesuai:

   ```powershell
   flutter run --dart-define=API_BASE=http://localhost/warung_madura_api
   ```

   Untuk emulator Android, gunakan `http://10.0.2.2/warung_madura_api`. Untuk
   perangkat fisik, gunakan alamat IP komputer yang menjalankan PHP API.
5. Tambahkan produk ke database/API dengan kategori `Sembako`, `Makanan`,
   `Minuman`, atau `Rumah Tangga` agar produk tampil pada kategori beranda.

Konfigurasi lokal pembayaran dan rahasia API tidak disertakan dalam arsip;
buat konfigurasi lokal sendiri sebelum mengaktifkan pembayaran.

## Konfigurasi kunci API lokal

Kunci API tidak disertakan dalam repo. Buat file konfigurasi lokal dari
contohnya, lalu isi kunci milik kelompok:

```powershell
Copy-Item warung_madura_api\config\rajaongkir.local.example.php warung_madura_api\config\rajaongkir.local.php
Copy-Item warung_madura_api\config\midtrans.local.example.php warung_madura_api\config\midtrans.local.php
```

Jika API dijalankan dari salinan di `C:\xampp\htdocs\warung_madura_api`,
salin juga kedua file `*.local.php` tersebut ke folder `config` pada salinan
di htdocs, karena server membaca konfigurasi dari folder yang dijalankan
Apache. Tanpa `rajaongkir.local.php` di folder tersebut, pencarian ongkir
gagal dengan pesan "API key RajaOngkir belum diatur di server".
