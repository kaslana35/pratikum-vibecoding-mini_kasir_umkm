import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_umkm/models/transaksi.dart';

void main() {
  group('Transaksi Model', () {
    const transaksi = Transaksi(
      id: 't1',
      kodeStruk: 'TRX-20261204-001',
      tanggal: '04-12-2026 10:00',
      rincianItem: '[{"id":"p1","nama":"Kopi","jumlah":1,"harga":15000,"subtotal":15000}]',
      totalBelanja: 15000,
      uangBayar: 20000,
      kembalian: 5000,
    );

    test('toMap dan fromMap bersifat balik', () {
      final peta = transaksi.toMap();
      final hasil = Transaksi.fromMap(peta);

      expect(peta, {
        'id': 't1',
        'kodeStruk': 'TRX-20261204-001',
        'tanggal': '04-12-2026 10:00',
        'rincianItem': '[{"id":"p1","nama":"Kopi","jumlah":1,"harga":15000,"subtotal":15000}]',
        'totalBelanja': 15000,
        'uangBayar': 20000,
        'kembalian': 5000,
        'metodePembayaran': 'Tunai',
      });
      expect(hasil.id, transaksi.id);
      expect(hasil.kodeStruk, transaksi.kodeStruk);
      expect(hasil.totalBelanja, transaksi.totalBelanja);
    });
  });
}
