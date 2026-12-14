import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'utils.dart';

/// Pusat data dan logika aplikasi. Semua perubahan stok lewat doTx().
class AppState extends ChangeNotifier {
  static const _key = 'stokku_v1';

  List<Product> products = [];
  List<Tx> txs = [];
  int nid = 1;
  String shop = 'Toko Berkah Jaya';
  String user = 'Pemilik';
  String themeName = 'auto'; // auto, light, dark
  String? loadError;

  // Status tampilan yang dibagi antar layar
  int tab = 0;
  String barangFilter = 'all'; // all, low, out

  ThemeMode get themeModeValue => themeName == 'light'
      ? ThemeMode.light
      : themeName == 'dark' ? ThemeMode.dark : ThemeMode.system;

  List<Product> get active => products.where((p) => p.active).toList();

  String nameOf(int id) {
    for (final p in products) {
      if (p.id == id) return p.name;
    }
    return '(dihapus)';
  }

  // ---------- simpan dan muat ----------
  Future<void> load() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final raw = sp.getString(_key);
      if (raw == null) return;

      final m = jsonDecode(raw) as Map<String, dynamic>;
      final loadedNid = m['nid'] as int;
      final loadedShop = m['shop'] as String;
      final loadedUser = m['user'] as String;
      final loadedTheme = m['theme'] as String;
      final loadedProducts = (m['products'] as List)
          .map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
      final loadedTxs = (m['txs'] as List)
          .map((e) => Tx.fromJson(e as Map<String, dynamic>)).toList();

