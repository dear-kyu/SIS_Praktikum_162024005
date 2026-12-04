# Toko CH — Tugas Akhir Week 7

Project Flutter untuk pengelolaan produk menggunakan REST API DummyJSON, Dio, Retrofit, dan JSON Serializable.

## Konfigurasi

- Base URL API: `https://dummyjson.com`
- Endpoint daftar produk: `GET /products?limit=4`
- Detail produk: `GET /products/{id}`
- Tambah produk: `POST /products/add`
- Edit produk: `PUT /products/{id}`
- Hapus produk: `DELETE /products/{id}`
- Device Preview: `device_preview: ^1.1.0`

## Menjalankan project

1. Pastikan Flutter SDK dan Android SDK sudah terpasang.
2. Buka folder project, lalu jalankan `flutter pub get`.
3. Jalankan `flutter pub run build_runner build --delete-conflicting-outputs` untuk membuat ulang file serializer dan Retrofit.
4. Jalankan aplikasi dengan `flutter run -d chrome` atau perangkat Android.

## Catatan DummyJSON

DummyJSON adalah API contoh. Request POST, PUT, dan DELETE disimulasikan oleh server dan tidak mengubah database permanen. Karena itu, hasil tambah, edit, dan hapus juga langsung diterapkan ke daftar produk lokal selama aplikasi berjalan.
