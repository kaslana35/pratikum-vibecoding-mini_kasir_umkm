import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_umkm/models/item_keranjang.dart';
import 'package:kasir_umkm/models/produk.dart';
import 'package:kasir_umkm/services/kasir_service.dart';

void main() {
  group('KasirService.ambilKatalogAwal', () {
    test('mengembalikan 5 produk UMKM sesuai modul', () {
      final katalog = KasirService.ambilKatalogAwal();

      expect(katalog, hasLength(5));
      expect(katalog[0].nama, 'Kopi Susu Gula Aren');
      expect(katalog[0].harga, 15000);
      expect(katalog[0].stok, 10);
      expect(katalog[1].nama, 'Roti Bakar Cokelat');
      expect(katalog[1].harga, 12000);
      expect(katalog[1].stok, 8);
      expect(katalog[2].nama, 'Es Teh Manis');
      expect(katalog[2].harga, 5000);
      expect(katalog[2].stok, 20);
      expect(katalog[3].nama, 'Nasi Goreng Spesial');
      expect(katalog[3].harga, 18000);
      expect(katalog[3].stok, 5);
      expect(katalog[4].nama, 'Keripik Singkong');
      expect(katalog[4].harga, 8000);
      expect(katalog[4].stok, 2);
    });
  });

  group('KasirService.hitungTotal', () {
    test('menjumlahkan subtotal semua item', () {
      final items = [
        ItemKeranjang(
          produk: const Produk(id: 'p1', nama: 'Kopi', kategori: 'Minuman', harga: 15000, stok: 10),
          jumlah: 2,
        ),
        ItemKeranjang(
          produk: const Produk(id: 'p2', nama: 'Teh', kategori: 'Minuman', harga: 5000, stok: 10),
          jumlah: 1,
        ),
      ];

      expect(KasirService.hitungTotal(items), 35000);
      expect(KasirService.hitungTotal([]), 0);
    });
  });

  group('KasirService.formatRupiah', () {
    test('memformat angka menjadi Rupiah dengan pemisah ribuan', () {
      expect(KasirService.formatRupiah(0), 'Rp 0');
      expect(KasirService.formatRupiah(15000), 'Rp 15.000');
      expect(KasirService.formatRupiah(1500000), 'Rp 1.500.000');
    });
  });

  group('KasirService.parseUangBayar', () {
    test('menerima digit polos dan ribuan yang dikelompokkan benar', () {
      expect(KasirService.parseUangBayar('15000'), 15000);
      expect(KasirService.parseUangBayar('15.000'), 15000);
      expect(KasirService.parseUangBayar('1.500.000'), 1500000);
    });

    test('menolak format angka yang tidak valid', () {
      expect(KasirService.parseUangBayar('5000.0'), isNull);
      expect(KasirService.parseUangBayar('50.00'), isNull);
      expect(KasirService.parseUangBayar('1.2.3'), isNull);
      expect(KasirService.parseUangBayar('abc'), isNull);
    });
  });

  group('KasirService.validasiUangBayar', () {
    const total = 27000;

    test('mengembalikan null untuk uang bayar yang cukup', () {
      expect(KasirService.validasiUangBayar('27000', total), isNull);
      expect(KasirService.validasiUangBayar('30.000', total), isNull);
    });

    test('menolak angka dengan format desimal yang tidak valid', () {
      expect(KasirService.validasiUangBayar('5000.0', total), isNotNull);
    });

    test('menolak input kosong', () {
      expect(KasirService.validasiUangBayar('', total), isNotNull);
      expect(KasirService.validasiUangBayar(null, total), isNotNull);
    });

    test('menolak input bukan angka', () {
      expect(KasirService.validasiUangBayar('abc', total), isNotNull);
    });

    test('menolak uang bayar lebih kecil dari total tagihan', () {
      expect(KasirService.validasiUangBayar('26000', total), isNotNull);
    });
  });
}
