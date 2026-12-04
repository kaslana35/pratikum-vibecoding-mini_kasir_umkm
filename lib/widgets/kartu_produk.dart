import 'package:material_ui/material_ui.dart';
import 'package:kasir_umkm/models/produk.dart';
import 'package:kasir_umkm/services/kasir_service.dart';

class KartuProduk extends StatelessWidget {
  final Produk produk;
  final int jumlahDiKeranjang;
  final VoidCallback onTambah;
  final VoidCallback onKurang;
  final VoidCallback? onEdit;
  final VoidCallback? onHapus;

  const KartuProduk({
    super.key,
    required this.produk,
    required this.jumlahDiKeranjang,
    required this.onTambah,
    required this.onKurang,
    this.onEdit,
    this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    final habis = produk.stok == 0;
    final menipis = !habis && produk.stok <= KasirService.batasStokMenipis;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    produk.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    produk.kategori,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(KasirService.formatRupiah(produk.harga)),
                  const SizedBox(height: 4),
                  if (habis)
                    const Text(
                      'Stok Habis',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else if (menipis)
                    Text(
                      'Stok menipis (${produk.stok})',
                      style: TextStyle(
                        color: Colors.orange.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    Text('Sisa ${produk.stok}',
                        style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints.tightFor(width: 36, height: 36),
                  icon: const Icon(Icons.remove, size: 20),
                  onPressed:
                      jumlahDiKeranjang == 0 ? null : onKurang,
                ),
                Text('$jumlahDiKeranjang'),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints.tightFor(width: 36, height: 36),
                  icon: const Icon(Icons.add, size: 20),
                  onPressed:
                      habis || jumlahDiKeranjang >= produk.stok ? null : onTambah,
                ),
                if (onEdit != null || onHapus != null)
                  PopupMenuButton<String>(
                    tooltip: 'Opsi produk',
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints.tightFor(width: 36, height: 36),
                    icon: const Icon(Icons.more_vert, size: 20),
                    onSelected: (value) {
                      if (value == 'edit') onEdit?.call();
                      if (value == 'hapus') onHapus?.call();
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
