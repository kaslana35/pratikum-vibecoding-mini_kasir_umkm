import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:kasir_umkm/models/item_keranjang.dart';
import 'package:kasir_umkm/models/transaksi.dart';
import 'package:kasir_umkm/services/kasir_service.dart';

class StrukService {
  static Future<void> cetakAtauBagikanStruk({
    required Transaksi transaksi,
    required List<ItemKeranjang> items,
  }) async {
    final courier = pw.Font.courier();
    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(base: courier, bold: courier),
    );
    final garis = '-' * 40;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(10),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Text(
                    KasirService.namaToko,
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    KasirService.alamatToko,
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    'Telp ${KasirService.teleponToko}',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ),
                pw.Text(garis),
                pw.Text('Kode : ${transaksi.kodeStruk}'),
                pw.Text('Tgl  : ${transaksi.tanggal}'),
                pw.Text(garis),
                ...items.map(
                  (item) => pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 2),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(item.produk.nama),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              '${item.jumlah} x ${KasirService.formatRupiah(item.produk.harga)}',
                            ),
                            pw.Text(KasirService.formatRupiah(item.subtotal)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                pw.Text(garis),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Total Tagihan',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(KasirService.formatRupiah(transaksi.totalBelanja),
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Tunai Diterima'),
                    pw.Text(KasirService.formatRupiah(transaksi.uangBayar)),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Kembalian'),
                    pw.Text(KasirService.formatRupiah(transaksi.kembalian)),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Metode'),
                    pw.Text(transaksi.metodePembayaran),
                  ],
                ),
                pw.Text(garis),
                pw.SizedBox(height: 8),
                pw.Center(child: pw.Text('Terima Kasih Atas Kunjungan Anda')),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}
