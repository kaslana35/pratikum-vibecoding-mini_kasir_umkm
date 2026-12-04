import 'package:material_ui/material_ui.dart';

import 'package:kasir_umkm/models/item_keranjang.dart';
import 'package:kasir_umkm/models/transaksi.dart';
import 'package:kasir_umkm/services/kasir_service.dart';
import 'package:kasir_umkm/services/struk_service.dart';

class DialogStrukBerhasil extends StatelessWidget {
  final Transaksi transaksi;
  final List<ItemKeranjang> items;

  const DialogStrukBerhasil({
    super.key,
    required this.transaksi,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Transaksi Sukses'),
      content: Text(
        'Kode: ${transaksi.kodeStruk}\n'
        'Total: ${KasirService.formatRupiah(transaksi.totalBelanja)}\n'
        'Metode: ${transaksi.metodePembayaran}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Selesai'),
        ),
        FilledButton(
          onPressed: () {
            StrukService.cetakAtauBagikanStruk(
              transaksi: transaksi,
              items: items,
            );
          },
          child: const Text('Cetak / Bagikan Struk (PDF)'),
        ),
      ],
    );
  }
}
