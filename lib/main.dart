import 'package:material_ui/material_ui.dart';
import 'package:kasir_umkm/screens/kasir_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KasirUmkmApp());
}

class KasirUmkmApp extends StatelessWidget {
  const KasirUmkmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kasir Mini UMKM',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const KasirScreen(),
    );
  }
}
