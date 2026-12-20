# Dapur Rumahan

Aplikasi Flutter untuk membantu UMKM kuliner mengelola pre-order dari sisi penjual.

## Fitur

- Daftar akun dan masuk menggunakan Firebase Authentication.
- Beranda menampilkan jumlah pesanan hari ini, jumlah pesanan menunggu, sisa kuota, dan pesanan menunggu terbaru.
- Mengelola menu: tambah, ubah, dan hapus nama, harga, kuota, serta foto opsional.
- Mengambil foto menu atau foto profil toko dari kamera maupun galeri. Foto bersifat opsional, dikompres, lalu disimpan sebagai base64 di Firestore.
- Menolak foto yang berukuran lebih dari 300 KB sebelum disimpan agar dokumen tetap jauh di bawah batas 1 MiB Firestore.
- Mengatur status pre-order toko.
- Melihat pesanan dari Firestore, memfilter berdasarkan status, serta memperbarui atau menolak pesanan.
- Menampilkan foto menu pada detail pesanan jika data item pesanan memiliki `imageUrl`; jika tidak, ditampilkan ikon makanan.
- Rekap penghasilan otomatis dari pesanan berstatus selesai (per hari dan per bulan, dengan rincian per menu), juga ringkasan di beranda.
- Pesan WhatsApp siap kirim untuk pembeli, menyesuaikan status pesanan.
- Menyimpan cache menu di SQLite pada platform yang didukung.
- Menampilkan notifikasi lokal untuk pesanan baru setelah data awal dimuat dan setelah status pesanan diperbarui. Notifikasi ini bukan push notification jarak jauh.

Aplikasi ini belum menyediakan katalog atau checkout pembeli. Pesanan yang tampil harus sudah tersedia di koleksi Firestore `orders`.

## Teknologi

- Flutter dan Dart
- GetX
- Firebase Authentication, Cloud Firestore, dan Firebase Messaging
- SQLite melalui `sqflite`
- `image_picker` untuk kamera dan galeri
- `flutter_local_notifications` untuk notifikasi lokal

Foto disimpan sebagai string base64 di dokumen Firestore karena Firebase Storage memerlukan paket Blaze. Aplikasi membatasi ukuran foto sebelum penyimpanan agar dokumen tidak mendekati batas 1 MiB Firestore.

## Struktur `lib/`

| Folder | Kegunaan |
|---|---|
| `app/data/models/` | Model menu dan pesanan |
| `app/data/services/` | Akses Firebase, autentikasi, cache SQLite, pemilih foto, dan notifikasi |
| `app/controllers/` | Logika aplikasi dan state GetX |
| `app/views/` | Halaman dan widget antarmuka |
| `app/bindings/` | Pendaftaran service dan controller |
| `app/routes/` | Nama rute dan daftar halaman |
| `app/theme/` | Tema aplikasi |
| `app/utils/` | Validator dan pemetaan pesan error |

## Menjalankan aplikasi

1. Pasang dependensi:

   ```sh
   flutter pub get
   ```

2. Untuk memakai proyek Firebase sendiri, jalankan `flutterfire configure` dan pilih platform yang digunakan. Aktifkan Firebase Authentication (Email/Password) dan Cloud Firestore.
3. Terbitkan rules dari root proyek menggunakan Firebase CLI:

   ```sh
   firebase deploy --only firestore:rules
   ```

4. Jalankan aplikasi:

   ```sh
   flutter run
   ```

5. Untuk membuat APK rilis:

   ```sh
   flutter build apk --release
   ```

## Menjalankan tes

```sh
flutter test
```

## Tangkapan layar

![Halaman masuk](docs/screenshots/login.png)

![Beranda](docs/screenshots/home.png)

![Menu](docs/screenshots/menu.png)

![Pesanan](docs/screenshots/orders.png)
