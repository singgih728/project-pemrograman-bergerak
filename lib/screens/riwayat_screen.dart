import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});
  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  String _f = 'all'; // all, in, out, adjust
  DateTimeRange? _range;

  Future<void> _pick() async {
    final r = await showDateRangePicker(
      context: context, firstDate: DateTime(2020), lastDate: DateTime(2100),
      initialDateRange: _range,
    );
    if (r != null) setState(() => _range = r);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final p = Pal.of(context);
    final list = ([...s.txs]..sort((a, b) => b.ts.compareTo(a.ts))).where((t) {
      if (_f != 'all' && t.type != _f) return false;
      if (_range != null) {
        final d = dateOnly(DateTime.fromMillisecondsSinceEpoch(t.ts));
        if (d.isBefore(dateOnly(_range!.start)) || d.isAfter(dateOnly(_range!.end))) return false;
      }
      return true;
    }).toList();

    final today = dayKey(DateTime.now());
    final yest = dayKey(DateTime.now().subtract(const Duration(days: 1)));
    final items = <Widget>[];
    var last = '';
    for (final t in list) {
      final dt = DateTime.fromMillisecondsSinceEpoch(t.ts);
      final k = dayKey(dt);
      if (k != last) {
        last = k;
        items.add(Padding(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
          child: Text(k == today ? 'Hari ini' : k == yest ? 'Kemarin' : fmtDate(dt),
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: p.mut)),
        ));
      }
      items.add(TxRow(t));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const ScreenTitle('Riwayat Transaksi'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  foregroundColor: p.ink, side: BorderSide(color: p.line, width: 1),
                  alignment: Alignment.centerLeft, backgroundColor: p.card),
              onPressed: _pick, icon: const Icon(Icons.date_range),
              label: Text(_range == null
                  ? 'Semua tanggal'
                  : '${fmtDate(_range!.start)} - ${fmtDate(_range!.end)}'),
            ),
          ),
          if (_range != null)
            IconButton(onPressed: () => setState(() => _range = null), icon: const Icon(Icons.clear)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            PillChip('Semua', _f == 'all', () => setState(() => _f = 'all')),
            PillChip('Masuk', _f == 'in', () => setState(() => _f = 'in')),
            PillChip('Keluar', _f == 'out', () => setState(() => _f = 'out')),
            PillChip('Penyesuaian', _f == 'adjust', () => setState(() => _f = 'adjust')),
          ]),
        ),
      ),
      Expanded(
        child: items.isEmpty
            ? const EmptyNote('Tidak ada transaksi pada filter ini.')
            : ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), children: items),
      ),
    ]);
  }
}