      nid = loadedNid;
      shop = loadedShop;
      user = loadedUser;
      themeName = loadedTheme;
      products = loadedProducts;
      txs = loadedTxs;
    } catch (error) {
      loadError = 'Data lokal tidak dapat dibaca: $error';
    }
  }

  Future<void> _save() async {
    final sp = await SharedPreferences.getInstance();
    final saved = await sp.setString(_key, jsonEncode({
      'nid': nid, 'shop': shop, 'user': user, 'theme': themeName,
      'products': products.map((p) => p.toJson()).toList(),
      'txs': txs.map((t) => t.toJson()).toList(),
    }));
    if (!saved) throw StateError('Penyimpanan lokal menolak perubahan.');
  }

  Future<String?> _commit(VoidCallback apply, VoidCallback rollback) async {
    try {
      apply();
      await _save();
    } catch (error) {
      rollback();
      return 'Gagal menyimpan data: $error';
    }
    notifyListeners();
    return null;
  }

  // ---------- aksi ----------
  void setTab(int i) {
    if (i < 0 || i > 3 || tab == i) return;
    tab = i;
    notifyListeners();
  }

  void setBarangFilter(String f) {
    if (f != 'all' && f != 'low' && f != 'out') return;
    if (barangFilter == f) return;
    barangFilter = f;
    notifyListeners();
  }
  void showLowStock() { barangFilter = 'low'; tab = 1; notifyListeners(); }

  /// Catat transaksi. Mengembalikan pesan error, atau null jika berhasil.
  /// Stok dan riwayat diubah bersamaan supaya selalu konsisten.
  Future<String?> doTx(int pid, String type, double? qty, String note) async {
    final i = products.indexWhere((p) => p.id == pid);
    if (i < 0) return 'Barang tidak ditemukan.';
    if (!products[i].active) return 'Barang ini sudah dinonaktifkan.';
    if (type != 'in' && type != 'out' && type != 'adjust') {
      return 'Jenis transaksi tidak dikenal.';
    }
    final p = products[i];
    double d;
    if (type == 'adjust') {
      if (qty == null || !qty.isFinite || qty < 0) {
        return 'Isi stok sebenarnya dengan angka 0 atau lebih.';
      }
      if (note.trim().isEmpty) return 'Alasan penyesuaian wajib diisi.';
      d = qty - p.stock;
      if (d == 0) return 'Stok sebenarnya sama dengan stok di aplikasi.';
    } else {
      if (qty == null || !qty.isFinite || qty <= 0) {
        return 'Jumlah harus berupa angka lebih dari 0.';
      }
      if (type == 'out' && qty > p.stock) {
        return 'Stok tidak cukup. Stok saat ini ${fmtNum(p.stock)} ${p.unit}.';
      }
      d = type == 'in' ? qty : -qty;
    }
    final oldStock = p.stock;
    final oldNid = nid;
    final tx = Tx(
      id: oldNid, pid: p.id, type: type, qty: type == 'adjust' ? d : qty,
      note: note.trim(), user: user, ts: DateTime.now().millisecondsSinceEpoch,
    );
    return _commit(
      () {
        p.stock = ((oldStock + d) * 1e6).round() / 1e6;
        nid = oldNid + 1;
        txs.add(tx);
      },
      () {
        p.stock = oldStock;
        nid = oldNid;
        txs.remove(tx);
      },
    );
  }

  /// Tambah (id null) atau ubah barang. Mengembalikan pesan error atau null.
  Future<String?> saveProduct({
    int? id, required String name, required String sku, required String unit,
    required String cat, required double? buy, required double? sell,
    required double? min, required double? stock, required String exp,
  }) async {
    final cleanName = name.trim();
    final cleanSku = sku.trim();
    final cleanExp = exp.trim();
    if (cleanName.isEmpty) return 'Nama barang wajib diisi.';
    if (cleanSku.isEmpty) return 'Kode SKU wajib diisi.';
    final dup = products.any((p) =>
        p.sku.trim().toLowerCase() == cleanSku.toLowerCase() && p.id != id);
    if (dup) return 'Kode SKU sudah dipakai barang lain.';
    if (buy == null || sell == null || min == null || stock == null ||
        !buy.isFinite || !sell.isFinite || !min.isFinite || !stock.isFinite ||
        buy < 0 || sell < 0 || min < 0 || stock < 0) {
      return 'Harga dan stok harus berupa angka dan tidak boleh negatif.';
    }
    if (cleanExp.isNotEmpty) {
      final parsed = DateTime.tryParse(cleanExp);
      if (parsed == null || dayKey(parsed) != cleanExp) {
        return 'Tanggal kedaluwarsa tidak valid.';
      }
    }
    final cleanUnit = unit.trim();
    final cleanCat = cat.trim();
    final u = cleanUnit.isEmpty ? 'pcs' : cleanUnit;
    final c = cleanCat.isEmpty ? 'Umum' : cleanCat;
    if (id != null) {
      final i = products.indexWhere((x) => x.id == id);
      if (i < 0) return 'Barang tidak ditemukan.';
      final p = products[i];
      final oldName = p.name, oldSku = p.sku, oldUnit = p.unit;
      final oldCat = p.cat, oldBuy = p.buy, oldSell = p.sell;
      final oldMin = p.min, oldExp = p.exp;
      return _commit(
        () {
          p.name = cleanName; p.sku = cleanSku; p.unit = u; p.cat = c;
          p.buy = buy; p.sell = sell; p.min = min; p.exp = cleanExp;
        },
        () {
          p.name = oldName; p.sku = oldSku; p.unit = oldUnit; p.cat = oldCat;
          p.buy = oldBuy; p.sell = oldSell; p.min = oldMin; p.exp = oldExp;
        },
      );
    }

    final oldNid = nid;
    final p = Product(
      id: oldNid, name: cleanName, sku: cleanSku, cat: c, unit: u,
      buy: buy, sell: sell, stock: stock, min: min, exp: cleanExp,
    );
    final Tx? openingTx = stock > 0
        ? Tx(
            id: oldNid + 1, pid: p.id, type: 'in', qty: stock,
            note: 'Stok awal', user: user,
            ts: DateTime.now().millisecondsSinceEpoch,
          )
        : null;
    return _commit(
      () {
        nid = oldNid + (openingTx == null ? 1 : 2);
        products.add(p);
        if (openingTx != null) txs.add(openingTx);
      },
      () {
        nid = oldNid;
        products.remove(p);
        if (openingTx != null) txs.remove(openingTx);
      },
    );
  }

  Future<String?> deactivate(int id) {
    final i = products.indexWhere((p) => p.id == id);
    if (i < 0) return Future.value('Barang tidak ditemukan.');
    final p = products[i];
    if (!p.active) return Future.value('Barang ini sudah dinonaktifkan.');
    return _commit(
      () => p.active = false,
      () => p.active = true,
    );
  }

  Future<String?> saveSettings(String shopName, String userName, String theme) {
    final cleanShop = shopName.trim();
    final cleanUser = userName.trim();
    if (cleanShop.isEmpty || cleanUser.isEmpty) {
      return Future.value('Nama toko dan petugas wajib diisi.');
    }
    if (theme != 'auto' && theme != 'light' && theme != 'dark') {
      return Future.value('Pilihan tampilan tidak dikenal.');
    }
    final oldShop = shop, oldUser = user, oldTheme = themeName;
    return _commit(
      () { shop = cleanShop; user = cleanUser; themeName = theme; },
      () { shop = oldShop; user = oldUser; themeName = oldTheme; },
    );
  }
}
