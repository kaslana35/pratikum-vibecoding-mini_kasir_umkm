import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:kasir_umkm/services/database_helper.dart';
import 'package:kasir_umkm/services/kasir_service.dart';

class BackupService {
  static Future<void> eksporData() async {
    final db = await DatabaseHelper.instance.database;
    final isi = {
      'namaToko': KasirService.namaToko,
      'diexportPada': DateTime.now().toIso8601String(),
      'produk': await db.query('produk'),
      'transaksi': await db.query('transaksi'),
    };

    final direktori = await getTemporaryDirectory();
    final berkas = File('${direktori.path}/backup-kelontong-pintar.json');
    await berkas.writeAsString(jsonEncode(isi));

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(berkas.path)],
        subject: 'Backup data ${KasirService.namaToko}',
      ),
    );
  }
}
