class Transaksi {
  final String id;
  final String kodeStruk;
  final String tanggal;
  final String rincianItem; // JSON string
  final int totalBelanja;
  final int uangBayar;
  final int kembalian;
  final String metodePembayaran;

  const Transaksi({
    required this.id,
    required this.kodeStruk,
    required this.tanggal,
    required this.rincianItem,
    required this.totalBelanja,
    required this.uangBayar,
    required this.kembalian,
    this.metodePembayaran = 'Tunai',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'kodeStruk': kodeStruk,
        'tanggal': tanggal,
        'rincianItem': rincianItem,
        'totalBelanja': totalBelanja,
        'uangBayar': uangBayar,
        'kembalian': kembalian,
        'metodePembayaran': metodePembayaran,
      };

  factory Transaksi.fromMap(Map<String, dynamic> map) => Transaksi(
        id: map['id'],
        kodeStruk: map['kodeStruk'],
        tanggal: map['tanggal'],
        rincianItem: map['rincianItem'],
        totalBelanja: map['totalBelanja'],
        uangBayar: map['uangBayar'],
        kembalian: map['kembalian'],
        metodePembayaran: map['metodePembayaran'] ?? 'Tunai',
      );
}
