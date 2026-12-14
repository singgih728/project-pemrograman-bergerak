import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final p = Pal.of(context);
    final act = s.active;
    final nilai = act.fold<double>(0, (a, x) => a + x.stock * x.buy);
    final low = act.where((x) => x.stock > 0 && x.stock <= x.min).length;
    final ex = act.where((x) {
      final d = daysLeft(x);
      return d != null && d <= 30;
    }).length;
    final rec = ([...s.txs]..sort((a, b) => b.ts.compareTo(a.ts))).take(3).toList();

    return ListView(padding: EdgeInsets.zero, children: [
      Container(
        padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 24, 20, 28),
        decoration: BoxDecoration(
            color: p.ind, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32))),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Selamat datang', style: TextStyle(color: p.onInd, fontSize: 14)),
              const SizedBox(height: 2),
              Text(s.shop, style: TextStyle(color: p.onInd, fontSize: 24, fontWeight: FontWeight.w800)),
            ]),
          ),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () => showSettings(context),
            child: CircleAvatar(
              radius: 24, backgroundColor: kLime,
              child: Text(s.shop.isEmpty ? 'S' : s.shop[0].toUpperCase(),
                  style: const TextStyle(color: kInk, fontWeight: FontWeight.w800, fontSize: 18)),
            ),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            flex: 3,
            child: InfoCard(
              color: kLime,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Nilai stok', style: TextStyle(color: kInk, fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 4),
                Text(rp(nilai), style: const TextStyle(color: kInk, fontWeight: FontWeight.w800, fontSize: 22)),
              ]),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: InfoCard(
              color: p.card,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Jenis barang', style: TextStyle(color: p.mut, fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 4),
                Text('${act.length}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 26)),
              ]),
            ),
          ),
        ]),
      ),
      if (low > 0)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: InfoCard(
            color: p.wnB,
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$low barang hampir habis', style: TextStyle(color: p.wnT, fontWeight: FontWeight.w800, fontSize: 15)),
                  Text('Segera lakukan restok', style: TextStyle(color: p.wnT, fontSize: 13)),
                ]),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: kInk, foregroundColor: Colors.white, minimumSize: const Size(64, 44)),
                onPressed: s.showLowStock, child: const Text('Lihat'),
              ),
            ]),
          ),
        ),
      if (ex > 0)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: InfoCard(
            color: p.bdB,
            child: Text('$ex barang segera atau sudah kedaluwarsa',
                style: TextStyle(color: p.bdT, fontWeight: FontWeight.w800)),
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Row(children: [
          Expanded(child: FilledButton(onPressed: () => showTxForm(context, 'in'), child: const Text('+ Stok Masuk'))),
          const SizedBox(width: 12),
          Expanded(child: OutlinedButton(onPressed: () => showTxForm(context, 'out'), child: const Text('- Stok Keluar'))),
        ]),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: Text('Aktivitas terbaru', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: rec.isEmpty
            ? const EmptyNote('Belum ada transaksi.')
            : Column(children: rec.map((t) => TxRow(t)).toList()),
      ),
      const SizedBox(height: 20),
    ]);
  }
}
