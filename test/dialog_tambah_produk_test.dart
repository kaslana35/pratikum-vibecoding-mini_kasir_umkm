import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_umkm/models/produk.dart';
import 'package:kasir_umkm/widgets/dialog_tambah_produk.dart';

void main() {
  testWidgets('dialog tambah produk menolak nama kosong', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: DialogTambahProduk())));

    await tester.tap(find.byKey(const Key('simpan-produk')));
    await tester.pump();

    expect(find.text('Nama produk wajib diisi'), findsOneWidget);
  });

  testWidgets('dialog edit mengisi field dengan data produk lama', (tester) async {
    final produk = Produk(
      id: 'p1',
      nama: 'Kopi Susu Gula Aren',
      kategori: 'Minuman',
      harga: 15000,
      stok: 10,
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: DialogTambahProduk(produk: produk)),
    ));

    expect(find.text('Edit Produk'), findsOneWidget);
    expect(find.text('Kopi Susu Gula Aren'), findsOneWidget);
    expect(find.text('15000'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('Minuman'), findsOneWidget);
  });
}
