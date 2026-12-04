import 'package:kasir_umkm/models/item_keranjang.dart';
import 'package:kasir_umkm/models/produk.dart';

class KasirService {
  static const String namaToko = 'KEDAI & WARUNG UMKM LOKAL';
  static const String alamatToko = 'Jl. Pasar No. 12, Kecamatan Pusat';
  static const String teleponToko = '0812-3456-7890';
  static const int batasStokMenipis = 5;

  static const List<String> daftarMetodePembayaran = [
    'Tunai',
    'Transfer',
    'QRIS',
  ];

  static List<Produk> ambilKatalogAwal() {
    return const [
      Produk(id: 'p1', nama: 'Kopi Susu Gula Aren', kategori: 'Minuman', harga: 15000, stok: 10),
      Produk(id: 'p2', nama: 'Roti Bakar Cokelat', kategori: 'Makanan', harga: 12000, stok: 8),
      Produk(id: 'p3', nama: 'Es Teh Manis', kategori: 'Minuman', harga: 5000, stok: 20),
      Produk(id: 'p4', nama: 'Nasi Goreng Spesial', kategori: 'Makanan', harga: 18000, stok: 5),
      Produk(id: 'p5', nama: 'Keripik Singkong', kategori: 'Camilan', harga: 8000, stok: 2),
    ];
  }

  static int hitungTotal(Iterable<ItemKeranjang> items) =>
      items.fold(0, (nilai, item) => nilai + item.subtotal);

  static String formatRupiah(int nominal) {
    final digit = nominal.abs().toString();
    final hasil = StringBuffer();

    for (var i = 0; i < digit.length; i++) {
      if (i > 0 && (digit.length - i) % 3 == 0) {
        hasil.write('.');
      }
      hasil.write(digit[i]);
    }

    return '${nominal < 0 ? '-' : ''}Rp $hasil';
  }

  static int? parseUangBayar(String? value) {
    if (value == null) return null;

    final teks = value.trim();
    if (!RegExp(r'^\d+(\.\d{3})*$').hasMatch(teks)) return null;

    return int.tryParse(teks.replaceAll('.', ''));
  }

  static String? validasiUangBayar(String? value, int totalBelanja) {
    if (value == null || value.trim().isEmpty) {
      return 'Uang bayar wajib diisi';
    }

    final uangBayar = parseUangBayar(value);
    if (uangBayar == null) {
      return 'Uang bayar harus berupa angka';
    }
    if (uangBayar < totalBelanja) {
      return 'Uang bayar kurang dari total tagihan';
    }

    return null;
  }
}
