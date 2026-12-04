import 'package:material_ui/material_ui.dart';
import 'package:kasir_umkm/models/item_keranjang.dart';
import 'package:kasir_umkm/models/produk.dart';
import 'package:kasir_umkm/models/transaksi.dart';
import 'package:kasir_umkm/services/kasir_service.dart';
import 'package:kasir_umkm/widgets/dialog_checkout.dart';
import 'package:kasir_umkm/services/database_helper.dart';
import 'package:kasir_umkm/widgets/dialog_struk_berhasil.dart';
import 'package:kasir_umkm/screens/riwayat_transaksi_screen.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:kasir_umkm/widgets/kartu_produk.dart';
import 'package:kasir_umkm/widgets/dialog_tambah_produk.dart';

class KasirScreen extends StatefulWidget {
  const KasirScreen({super.key});

  @override
  State<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends State<KasirScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animasi;

  List<Produk> _katalog = [];
  final Map<String, int> _keranjang = {};
  final TextEditingController _pencarianController = TextEditingController();
  String _pencarian = '';
  String? _kategoriAktif;
  int _omzet = 0;

  bool _isLoading = true;
  bool _seedSelesai = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _animasi = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _loadData(seed: true, hitungOmzet: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _pencarianController.dispose();
    super.dispose();
  }

  Future<void> _loadData({bool seed = false, bool hitungOmzet = false}) async {
    try {
      if (seed && !_seedSelesai) {
        await DatabaseHelper.instance.seedProdukAwalJikaKosong();
        _seedSelesai = true;
      }
      final data = await DatabaseHelper.instance.getAllProduk();
      final totalOmzet = hitungOmzet
          ? await DatabaseHelper.instance.getOmzetHariIni()
          : _omzet;
      if (!mounted) return;
      setState(() {
        _katalog = data.map((e) => Produk.fromMap(e)).toList();
        _omzet = totalOmzet;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading data: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Produk> get _produkTersaring {
    return _katalog.where((produk) {
      final cocokNama = produk.nama.toLowerCase().contains(
            _pencarian.trim().toLowerCase(),
          );
      final cocokKategori =
          _kategoriAktif == null || produk.kategori == _kategoriAktif;
      return cocokNama && cocokKategori;
    }).toList();
  }

  List<ItemKeranjang> get _itemsKeranjang {
    final items = <ItemKeranjang>[];
    for (final entry in _keranjang.entries) {
      final cocok = _katalog.where((item) => item.id == entry.key);
      if (cocok.isEmpty) continue;
      items.add(ItemKeranjang(produk: cocok.first, jumlah: entry.value));
    }
    return items;
  }

  int get _totalItem => _keranjang.values.fold(0, (nilai, jumlah) => nilai + jumlah);

  int get _totalHarga => KasirService.hitungTotal(_itemsKeranjang);

  void _tambah(Produk produk) {
    final jumlah = _keranjang[produk.id] ?? 0;
    if (jumlah >= produk.stok) return;

    setState(() => _keranjang[produk.id] = jumlah + 1);
  }

  void _kurang(Produk produk) {
    final jumlah = _keranjang[produk.id] ?? 0;
    if (jumlah == 0) return;

    setState(() {
      if (jumlah == 1) {
        _keranjang.remove(produk.id);
      } else {
        _keranjang[produk.id] = jumlah - 1;
      }
    });
  }

  Future<void> _tambahProduk() async {
    final produkBaru = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const DialogTambahProduk(),
    );
    if (produkBaru == null) return;

    await DatabaseHelper.instance.insertProduk(produkBaru);
    await _loadData();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Produk ${produkBaru['nama']} ditambahkan')),
    );
  }

  Future<void> _editProduk(Produk produk) async {
    final data = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => DialogTambahProduk(produk: produk),
    );
    if (data == null) return;

    await DatabaseHelper.instance.updateProduk(data);
    await _loadData();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Produk ${data['nama']} diperbarui')),
    );
  }

  Future<void> _hapusProduk(Produk produk) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus ${produk.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            key: const Key('konfirmasi-hapus-produk'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (konfirmasi != true) return;

    await DatabaseHelper.instance.deleteProduk(produk.id);
    _keranjang.remove(produk.id);
    await _loadData();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Produk ${produk.nama} dihapus')),
    );
  }

