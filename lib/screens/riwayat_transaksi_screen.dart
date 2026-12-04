import 'package:material_ui/material_ui.dart';
import 'package:kasir_umkm/models/item_keranjang.dart';
import 'package:kasir_umkm/models/produk.dart';
import 'package:kasir_umkm/models/transaksi.dart';
import 'package:kasir_umkm/services/backup_service.dart';
import 'package:kasir_umkm/services/database_helper.dart';
import 'package:kasir_umkm/services/struk_service.dart';
import 'package:kasir_umkm/services/kasir_service.dart';
import 'dart:convert';

enum _Rentang { semua, hariIni, tujuhHari, tigaPuluhHari }

class RiwayatTransaksiScreen extends StatefulWidget {
  const RiwayatTransaksiScreen({super.key});

  @override
  State<RiwayatTransaksiScreen> createState() => _RiwayatTransaksiScreenState();
}

class _RiwayatTransaksiScreenState extends State<RiwayatTransaksiScreen> {
  _Rentang _rentang = _Rentang.semua;
  late Future<List<Map<String, dynamic>>> _transaksiFuture;

  @override
  void initState() {
    super.initState();
    _muatUlang();
  }

  void _muatUlang() {
    final sekarang = DateTime.now();
    DateTime? dari;
    switch (_rentang) {
      case _Rentang.hariIni:
        dari = DateTime(sekarang.year, sekarang.month, sekarang.day);
        break;
      case _Rentang.tujuhHari:
        dari = sekarang.subtract(const Duration(days: 7));
        break;
      case _Rentang.tigaPuluhHari:
        dari = sekarang.subtract(const Duration(days: 30));
        break;
      case _Rentang.semua:
        dari = null;
        break;
    }
    _transaksiFuture = DatabaseHelper.instance.getAllTransaksi(dari: dari);
  }

  String _label(_Rentang rentang) => switch (rentang) {
        _Rentang.semua => 'Semua',
        _Rentang.hariIni => 'Hari ini',
        _Rentang.tujuhHari => '7 hari',
        _Rentang.tigaPuluhHari => '30 hari',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          IconButton(
            key: const Key('ekspor-data'),
            tooltip: 'Ekspor data',
            icon: const Icon(Icons.backup),
            onPressed: BackupService.eksporData,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              children: _Rentang.values.map((rentang) {
                return FilterChip(
                  label: Text(_label(rentang)),
                  selected: _rentang == rentang,
                  onSelected: (_) {
                    setState(() {
                      _rentang = rentang;
                      _muatUlang();
                    });
                  },
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _transaksiFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Gagal memuat riwayat.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final list = snapshot.data!;
                if (list.isEmpty) {
                  return const Center(child: Text('Belum ada transaksi.'));
                }

                final total = list.fold<int>(
                  0,
                  (nilai, tr) =>
                      nilai + (int.tryParse(tr['totalBelanja'].toString()) ?? 0),
                );

                return Column(
                  children: [
                    Card(
                      child: ListTile(
                        title: Text(
                          'Total: ${KasirService.formatRupiah(total)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('${list.length} transaksi'),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final tr = list[index];
                          return ListTile(
                            title: Text(tr['kodeStruk']),
                            subtitle: Text(
                              '${tr['tanggal'].substring(0, 16)} - '
                              '${KasirService.formatRupiah(tr['totalBelanja'])} - '
                              '${tr['metodePembayaran'] ?? 'Tunai'}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.print),
                              onPressed: () {
                                final transaksi = Transaksi.fromMap(tr);
                                final items = (jsonDecode(tr['rincianItem']) as List)
                                    .map((i) => ItemKeranjang(
                                          produk: Produk(
                                            id: '',
                                            nama: i['nama'] ?? '',
                                            kategori: '',
                                            harga: int.tryParse(
                                                    i['harga']?.toString() ?? '') ??
                                                0,
                                            stok: 0,
                                          ),
                                          jumlah: int.tryParse(
                                                  i['jumlah']?.toString() ?? '') ??
                                              0,
                                        ))
                                    .toList();
                                StrukService.cetakAtauBagikanStruk(
                                  transaksi: transaksi,
                                  items: items,
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
