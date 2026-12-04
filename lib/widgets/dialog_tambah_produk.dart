import 'package:material_ui/material_ui.dart';
import 'package:kasir_umkm/models/produk.dart';
import 'package:uuid/uuid.dart';

class DialogTambahProduk extends StatefulWidget {
  final Produk? produk;

  const DialogTambahProduk({super.key, this.produk});

  @override
  State<DialogTambahProduk> createState() => _DialogTambahProdukState();
}

class _DialogTambahProdukState extends State<DialogTambahProduk> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _stokController = TextEditingController(text: '0');
  final _kategoriController = TextEditingController(text: 'Umum');

  @override
  void initState() {
    super.initState();
    final produk = widget.produk;
    if (produk != null) {
      _namaController.text = produk.nama;
      _hargaController.text = produk.harga.toString();
      _stokController.text = produk.stok.toString();
      _kategoriController.text = produk.kategori;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _stokController.dispose();
    _kategoriController.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, {
      'id': widget.produk?.id ?? const Uuid().v4(),
      'nama': _namaController.text.trim(),
      'harga': int.parse(_hargaController.text.trim()),
      'stok': int.parse(_stokController.text.trim()),
      'kategori': _kategoriController.text.trim().isEmpty
          ? 'Umum'
          : _kategoriController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.produk == null ? 'Tambah Produk' : 'Edit Produk'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama produk'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama produk wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hargaController,
                decoration: const InputDecoration(labelText: 'Harga (Rp)'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final harga = int.tryParse(value?.trim() ?? '');
                  if (harga == null || harga <= 0) return 'Harga harus lebih dari 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stokController,
                decoration: const InputDecoration(labelText: 'Stok'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final stok = int.tryParse(value?.trim() ?? '');
                  if (stok == null || stok < 0) return 'Stok tidak boleh negatif';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _kategoriController,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  hintText: 'Contoh: Minuman, Camilan',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          key: const Key('simpan-produk'),
          onPressed: _simpan,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
