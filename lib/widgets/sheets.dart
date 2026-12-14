import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import 'common.dart';

/// Membuka panel dari bawah layar.
Future<void> openSheet(BuildContext c, Widget child) {
  final p = Pal.of(c);
  return showModalBottomSheet<void>(
    context: c,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: p.card,
    constraints: const BoxConstraints(maxWidth: 480),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    ),
  );
}

void toast(BuildContext c, String msg) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(msg)));

Widget _title(String t) => Padding(
  padding: const EdgeInsets.only(bottom: 14),
  child: Text(
    t,
    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
  ),
);

Widget _gap([double h = 12]) => SizedBox(height: h);

Widget _err(BuildContext c, String e) => e.isEmpty
    ? const SizedBox(height: 12)
    : Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          e,
          style: TextStyle(
            color: Pal.of(c).bdT,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      );

// ===================== Barang: tambah dan ubah =====================
void showProductForm(BuildContext c, {Product? product}) =>
    openSheet(c, _ProductForm(product: product));

class _ProductForm extends StatefulWidget {
  final Product? product;
  const _ProductForm({this.product});
  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  static const _recommendedCategories = [
    'Sembako',
    'Makanan',
    'Minuman',
    'Kesehatan',
    'Kebersihan',
    'Perlengkapan',
    'Elektronik',
    'Lainnya',
  ];

  late final TextEditingController cName,
      cSku,
      cUnit,
      cCat,
      cBuy,
      cSell,
      cStock,
      cMin,
      cExp;
  String err = '';
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    cName = TextEditingController(text: p?.name ?? '');
    cSku = TextEditingController(text: p?.sku ?? '');
    cUnit = TextEditingController(text: p?.unit ?? '');
    cCat = TextEditingController(text: p?.cat ?? '');
    cBuy = TextEditingController(text: p == null ? '' : plain(p.buy));
    cSell = TextEditingController(text: p == null ? '' : plain(p.sell));
    cStock = TextEditingController();
    cMin = TextEditingController(text: p == null ? '' : plain(p.min));
    cExp = TextEditingController(text: p?.exp ?? '');
  }

  @override
  void dispose() {
    for (final x in [
      cName,
      cSku,
      cUnit,
      cCat,
      cBuy,
      cSell,
      cStock,
      cMin,
      cExp,
    ]) {
      x.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(cExp.text) ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => cExp.text = dayKey(d));
  }

  Future<void> _save() async {
    if (saving) return;
    setState(() {
      saving = true;
      err = '';
    });
    final s = context.read<AppState>();
    final e = await s.saveProduct(
      id: widget.product?.id,
      name: cName.text.trim(),
      sku: cSku.text.trim(),
      unit: cUnit.text.trim(),
      cat: cCat.text.trim(),
      buy: parseNum0(cBuy.text),
      sell: parseNum0(cSell.text),
      min: parseNum0(cMin.text),
      stock: widget.product == null ? parseNum0(cStock.text) : 0,
      exp: cExp.text.trim(),
    );
    if (!mounted) return;
    setState(() => saving = false);
    if (e != null) {
      setState(() => err = e);
      return;
    }
    final m = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    m.showSnackBar(const SnackBar(content: Text('Barang tersimpan')));
  }

  Widget _f(
    TextEditingController c,
    String label, {
    String? hint,
    bool num = false,
  }) => TextField(
    controller: c,
    keyboardType: num
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.text,
    decoration: deco(context, label, hint: hint),
  );

  @override
  Widget build(BuildContext context) {
    final edit = widget.product != null;
    final categories = <String>{
      ..._recommendedCategories,
      ...context.read<AppState>().active.map((p) => p.cat.trim()),
      if (cCat.text.trim().isNotEmpty) cCat.text.trim(),
    }..remove('');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _title(edit ? 'Ubah Barang' : 'Tambah Barang'),
        _f(cName, 'Nama barang', hint: 'Beras Premium 5 kg'),
        _gap(),
        Row(
          children: [
            Expanded(child: _f(cSku, 'Kode (SKU)', hint: 'BRS-001')),
            const SizedBox(width: 12),
            Expanded(child: _f(cUnit, 'Satuan', hint: 'sak / pcs / kg')),
          ],
        ),
        _gap(),
        _f(
          cCat,
          'Kategori',
          hint: 'Pilih rekomendasi atau ketik kategori lain',
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: categories.map((category) {
              final selected =
                  cCat.text.trim().toLowerCase() == category.toLowerCase();
              return ChoiceChip(
                label: Text(category),
                selected: selected,
                onSelected: saving
                    ? null
                    : (value) {
                        if (!value) return;
                        setState(() {
                          cCat.text = category;
                          err = '';
                        });
                      },
              );
            }).toList(),
          ),
        ),
        _gap(),
        Row(
          children: [
            Expanded(child: _f(cBuy, 'Harga beli', hint: '0', num: true)),
            const SizedBox(width: 12),
            Expanded(child: _f(cSell, 'Harga jual', hint: '0', num: true)),
          ],
        ),
        _gap(),
        Row(
          children: [
            Expanded(
              child: edit
                  ? InputDecorator(
                      decoration: deco(context, 'Stok saat ini'),
                      child: Text(
                        '${fmtNum(widget.product!.stock)} ${widget.product!.unit}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    )
                  : _f(cStock, 'Stok awal', hint: '0', num: true),
            ),
            const SizedBox(width: 12),
            Expanded(child: _f(cMin, 'Stok minimum', hint: '5', num: true)),
          ],
        ),
        _gap(),
        TextField(
          controller: cExp,
          readOnly: true,
          onTap: _pickDate,
          decoration: deco(
            context,
            'Tanggal kedaluwarsa (opsional)',
            suffix: cExp.text.isEmpty
                ? const Icon(Icons.calendar_today_outlined)
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => cExp.clear()),
                  ),
          ),
        ),
        _err(context, err),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: saving ? null : _save,
            child: Text(saving ? 'Menyimpan...' : 'Simpan Barang'),
          ),
        ),
        _gap(10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: saving ? null : () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ),
      ],
    );
  }
}

