import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'screens/splash_screen.dart';
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID'); // format tanggal bahasa Indonesia
  final app = AppState();
  await app.load();
  runApp(ChangeNotifierProvider.value(value: app, child: const StokKuApp()));
}

class StokKuApp extends StatelessWidget {
  const StokKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select<AppState, ThemeMode>((s) => s.themeModeValue);
    final loadError = context.select<AppState, String?>((s) => s.loadError);
    return MaterialApp(
      title: 'StokKu',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,
      home: loadError == null
          ? const SplashScreen()
          : _LocalDataErrorScreen(message: loadError),
    );
  }
}

class _LocalDataErrorScreen extends StatelessWidget {
  final String message;

  const _LocalDataErrorScreen({required this.message});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Data lokal tidak dapat dibuka',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Data tidak dihapus atau ditimpa. Tutup aplikasi dan minta bantuan sebelum menghapus penyimpanan aplikasi/browser.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(message, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      );
}
