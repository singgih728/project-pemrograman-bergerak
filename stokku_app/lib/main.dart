import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => Stok()..muat(), child: const MyApp()),
  );
}

class Stok extends ChangeNotifier {
  List<Map<String, dynamic>> barang = [];

  Future<void> muat() async {
    final p = await SharedPreferences.getInstance();
    final data = jsonDecode(p.getString('barang') ?? '[]') as List;
    barang = data.cast<Map<String, dynamic>>();
    notifyListeners();
  }

  Future<void> simpan() async {
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString('barang', jsonEncode(barang));
  }

  void tambah(String nama, int harga, int jumlah) {
    barang.add({'nama': nama, 'harga': harga, 'jumlah': jumlah});
    simpan();
  }

  void ubah(int i, int selisih) {
    if (barang[i]['jumlah'] + selisih < 0) return;
    barang[i]['jumlah'] += selisih;
    simpan();
  }

  void hapus(int i) {
    barang.removeAt(i);
    simpan();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stokku',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const Beranda(),
    );
  }
}

class Beranda extends StatelessWidget {
  const Beranda({super.key});

  void formTambah(BuildContext context) {
    final nama = TextEditingController();
    final harga = TextEditingController();
    final jumlah = TextEditingController();

    showDialog(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Tambah Barang'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nama,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: harga,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga'),
              ),
              TextField(
                controller: jumlah,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Jumlah'),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () {
              if (nama.text.trim().isEmpty) return;
              context.read<Stok>().tambah(
                nama.text.trim(),
                int.tryParse(harga.text) ?? 0,
                int.tryParse(jumlah.text) ?? 0,
              );
              Navigator.pop(dialog);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stok = context.watch<Stok>();
    final rupiah = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Stokku')),
      body: stok.barang.isEmpty
          ? const Center(child: Text('Belum ada barang'))
          : ListView.builder(
              itemCount: stok.barang.length,
              itemBuilder: (_, i) {
                final b = stok.barang[i];
                return ListTile(
                  title: Text(b['nama']),
                  subtitle: Text(rupiah.format(b['harga'])),
                  onLongPress: () => stok.hapus(i),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () => stok.ubah(i, -1),
                      ),
                      Text('${b['jumlah']}'),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => stok.ubah(i, 1),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => formTambah(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