// ===================== Stok masuk, keluar, penyesuaian =====================
void showTxForm(BuildContext c, String type, {int? pid}) =>
    openSheet(c, _TxForm(type: type, pid: pid));

class _TxForm extends StatefulWidget {
  final String type;
  final int? pid;
  const _TxForm({required this.type, this.pid});
  @override
  State<_TxForm> createState() => _TxFormState();
}

class _TxFormState extends State<_TxForm> {
  int? pid;
  final cQty = TextEditingController();
  final cNote = TextEditingController();
  String err = '';
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final a = context.read<AppState>().active;
    pid = widget.pid ?? (a.isNotEmpty ? a.first.id : null);
  }

  @override
  void dispose() {
    cQty.dispose();
    cNote.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final selectedPid = pid;
    if (selectedPid == null || saving) {
      setState(() => err = 'Pilih barang terlebih dahulu.');
      return;
    }
    setState(() {
      saving = true;
      err = '';
    });
    final s = context.read<AppState>();
    final e = await s.doTx(
      selectedPid,
      widget.type,
      parseNum(cQty.text),
      cNote.text.trim(),
    );
    if (!mounted) return;
    setState(() => saving = false);
    if (e != null) {
      setState(() => err = e);
      return;
    }
    final m = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    m.showSnackBar(const SnackBar(content: Text('Transaksi tersimpan')));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final a = s.active;
    final t =
        {
          'in': 'Stok Masuk',
          'out': 'Stok Keluar',
          'adjust': 'Penyesuaian Stok',
        }[widget.type] ??
        'Transaksi';
    if (a.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title('Belum ada barang'),
          const Text('Tambah barang dulu sebelum mencatat stok.'),
          _gap(16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ),
        ],
      );
    }
    final p = a.firstWhere((x) => x.id == pid, orElse: () => a.first);
    final q = parseNum(cQty.text);
    var info = 'Stok saat ini: ${fmtNum(p.stock)} ${p.unit}';
    if (q != null) {
      final after = widget.type == 'in'
          ? p.stock + q
          : widget.type == 'out'
          ? p.stock - q
          : q;
      info += ' · Setelah: ${fmtNum(after)} ${p.unit}';
    }
    final adj = widget.type == 'adjust';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _title(t),
        DropdownButtonFormField<int>(
          initialValue: p.id,
          isExpanded: true,
          decoration: deco(context, 'Barang'),
          items: a
              .map(
                (x) => DropdownMenuItem(
                  value: x.id,
                  child: Text(x.name, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => pid = v),
        ),
        _gap(),
        TextField(
          controller: cQty,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: deco(
            context,
            adj ? 'Stok sebenarnya' : 'Jumlah',
            hint: '0',
          ),
        ),
        _gap(),
        TextField(
          controller: cNote,
          decoration: deco(
            context,
            adj ? 'Alasan (wajib)' : 'Catatan (opsional)',
          ),
        ),
        _gap(),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Pal.of(context).soft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            info,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
        _err(context, err),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: saving ? null : _save,
            child: Text(saving ? 'Menyimpan...' : 'Simpan'),
          ),
        ),
        _gap(10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: saving ? null : () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ),
      ],
    );
  }
}

// ===================== Detail barang =====================
void showDetail(BuildContext c, int id) =>
    openSheet(c, _Detail(id: id, outer: c));

