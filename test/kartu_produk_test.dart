import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_umkm/models/produk.dart';
import 'package:kasir_umkm/widgets/kartu_produk.dart';

void main() {
  final produk = Produk(
    id: 'p1',
    nama: 'Kopi Susu Gula Aren',
    kategori: 'Minuman',
    harga: 15000,
    stok: 10,
  );

  testWidgets('KartuProduk menampilkan nama, kategori, harga, dan sisa stok',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: KartuProduk(
          produk: produk,
          jumlahDiKeranjang: 2,
          onTambah: () {},
          onKurang: () {},
        ),
      ),
    ));

    expect(find.text('Kopi Susu Gula Aren'), findsOneWidget);
    expect(find.text('Minuman'), findsOneWidget);
    expect(find.text('Rp 15.000'), findsOneWidget);
    expect(find.text('Sisa 10'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('tombol tambah memanggil onTambah', (tester) async {
    var dipanggil = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: KartuProduk(
          produk: produk,
          jumlahDiKeranjang: 0,
          onTambah: () => dipanggil++,
          onKurang: () {},
        ),
      ),
    ));

    await tester.tap(find.byIcon(Icons.add));
    expect(dipanggil, 1);
  });

  testWidgets('stok habis menampilkan label merah dan menonaktifkan tombol tambah',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: KartuProduk(
          produk: produk.copyWith(stok: 0),
          jumlahDiKeranjang: 0,
          onTambah: () {},
          onKurang: () {},
        ),
      ),
    ));

    expect(find.text('Stok Habis'), findsOneWidget);
    expect(find.text('Sisa 0'), findsNothing);
    final tombol = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.add),
    );
    expect(tombol.onPressed, isNull);
  });

  testWidgets('tombol tambah nonaktif saat keranjang mencapai batas stok',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: KartuProduk(
          produk: produk.copyWith(stok: 2),
          jumlahDiKeranjang: 2,
          onTambah: () {},
          onKurang: () {},
        ),
      ),
    ));

    final tombol = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.add),
    );
    expect(tombol.onPressed, isNull);
  });
}
