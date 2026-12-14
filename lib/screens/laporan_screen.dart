import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});
  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _Bucket {
  final String label;
  final double masuk, keluar;
  _Bucket(this.label, this.masuk, this.keluar);
}

class _LaporanScreenState extends State<LaporanScreen> {
  String _per = 'w'; // w = 7 hari, m = bulan ini, c = pilih tanggal
  DateTimeRange? _custom;

  (DateTime, DateTime) _range() {
    final t = dateOnly(DateTime.now());
    var s = t.subtract(const Duration(days: 6));
    var e = t.add(const Duration(days: 1));
    if (_per == 'm') {
      s = DateTime(t.year, t.month, 1);
    } else if (_per == 'c' && _custom != null) {
      s = dateOnly(_custom!.start);
      e = dateOnly(_custom!.end).add(const Duration(days: 1));
    }
    return (s, e);
  }

  Future<void> _pickCustom() async {
    final r = await showDateRangePicker(
        context: context, firstDate: DateTime(2020), lastDate: DateTime(2100), initialDateRange: _custom);
    if (r != null) setState(() { _custom = r; _per = 'c'; });
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final p = Pal.of(context);
    final (s, e) = _range();
    final inRange = st.txs.where((t) {
      final d = DateTime.fromMillisecondsSinceEpoch(t.ts);
      return !d.isBefore(s) && d.isBefore(e);
    }).toList();
    final tin = inRange.where((t) => t.type == 'in').fold<double>(0, (a, t) => a + t.qty);
    final tout = inRange.where((t) => t.type == 'out').fold<double>(0, (a, t) => a + t.qty);
    final act = st.active;
    final nilai = act.fold<double>(0, (a, x) => a + x.stock * x.buy);
    final laba = act.fold<double>(0, (a, x) => a + x.stock * (x.sell - x.buy));

    // bagi periode menjadi maksimal 8 kelompok untuk grafik
    final n = e.difference(s).inDays;
    final sz = (n / 8).ceil() < 1 ? 1 : (n / 8).ceil();
    final nb = (n / sz).ceil();
    final buckets = <_Bucket>[];
    for (var i = 0; i < nb; i++) {
      final a = DateTime(s.year, s.month, s.day + i * sz);
      final b = DateTime(s.year, s.month, s.day + (i + 1) * sz);
      final x = inRange.where((t) {
        final d = DateTime.fromMillisecondsSinceEpoch(t.ts);
        return !d.isBefore(a) && d.isBefore(b);
      });
      buckets.add(_Bucket('${a.day}/${a.month}',
          x.where((t) => t.type == 'in').fold<double>(0, (q, t) => q + t.qty),
          x.where((t) => t.type == 'out').fold<double>(0, (q, t) => q + t.qty)));
    }
    var mx = 1.0;
    for (final b in buckets) {
      if (b.masuk > mx) mx = b.masuk;
      if (b.keluar > mx) mx = b.keluar;
    }

    Widget bar(double v, Color c) =>
        Container(width: 14, height: v / mx * 100, decoration: BoxDecoration(color: c, borderRadius: const BorderRadius.vertical(top: Radius.circular(5))));

    return ListView(padding: const EdgeInsets.only(bottom: 20), children: [
      const ScreenTitle('Laporan'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            PillChip('7 hari', _per == 'w', () => setState(() => _per = 'w')),
            PillChip('Bulan ini', _per == 'm', () => setState(() => _per = 'm')),
            PillChip(_per == 'c' && _custom != null ? '${fmtDate(s)} - ${fmtDate(e)}' : 'Pilih tanggal',
                _per == 'c', _pickCustom),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: InfoCard(color: p.ind, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Nilai stok', style: TextStyle(color: p.onInd, fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 4),
              Text(rp(nilai), style: TextStyle(color: p.onInd, fontWeight: FontWeight.w800, fontSize: 18)),
            ])),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: InfoCard(color: kLime, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Potensi laba', style: TextStyle(color: kInk, fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 4),
              Text(rp(laba), style: const TextStyle(color: kInk, fontWeight: FontWeight.w800, fontSize: 18)),
            ])),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: InfoCard(
          color: p.card,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Stok masuk dan keluar', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 4),
            Text('Masuk ${fmtNum(tin)} · Keluar ${fmtNum(tout)} · ${fmtDate(s)} - ${fmtDate(e.subtract(const Duration(days: 1)))}',
                style: TextStyle(color: p.mut, fontSize: 12)),
            const SizedBox(height: 14),
            SizedBox(
              height: 110,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: buckets
                  .map((b) => Expanded(
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                          bar(b.masuk, p.ind), const SizedBox(width: 3), bar(b.keluar, kCoral),
                        ]),
                      ))
                  .toList()),
            ),
            const SizedBox(height: 6),
            Row(children: buckets
                .map((b) => Expanded(child: Text(b.label, textAlign: TextAlign.center, style: TextStyle(color: p.mut, fontSize: 11))))
                .toList()),
            const SizedBox(height: 10),
            Text('Ungu: masuk · Jingga: keluar', style: TextStyle(color: p.mut, fontSize: 12)),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () async {
              final txt = StringBuffer()
                ..writeln('Laporan ${st.shop}')
                ..writeln('Periode: ${fmtDate(s)} - ${fmtDate(e.subtract(const Duration(days: 1)))}')
                ..writeln('Nilai stok: ${rp(nilai)}')
                ..writeln('Potensi laba: ${rp(laba)}')
                ..writeln('Stok masuk: ${fmtNum(tin)}')
                ..writeln('Stok keluar: ${fmtNum(tout)}')
                ..writeln()
                ..writeln('Stok saat ini:');
              for (final x in act) {
                txt.writeln('- ${x.name}: ${fmtNum(x.stock)} ${x.unit}');
              }
              final m = ScaffoldMessenger.of(context);
              await Clipboard.setData(ClipboardData(text: txt.toString()));
              m.showSnackBar(const SnackBar(content: Text('Ringkasan disalin')));
            },
            child: const Text('Salin ringkasan laporan'),
          ),
        ),
      ),
    ]);
  }
}
