import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';
import 'barang_screen.dart';
import 'beranda_screen.dart';
import 'laporan_screen.dart';
import 'riwayat_screen.dart';

/// Kerangka utama: isi layar + menu bawah 4 tab.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    const pages = [BerandaScreen(), BarangScreen(), RiwayatScreen(), LaporanScreen()];
    return Scaffold(
      backgroundColor: Pal.of(context).bg,
      body: Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: pages[s.tab]),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: NavigationBar(
            selectedIndex: s.tab,
            onDestinationSelected: s.setTab,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
              NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2), label: 'Barang'),
              NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
              NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Laporan'),
            ],
          ),
        ),
      ),
    );
  }
}
