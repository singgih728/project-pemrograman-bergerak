import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';

class BarangScreen extends StatefulWidget {
  const BarangScreen({super.key});
  @override
  State<BarangScreen> createState() => _BarangScreenState();
}

class _BarangScreenState extends State<BarangScreen> {
  final _q = TextEditingController();
  String _cat = '';
  String _sort = 'name';

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final cats = s.active.map((p) => p.cat).toSet().toList()..sort();
    final catValue = cats.contains(_cat) ? _cat : '';
    final q = _q.text.toLowerCase();
    final list = s.active.where((p) {
      if (q.isNotEmpty && !p.name.toLowerCase().contains(q) && !p.sku.toLowerCase().contains(q)) return false;
      if (catValue.isNotEmpty && p.cat != catValue) return false;
      if (s.barangFilter == 'low') return p.stock > 0 && p.stock <= p.min;
      if (s.barangFilter == 'out') return p.stock <= 0;
      return true;
    }).toList()
      ..sort((a, b) => _sort == 'stock' ? a.stock.compareTo(b.stock) : a.name.compareTo(b.name));

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kLime, foregroundColor: kInk,
        onPressed: () => showProductForm(context),
        label: const Text('+ Barang', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      ),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const ScreenTitle('Daftar Barang'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            controller: _q, onChanged: (_) => setState(() {}),
            decoration: deco(context, null, hint: 'Cari nama atau kode barang')
                .copyWith(prefixIcon: const Icon(Icons.search), fillColor: Pal.of(context).card),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              PillChip('Semua', s.barangFilter == 'all', () => s.setBarangFilter('all')),
              PillChip('Menipis', s.barangFilter == 'low', () => s.setBarangFilter('low')),
              PillChip('Habis', s.barangFilter == 'out', () => s.setBarangFilter('out')),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: catValue, isExpanded: true, decoration: deco(context, null),
                items: [
                  const DropdownMenuItem(value: '', child: Text('Semua kategori')),
                  ...cats.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                ],
                onChanged: (v) => setState(() => _cat = v ?? ''),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _sort, isExpanded: true, decoration: deco(context, null),
                items: const [
                  DropdownMenuItem(value: 'name', child: Text('Nama A-Z')),
                  DropdownMenuItem(value: 'stock', child: Text('Stok terendah')),
                ],
                onChanged: (v) => setState(() => _sort = v ?? 'name'),
              ),
            ),
          ]),
        ),
        Expanded(
          child: list.isEmpty
              ? EmptyNote(s.active.isEmpty
                  ? 'Belum ada barang. Ketuk + Barang untuk menambah.'
                  : 'Tidak ada barang yang cocok.')
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  children: list.map((p) => ProductRow(p, onTap: () => showDetail(context, p.id))).toList(),
                ),
        ),
      ]),
    );
  }
}
