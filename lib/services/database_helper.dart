import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:kasir_umkm/services/kasir_service.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('kasir_umkm.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 4, onCreate: _createDB, onUpgrade: _onUpgrade);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE produk (
        id TEXT PRIMARY KEY,
        nama TEXT NOT NULL,
        harga INTEGER NOT NULL,
        stok INTEGER NOT NULL,
        kategori TEXT NOT NULL DEFAULT 'Umum'
      )
    ''');
    await db.execute('''
      CREATE TABLE transaksi (
        id TEXT PRIMARY KEY,
        kodeStruk TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        rincianItem TEXT NOT NULL,
        totalBelanja INTEGER NOT NULL,
        uangBayar INTEGER NOT NULL,
        kembalian INTEGER NOT NULL,
        metodePembayaran TEXT NOT NULL DEFAULT 'Tunai'
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_transaksi_tanggal ON transaksi(tanggal)',
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute("ALTER TABLE produk ADD COLUMN kategori TEXT NOT NULL DEFAULT 'Umum'");
      await db.update('produk', {'kategori': 'Camilan'}, where: 'id = ?', whereArgs: ['p3']);
    }
    if (oldVersion < 3) {
      await db.execute("ALTER TABLE transaksi ADD COLUMN metodePembayaran TEXT NOT NULL DEFAULT 'Tunai'");
    }
    if (oldVersion < 4) {
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_transaksi_tanggal ON transaksi(tanggal)',
      );
    }
  }

  Future<void> seedProdukAwalJikaKosong() async {
    final db = await database;
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM produk'));
    if (count == null || count == 0) {
      for (final produk in KasirService.ambilKatalogAwal()) {
        await db.insert('produk', produk.toMap());
      }
    }
  }

  Future<List<Map<String, dynamic>>> getAllProduk() async {
    final db = await database;
    return await db.query('produk');
  }

  Future<void> insertProduk(Map<String, dynamic> produk) async {
    final db = await database;
    await db.insert('produk', produk);
  }

  Future<void> insertTransaksi(Map<String, dynamic> transaksi) async {
    final db = await database;
    await db.insert('transaksi', transaksi);
  }

  Future<void> updateProduk(Map<String, dynamic> produk) async {
    final db = await database;
    await db.update('produk', produk, where: 'id = ?', whereArgs: [produk['id']]);
  }

  Future<void> deleteProduk(String id) async {
    final db = await database;
    await db.delete('produk', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateStokProduk(String id, int stokBaru) async {
    final db = await database;
    await db.update('produk', {'stok': stokBaru}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> simpanTransaksiDanStok(
    Map<String, dynamic> transaksi,
    List<Map<String, dynamic>> perubahanStok,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('transaksi', transaksi);
      for (final perubahan in perubahanStok) {
        await txn.update(
          'produk',
          {'stok': perubahan['stok']},
          where: 'id = ?',
          whereArgs: [perubahan['id']],
        );
      }
    });
  }

  Future<List<Map<String, dynamic>>> getAllTransaksi({DateTime? dari, DateTime? sampai}) async {
    final db = await database;
    final where = <String>[];
    final args = <dynamic>[];
    if (dari != null) {
      where.add('tanggal >= ?');
      args.add(dari.toString());
    }
    if (sampai != null) {
      where.add('tanggal <= ?');
      args.add(sampai.toString());
    }
    return db.query(
      'transaksi',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: where.isEmpty ? null : args,
      orderBy: 'tanggal DESC',
    );
  }

  Future<int> getOmzetHariIni() async {
    final db = await database;
    final sekarang = DateTime.now();
    final mulai = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
    ).toString();
    final result = await db.rawQuery(
      'SELECT SUM(totalBelanja) as total FROM transaksi '
      'WHERE tanggal >= ? AND tanggal <= ?',
      [mulai, sekarang.toString()],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
