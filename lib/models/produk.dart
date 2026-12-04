class Produk {
  final String id;
  final String nama;
  final String kategori;
  final int harga;
  final int stok;

  const Produk({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.stok,
  });

  Produk copyWith({
    String? id,
    String? nama,
    String? kategori,
    int? harga,
    int? stok,
  }) {
    return Produk(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      harga: harga ?? this.harga,
      stok: stok ?? this.stok,
    );
  }

  factory Produk.fromMap(Map<String, dynamic> map) {
    return Produk(
      id: map['id']?.toString() ?? '',
      nama: map['nama']?.toString() ?? '',
      kategori: map['kategori']?.toString() ?? '',
      harga: _bacaInt(map['harga']),
      stok: _bacaInt(map['stok']),
    );
  }

  static int _bacaInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'kategori': kategori,
      'harga': harga,
      'stok': stok,
    };
  }
}
