import 'package:material_ui/material_ui.dart';
import 'package:kasir_umkm/models/item_keranjang.dart';
import 'package:kasir_umkm/services/kasir_service.dart';

class HasilCheckout {
  final int uangBayar;
  final String metode;

  const HasilCheckout({required this.uangBayar, required this.metode});
}

class DialogCheckout extends StatefulWidget {
  final List<ItemKeranjang> items;

  const DialogCheckout({
    super.key,
    required this.items,
  });

  @override
  State<DialogCheckout> createState() => _DialogCheckoutState();
}

class _DialogCheckoutState extends State<DialogCheckout> {
  final _formKey = GlobalKey<FormState>();
  final _uangBayarController = TextEditingController();
  String _metode = KasirService.daftarMetodePembayaran.first;

  int get _total => KasirService.hitungTotal(widget.items);

  String _teksKembalian(String teks) {
    if (_metode != 'Tunai') return 'Dibayar: ${KasirService.formatRupiah(_total)}';
    final bayar = KasirService.parseUangBayar(teks);
    if (bayar == null || bayar < _total) return 'Kembalian: —';
    return 'Kembalian: ${KasirService.formatRupiah(bayar - _total)}';
  }

  @override
  void dispose() {
    _uangBayarController.dispose();
    super.dispose();
  }

  void _selesaikan() {
    if (_metode == 'Tunai') {
      if (!_formKey.currentState!.validate()) return;
      final bayar = KasirService.parseUangBayar(_uangBayarController.text);
      if (bayar == null) return;
      Navigator.of(context).pop(HasilCheckout(uangBayar: bayar, metode: _metode));
      return;
    }

    Navigator.of(context).pop(HasilCheckout(uangBayar: _total, metode: _metode));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Konfirmasi Pembayaran'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...widget.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text('${item.jumlah}x'),
                      const SizedBox(width: 8),
                      Expanded(child: Text(item.produk.nama)),
                      Text(KasirService.formatRupiah(item.subtotal)),
                    ],
                  ),
                ),
              ),
              const Divider(),
              Text(
                'Total Tagihan: ${KasirService.formatRupiah(_total)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('metode-pembayaran'),
                initialValue: _metode,
                decoration: const InputDecoration(
                  labelText: 'Metode Pembayaran',
                  border: OutlineInputBorder(),
                ),
                items: KasirService.daftarMetodePembayaran
                    .map((metode) => DropdownMenuItem(value: metode, child: Text(metode)))
                    .toList(),
                onChanged: (value) => setState(() => _metode = value ?? 'Tunai'),
              ),
              if (_metode == 'Tunai') ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _uangBayarController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Uang Tunai Diterima',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      KasirService.validasiUangBayar(value, _total),
                ),
              ],
              const SizedBox(height: 8),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _uangBayarController,
                builder: (context, value, _) => Text(_teksKembalian(value.text)),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _selesaikan,
          child: const Text('Selesaikan Transaksi'),
        ),
      ],
    );
  }
}