  Future<void> _bayar() async {
    final items = _itemsKeranjang;
    if (items.isEmpty) return;

    final hasil = await showDialog<HasilCheckout>(
      context: context,
      builder: (_) => DialogCheckout(items: items),
    );
    if (hasil == null || !mounted) return;

    final uangBayar = hasil.uangBayar;
    final metode = hasil.metode;
    final total = KasirService.hitungTotal(items);
    final kembalian = uangBayar - total;
    final idTransaksi = const Uuid().v4();
    final kodeStruk = 'TRX-${DateTime.now().toString().substring(0, 10).replaceAll('-', '')}-${idTransaksi.substring(0, 3).toUpperCase()}';
    
    final rincian = jsonEncode(items.map((i) => {
      'nama': i.produk.nama,
      'jumlah': i.jumlah,
      'harga': i.produk.harga,
      'subtotal': i.subtotal
    }).toList());

    final transaksi = Transaksi(
      id: idTransaksi,
      kodeStruk: kodeStruk,
      tanggal: DateTime.now().toString(),
      rincianItem: rincian,
      totalBelanja: total,
      uangBayar: uangBayar,
      kembalian: kembalian,
      metodePembayaran: metode,
    );

    final perubahanStok = items
        .map((item) => {
              'id': item.produk.id,
              'stok': item.produk.stok - item.jumlah,
            })
        .toList();
    await DatabaseHelper.instance.simpanTransaksiDanStok(
      transaksi.toMap(),
      perubahanStok,
    );
    
    _keranjang.clear();
    await _loadData(hitungOmzet: true);

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => DialogStrukBerhasil(transaksi: transaksi, items: items),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kategori = {'Semua', ..._katalog.map((produk) => produk.kategori)};

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/logo.png', width: 30, height: 30),
            const SizedBox(width: 8),
            Expanded(
              child: const Text(
                'Kasir Mini UMKM',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Riwayat transaksi',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RiwayatTransaksiScreen()),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: Tween<double>(begin: 0.9, end: 1.05)
                        .animate(_animasi),
                    child: FadeTransition(
                      opacity:
                          Tween<double>(begin: 0.6, end: 1.0).animate(_animasi),
                      child: Image.asset(
                        'assets/logo.png',
                        width: 96,
                        height: 96,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  const Text('Menyiapkan kasir...'),
                ],
              ),
            )
          : Column(
              children: [
          Card(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.trending_up,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Omzet Hari Ini',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                        Text(
                          KasirService.formatRupiah(_omzet),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: TextField(
              controller: _pencarianController,
              decoration: InputDecoration(
                hintText: 'Cari produk...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _pencarian.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _pencarianController.clear();
                          setState(() => _pencarian = '');
                        },
                      ),
              ),
              onChanged: (value) => setState(() => _pencarian = value),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: kategori.map((nama) {
                final aktif = nama == 'Semua'
                    ? _kategoriAktif == null
                    : _kategoriAktif == nama;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(nama),
                    selected: aktif,
                    onSelected: (_) => setState(() => _kategoriAktif =
                        nama == 'Semua' ? null : nama),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _produkTersaring.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 48,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(height: 8),
                        const Text('Tidak ada produk tersedia.'),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _produkTersaring.length,
                    itemBuilder: (context, index) {
                      final produk = _produkTersaring[index];
                      return KartuProduk(
                        produk: produk,
                        jumlahDiKeranjang: _keranjang[produk.id] ?? 0,
                        onTambah: () => _tambah(produk),
                        onKurang: () => _kurang(produk),
                        onEdit: () => _editProduk(produk),
                        onHapus: () => _hapusProduk(produk),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('tambah-produk'),
        onPressed: _tambahProduk,
        tooltip: 'Tambah Produk',
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 6,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 88, 8),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$_totalItem item'),
                  Text(
                    'Total: ${KasirService.formatRupiah(_totalHarga)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Spacer(),
              FilledButton(
                key: const Key('bayar-sekarang'),
                onPressed: _keranjang.isEmpty ? null : _bayar,
                child: const Text('Bayar Sekarang'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
