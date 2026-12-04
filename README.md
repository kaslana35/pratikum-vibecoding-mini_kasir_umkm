# Kasir Mini UMKM

> Judul aplikasi dan header struk mengikuti modul praktikum: **Kasir Mini UMKM** dan **KEDAI & WARUNG UMKM LOKAL**.

Aplikasi kasir sederhana untuk UMKM. Dibangun dengan Flutter. Data produk dan transaksi disimpan lokal di SQLite, struk dicetak sebagai PDF thermal 80 mm, dan riwayat transaksi bisa dilihat serta dicetak ulang.

## Fitur

- Daftar produk dengan pencarian dan filter kategori.
- Keranjang dengan batas stok dan kembalian dihitung otomatis.
- CRUD produk: tambah, edit (termasuk stok), dan hapus lewat dialog/menu kartu produk.
- Peringatan stok menipis (≤ 5) dan label stok habis.
- Metode pembayaran Tunai, Transfer, dan QRIS.
- Penyimpanan transaksi dan stok ke SQLite dalam satu transaksi (atomik).
- Cetak atau bagikan struk PDF thermal 80 mm dengan font monospace courier, garis pemisah, alamat, telepon, dan metode bayar.
- Data awal 5 produk berasal dari `KasirService.ambilKatalogAwal()` sesuai modul praktikum.
- Riwayat transaksi dengan filter periode, ringkasan total, empty state, dan cetak ulang struk.
- Ekspor seluruh data (produk + transaksi) ke file JSON melalui menu Bagikan.
- Omzet hari ini dihitung dari transaksi tersimpan.

## Menjalankan

Target utama adalah Android. Pastikan perangkat terhubung dengan USB debugging aktif.

```bash
flutter pub get
flutter devices
flutter run -d <device_id>
```

## Menjalankan test

```bash
flutter test
flutter analyze
```

## Catatan

- Database dibuat saat aplikasi pertama dibuka. Skema saat ini versi 4.
- Tabel transaksi punya index pada kolom tanggal agar query omzet dan riwayat tetap cepat.
- Ekspor data belum disertai fitur impor/pemulihan.
- Nama toko, format struk, dan warna tema memakai Material 3 dengan `Colors.indigo`.
- `sqflite_common_ffi` sengaja tidak dipakai karena target aplikasi hanya Android.
