import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_umkm/models/item_keranjang.dart';
import 'package:kasir_umkm/models/produk.dart';

void main() {
  group('Produk', () {
    const produk = Produk(
      id: 'p1',
      nama: 'Kopi Susu Gula Aren',
      kategori: 'Minuman',
      harga: 15000,
      stok: 10,
    );

    test('copyWith membuat objek baru tanpa mengubah objek asli', () {
      final hasil = produk.copyWith(stok: 9);

      expect(hasil.stok, 9);
      expect(produk.stok, 10);
      expect(hasil.nama, produk.nama);
    });

    test('fromMap dan toMap bersifat balik', () {
      final peta = produk.toMap();
      final hasil = Produk.fromMap(peta);

      expect(peta, {
        'id': 'p1',
        'nama': 'Kopi Susu Gula Aren',
        'kategori': 'Minuman',
        'harga': 15000,
        'stok': 10,
      });
      expect(hasil.toMap(), peta);
    });

    test('fromMap menerima harga teks dan stok desimal', () {
      final hasil = Produk.fromMap({
        'id': 'p1',
        'nama': 'Kopi',
        'kategori': 'Minuman',
        'harga': '15000',
        'stok': 5.0,
      });

      expect(hasil.harga, 15000);
      expect(hasil.stok, 5);
    });

    test('fromMap mengganti nilai null dengan kosong atau nol', () {
      final hasil = Produk.fromMap({
        'id': null,
        'nama': null,
        'kategori': null,
        'harga': null,
        'stok': null,
      });

      expect(hasil.id, '');
      expect(hasil.harga, 0);
      expect(hasil.stok, 0);
    });
  });

  group('ItemKeranjang', () {
    const item = ItemKeranjang(
      produk: Produk(
        id: 'p2',
        nama: 'Roti Bakar Cokelat',
        kategori: 'Makanan',
        harga: 12000,
        stok: 8,
      ),
      jumlah: 3,
    );

    test('subtotal adalah harga dikali jumlah', () {
      expect(item.subtotal, 36000);
    });

    test('copyWith mengubah jumlah dan mempertahankan produk', () {
      final hasil = item.copyWith(jumlah: 2);

      expect(hasil.jumlah, 2);
      expect(hasil.produk, item.produk);
      expect(item.jumlah, 3);
    });
  });
}