class _Detail extends StatelessWidget {
  final int id;
  final BuildContext outer; // konteks layar, dipakai membuka panel lain
  const _Detail({required this.id, required this.outer});

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final p = s.products.firstWhere((x) => x.id == id);
    final pal = Pal.of(context);
    final hist = s.txs.where((t) => t.pid == id).toList()
      ..sort((a, b) => b.ts.compareTo(a.ts));
    final k = stockKind(p);
    final label = {Kind.ok: 'Aman', Kind.wn: 'Menipis', Kind.bd: 'Habis'}[k]!;
    final dt = DateTime.tryParse(p.exp);
    void go(VoidCallback f) {
      Navigator.pop(context);
      f();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _title(p.name),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: pal.soft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${fmtNum(p.stock)} ${p.unit}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  AppBadge(label, k),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${p.sku} · ${p.cat} · Minimum ${fmtNum(p.min)}\nBeli ${rp(p.buy)} · Jual ${rp(p.sell)}'
                '${dt != null ? '\nKedaluwarsa ${fmtDate(dt)}' : ''}',
                style: TextStyle(color: pal.mut, fontSize: 13),
              ),
            ],
          ),
        ),
        _gap(14),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => go(() => showTxForm(outer, 'in', pid: id)),
                child: const Text('+ Masuk'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () => go(() => showTxForm(outer, 'out', pid: id)),
                child: const Text('- Keluar'),
              ),
            ),
          ],
        ),
        _gap(10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => go(() => showTxForm(outer, 'adjust', pid: id)),
                child: const Text('Penyesuaian'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () => go(() => showProductForm(outer, product: p)),
                child: const Text('Ubah'),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(
            'Riwayat barang',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: pal.mut,
            ),
          ),
        ),
        if (hist.isEmpty)
          const EmptyNote('Belum ada transaksi.')
        else
          ...hist.take(5).map((t) => TxRow(t)),
        _gap(6),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: pal.bdT,
              side: BorderSide(color: pal.bdT, width: 2),
            ),
            onPressed: () => go(
              () => showConfirm(
                outer,
                'Nonaktifkan barang?',
                'Barang tidak akan muncul di daftar dan pilihan transaksi. Riwayatnya tetap tersimpan.',
                'Ya, nonaktifkan',
                () => outer.read<AppState>().deactivate(id),
              ),
            ),
            child: const Text('Nonaktifkan barang'),
          ),
        ),
      ],
    );
  }
}

// ===================== Konfirmasi =====================
Future<void> showConfirm(
  BuildContext c,
  String title,
  String text,
  String okLabel,
  Future<String?> Function() onOk,
) {
  var err = '';
  var saving = false;
  return openSheet(
    c,
    StatefulBuilder(
      builder: (ctx, setState) {
        final pal = Pal.of(ctx);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _title(title),
            Text(text),
            if (err.isNotEmpty) _err(ctx, err),
            _gap(18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: pal.bdT,
                  foregroundColor: Colors.white,
                ),
                onPressed: saving
                    ? null
                    : () async {
                        setState(() => saving = true);
                        final error = await onOk();
                        if (!ctx.mounted) return;
                        if (error != null) {
                          setState(() {
                            saving = false;
                            err = error;
                          });
                          return;
                        }
                        Navigator.pop(ctx);
                      },
                child: Text(saving ? 'Menyimpan...' : okLabel),
              ),
            ),
            _gap(10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: saving ? null : () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
            ),
          ],
        );
      },
    ),
  );
}

// ===================== Pengaturan =====================
void showSettings(BuildContext c) => openSheet(c, _SettingsForm(outer: c));

class _SettingsForm extends StatefulWidget {
  final BuildContext outer;
  const _SettingsForm({required this.outer});
  @override
  State<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<_SettingsForm> {
  late final TextEditingController cShop, cUser;
  late String theme;
  String err = '';
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    cShop = TextEditingController(text: s.shop);
    cUser = TextEditingController(text: s.user);
    theme = s.themeName;
  }

  @override
  void dispose() {
    cShop.dispose();
    cUser.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (saving) return;
    setState(() {
      saving = true;
      err = '';
    });
    final e = await context.read<AppState>().saveSettings(
      cShop.text.trim(),
      cUser.text.trim(),
      theme,
    );
    if (!mounted) return;
    setState(() => saving = false);
    if (e != null) {
      setState(() => err = e);
      return;
    }
    final m = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    m.showSnackBar(const SnackBar(content: Text('Pengaturan tersimpan')));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _title('Pengaturan'),
        TextField(controller: cShop, decoration: deco(context, 'Nama toko')),
        _gap(),
        TextField(controller: cUser, decoration: deco(context, 'Nama petugas')),
        _gap(),
        DropdownButtonFormField<String>(
          initialValue: theme,
          decoration: deco(context, 'Tampilan'),
          items: const [
            DropdownMenuItem(value: 'auto', child: Text('Ikuti sistem')),
            DropdownMenuItem(value: 'light', child: Text('Terang')),
            DropdownMenuItem(value: 'dark', child: Text('Gelap')),
          ],
          onChanged: (v) => setState(() => theme = v ?? 'auto'),
        ),
        _err(context, err),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: saving ? null : _save,
            child: Text(saving ? 'Menyimpan...' : 'Simpan'),
          ),
        ),
      ],
    );
  }
}
