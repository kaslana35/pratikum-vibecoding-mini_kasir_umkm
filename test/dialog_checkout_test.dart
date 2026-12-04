import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_umkm/models/item_keranjang.dart';
import 'package:kasir_umkm/models/produk.dart';
import 'package:kasir_umkm/widgets/dialog_checkout.dart';

void main() {
  final items = [
    ItemKeranjang(
      produk: const Produk(
        id: 'p1',
        nama: 'Kopi Susu Gula Aren',
        kategori: 'Minuman',
        harga: 15000,
        stok: 10,
      ),
      jumlah: 1,
    ),
    ItemKeranjang(
      produk: const Produk(
        id: 'p4',
        nama: 'Nasi Goreng Spesial',
        kategori: 'Makanan',
        harga: 18000,
        stok: 5,
      ),
      jumlah: 1,
    ),
  ];

  Future<void> bukaDialog(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('buka-dialog')));
    await tester.pumpAndSettle();
  }

  Widget app({required ValueChanged<HasilCheckout?> onSelesai}) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            key: const Key('buka-dialog'),
            onPressed: () async {
              final hasil = await showDialog<HasilCheckout>(
                context: context,
                builder: (_) => DialogCheckout(items: items),
              );
              onSelesai(hasil);
            },
            child: const Text('Buka Dialog'),
          ),
        ),
      ),
    );
  }

  testWidgets('menampilkan rincian item dan total tagihan', (tester) async {
    await tester.pumpWidget(app(onSelesai: (_) {}));
    await bukaDialog(tester);

    expect(find.text('Konfirmasi Pembayaran'), findsOneWidget);
    expect(find.text('Kopi Susu Gula Aren'), findsOneWidget);
    expect(find.text('Nasi Goreng Spesial'), findsOneWidget);
    expect(find.text('Total Tagihan: Rp 33.000'), findsOneWidget);
  });

  testWidgets('kembalian dihitung otomatis saat uang bayar diketik',
      (tester) async {
    HasilCheckout? hasil;
    await tester.pumpWidget(app(onSelesai: (value) => hasil = value));
    await bukaDialog(tester);

    await tester.enterText(find.byType(TextFormField), '50000');
    await tester.pump();
    expect(find.text('Kembalian: Rp 17.000'), findsOneWidget);

    await tester.tap(find.text('Selesaikan Transaksi'));
    await tester.pumpAndSettle();
    expect(hasil?.uangBayar, 50000);
    expect(hasil?.metode, 'Tunai');
  });

  testWidgets('menolak uang bayar kosong dan kurang dari total', (tester) async {
    await tester.pumpWidget(app(onSelesai: (_) {}));
    await bukaDialog(tester);

    await tester.tap(find.text('Selesaikan Transaksi'));
    await tester.pump();
    expect(find.text('Uang bayar wajib diisi'), findsOneWidget);
    expect(find.text('Kembalian: —'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '10000');
    await tester.pump();
    await tester.tap(find.text('Selesaikan Transaksi'));
    await tester.pump();
    expect(find.text('Uang bayar kurang dari total tagihan'), findsOneWidget);
    expect(find.text('Kembalian: —'), findsOneWidget);
  });

  testWidgets('menolak uang bayar dengan format angka tidak valid',
      (tester) async {
    await tester.pumpWidget(app(onSelesai: (_) {}));
    await bukaDialog(tester);

    await tester.enterText(find.byType(TextFormField), '5000.0');
    await tester.pump();
    await tester.tap(find.text('Selesaikan Transaksi'));
    await tester.pump();
    expect(find.text('Uang bayar harus berupa angka'), findsOneWidget);
    expect(find.text('Kembalian: —'), findsOneWidget);
  });

  testWidgets('kembalian tepat nol ditampilkan sebagai Rp 0', (tester) async {
    await tester.pumpWidget(app(onSelesai: (_) {}));
    await bukaDialog(tester);

    await tester.enterText(find.byType(TextFormField), '33000');
    await tester.pump();
    expect(find.text('Kembalian: Rp 0'), findsOneWidget);
  });

  testWidgets('metode transfer tidak meminta uang tunai dan membayar tepat total',
      (tester) async {
    HasilCheckout? hasil;
    await tester.pumpWidget(app(onSelesai: (value) => hasil = value));
    await bukaDialog(tester);

    await tester.tap(find.byKey(const Key('metode-pembayaran')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfer').last);
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Dibayar: Rp 33.000'), findsOneWidget);

    await tester.tap(find.text('Selesaikan Transaksi'));
    await tester.pumpAndSettle();
    expect(hasil?.uangBayar, 33000);
    expect(hasil?.metode, 'Transfer');
  });
}
