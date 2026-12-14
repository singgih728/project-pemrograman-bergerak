import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';

enum Kind { ok, wn, bd }

Kind stockKind(Product p) =>
    p.stock <= 0 ? Kind.bd : (p.stock <= p.min ? Kind.wn : Kind.ok);

/// Gaya kolom isian.
InputDecoration deco(BuildContext c, String? label, {String? hint, Widget? suffix}) {
  final p = Pal.of(c);
  OutlineInputBorder b(Color col, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: col, width: w));
  return InputDecoration(
    labelText: label, hintText: hint, suffixIcon: suffix, filled: true,
    fillColor: p.bg, border: b(p.line), enabledBorder: b(p.line),
    focusedBorder: b(p.ind, 2),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}

class AppBadge extends StatelessWidget {
  final String text;
  final Kind kind;
  const AppBadge(this.text, this.kind, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final bg = kind == Kind.ok ? p.okB : kind == Kind.wn ? p.wnB : p.bdB;
    final fg = kind == Kind.ok ? p.okT : kind == Kind.wn ? p.wnT : p.bdT;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 13)),
    );
  }
}

class Avatar extends StatelessWidget {
  final String text;
  const Avatar(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      width: 44, height: 44, alignment: Alignment.center,
      decoration: BoxDecoration(color: p.soft, borderRadius: BorderRadius.circular(14)),
      child: Text(text.isEmpty ? '?' : text[0].toUpperCase(),
          style: TextStyle(color: p.ind, fontWeight: FontWeight.w800, fontSize: 18)),
    );
  }
}

/// Kartu baris putih yang bisa diketuk.
class RowCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  const RowCard({super.key, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: p.card, borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18), onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(12), child: child),
        ),
      ),
    );
  }
}

class ProductRow extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  const ProductRow(this.product, {super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final d = daysLeft(product);
    var sub = '${product.sku}, ${product.cat}';
    if (product.exp.isNotEmpty) {
      final dt = DateTime.tryParse(product.exp);
      if (dt != null) sub += ', exp ${fmtDate(dt)}';
    }
    Widget? flag;
    if (d != null && d < 0) {
      flag = Text('Kedaluwarsa', style: TextStyle(color: p.bdT, fontWeight: FontWeight.w800, fontSize: 12));
    } else if (d != null && d <= 30) {
      flag = Text('Segera kedaluwarsa', style: TextStyle(color: p.wnT, fontWeight: FontWeight.w800, fontSize: 12));
    }
    return RowCard(
      onTap: onTap,
      child: Row(children: [
        Avatar(product.name),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            Text(sub, style: TextStyle(color: p.mut, fontSize: 12)),
            ?flag,
          ]),
        ),
        const SizedBox(width: 8),
        AppBadge('${fmtNum(product.stock)} ${product.unit}', stockKind(product)),
      ]),
    );
  }
}

class TxRow extends StatelessWidget {
  final Tx t;
  const TxRow(this.t, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final name = context.read<AppState>().nameOf(t.pid);
    final pos = t.type == 'in' || (t.type == 'adjust' && t.qty > 0);
    final label =
        {'in': 'Masuk', 'out': 'Keluar', 'adjust': 'Penyesuaian'}[t.type] ??
        'Transaksi';
    final sub = '$label, oleh ${t.user}, ${fmtTime(t.ts)}${t.note.isEmpty ? '' : ', ${t.note}'}';
    return RowCard(
      child: Row(children: [
        Avatar(name),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            Text(sub, style: TextStyle(color: p.mut, fontSize: 12)),
          ]),
        ),
        const SizedBox(width: 8),
        AppBadge('${pos ? '+' : '-'}${fmtNum(t.qty.abs())}', pos ? Kind.ok : Kind.bd),
      ]),
    );
  }
}

class PillChip extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;
  const PillChip(this.label, this.on, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: on ? p.ind : p.card,
        shape: StadiumBorder(side: BorderSide(color: on ? p.ind : p.line)),
        child: InkWell(
          customBorder: const StadiumBorder(), onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Text(label,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: on ? p.onInd : p.ink)),
          ),
        ),
      ),
    );
  }
}

class ScreenTitle extends StatelessWidget {
  final String text;
  const ScreenTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 24, 20, 12),
        child: Text(text, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      );
}

class InfoCard extends StatelessWidget {
  final Color color;
  final Widget child;
  const InfoCard({super.key, required this.color, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22)),
        child: child,
      );
}

class EmptyNote extends StatelessWidget {
  final String text;
  const EmptyNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(text, textAlign: TextAlign.center,
              style: TextStyle(color: Pal.of(context).mut, fontWeight: FontWeight.w600)),
        ),
      );
}
