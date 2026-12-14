import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stokku_web/screens/home_shell.dart';
import 'package:stokku_web/state.dart';
import 'package:stokku_web/utils.dart';

Widget _screenHarness(int tab) {
  final state = AppState()..tab = tab;
  return ChangeNotifierProvider.value(
    value: state,
    child: const MaterialApp(home: HomeShell()),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Beranda renders inside a vertical list', (tester) async {
    await tester.pumpWidget(_screenHarness(0));

    expect(find.text('Selamat datang'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Laporan renders inside a vertical list', (tester) async {
    await tester.pumpWidget(_screenHarness(3));

    expect(find.text('Stok masuk dan keluar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saves a product using a recommended category', (tester) async {
    final state = AppState()..tab = 1;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: HomeShell()),
      ),
    );

    await tester.tap(find.text('+ Barang'));
    await tester.pumpAndSettle();
    expect(find.text('Sembako'), findsOneWidget);

    await tester.tap(find.text('Sembako'));
    await tester.enterText(find.byType(TextField).at(1), 'Beras');
    await tester.enterText(find.byType(TextField).at(2), 'BRS-001');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Simpan Barang'));
    await tester.tap(find.text('Simpan Barang'));
    await tester.pumpAndSettle();

    expect(
      state.products,
      isNotEmpty,
      reason: find
          .byType(Text)
          .evaluate()
          .map((element) => (element.widget as Text).data)
          .whereType<String>()
          .join(' | '),
    );
    expect(state.products.single.cat, 'Sembako');
    expect(tester.takeException(), isNull);
  });

  test('starts with an empty inventory when no local data exists', () async {
    final state = AppState();

    await state.load();

    expect(state.products, isEmpty);
    expect(state.txs, isEmpty);
    expect(state.loadError, isNull);
  });

  test('keeps entered inventory after loading a new app state', () async {
    final state = AppState();
    await state.load();

    expect(
      await state.saveProduct(
        name: 'Barang Nyata',
        sku: 'REAL-001',
        unit: 'pcs',
        cat: 'Umum',
        buy: 1000,
        sell: 1500,
        min: 1,
        stock: 4,
        exp: '',
      ),
      isNull,
    );
    await Future<void>.delayed(Duration.zero);

    final reloaded = AppState();
    await reloaded.load();

    expect(reloaded.products.single.name, 'Barang Nyata');
    expect(reloaded.products.single.stock, 4);
    expect(reloaded.txs.single.note, 'Stok awal');
  });

  test('does not replace unreadable local data with sample data', () async {
    SharedPreferences.setMockInitialValues({'stokku_v1': '{invalid'});
    final state = AppState();

    await state.load();

    final preferences = await SharedPreferences.getInstance();
    expect(state.loadError, isNotNull);
    expect(state.products, isEmpty);
    expect(preferences.getString('stokku_v1'), '{invalid');
  });

  test('validates product and stock transaction changes', () async {
    final state = AppState();

    expect(
      await state.saveProduct(
        name: 'Beras',
        sku: 'BRS-001',
        unit: 'kg',
        cat: 'Sembako',
        buy: 10000,
        sell: 12000,
        min: 2,
        stock: 5,
        exp: '',
      ),
      isNull,
    );

    final product = state.products.single;
    expect(product.stock, 5);
    expect(
      await state.doTx(product.id, 'out', 6, ''),
      'Stok tidak cukup. Stok saat ini 5 kg.',
    );
    expect(product.stock, 5);

    expect(await state.doTx(product.id, 'out', 2, ''), isNull);
    expect(product.stock, 3);
    expect(state.txs.last.type, 'out');
    expect(state.txs.last.qty, 2);
  });

  test('rejects duplicate SKU without case sensitivity', () async {
    final state = AppState();

    await state.saveProduct(
      name: 'Beras',
      sku: 'BRS-001',
      unit: 'kg',
      cat: 'Sembako',
      buy: 10000,
      sell: 12000,
      min: 2,
      stock: 5,
      exp: '',
    );

    expect(
      await state.saveProduct(
        name: 'Gula',
        sku: 'brs-001',
        unit: 'kg',
        cat: 'Sembako',
        buy: 8000,
        sell: 10000,
        min: 2,
        stock: 3,
        exp: '',
      ),
      'Kode SKU sudah dipakai barang lain.',
    );
    expect(state.products, hasLength(1));
  });

  test('rejects invalid transaction types and non-finite quantities', () async {
    final state = AppState();
    await state.load();
    await state.saveProduct(
      name: 'Barang',
      sku: 'BRG-001',
      unit: 'pcs',
      cat: 'Umum',
      buy: 1000,
      sell: 1200,
      min: 0,
      stock: 5,
      exp: '',
    );
    final product = state.products.single;

    expect(await state.doTx(product.id, 'other', 1, ''), isNotNull);
    expect(await state.doTx(product.id, 'in', double.infinity, ''), isNotNull);
    expect(await state.doTx(product.id, 'in', double.nan, ''), isNotNull);
    expect(product.stock, 5);
    expect(state.txs, hasLength(1));
  });

  test('records stock adjustments as signed differences', () async {
    final state = AppState();
    await state.load();
    await state.saveProduct(
      name: 'Barang',
      sku: 'BRG-002',
      unit: 'pcs',
      cat: 'Umum',
      buy: 1000,
      sell: 1200,
      min: 0,
      stock: 5,
      exp: '',
    );
    final product = state.products.single;

    expect(await state.doTx(product.id, 'adjust', 2, 'Hitung ulang'), isNull);
    expect(product.stock, 2);
    expect(state.txs.last.type, 'adjust');
    expect(state.txs.last.qty, -3);
    expect(state.txs.last.note, 'Hitung ulang');
  });

  test('persists settings and product edits without changing stock', () async {
    final state = AppState();
    await state.load();
    await state.saveProduct(
      name: 'Barang',
      sku: 'BRG-004',
      unit: 'pcs',
      cat: 'Umum',
      buy: 1000,
      sell: 1200,
      min: 1,
      stock: 5,
      exp: '',
    );
    final product = state.products.single;

    expect(
      await state.saveProduct(
        id: product.id,
        name: 'Barang Baru',
        sku: 'BRG-004',
        unit: ' box ',
        cat: ' Perlengkapan ',
        buy: 1100,
        sell: 1500,
        min: 2,
        stock: 0,
        exp: '',
      ),
      isNull,
    );
    expect(product.name, 'Barang Baru');
    expect(product.unit, 'box');
    expect(product.cat, 'Perlengkapan');
    expect(product.stock, 5);
    expect(
      await state.saveSettings(' Toko Baru ', ' Petugas ', 'dark'),
      isNull,
    );

    final reloaded = AppState();
    await reloaded.load();
    expect(reloaded.shop, 'Toko Baru');
    expect(reloaded.user, 'Petugas');
    expect(reloaded.themeName, 'dark');
    expect(reloaded.products.single.stock, 5);
  });

  test(
    'deactivating a product keeps history and blocks new transactions',
    () async {
      final state = AppState();
      await state.load();
      await state.saveProduct(
        name: 'Barang',
        sku: 'BRG-005',
        unit: 'pcs',
        cat: 'Umum',
        buy: 1000,
        sell: 1200,
        min: 0,
        stock: 5,
        exp: '',
      );
      final product = state.products.single;

      expect(await state.deactivate(product.id), isNull);
      expect(state.active, isEmpty);
      expect(state.txs, hasLength(1));
      expect(await state.doTx(product.id, 'out', 1, ''), isNotNull);

      final reloaded = AppState();
      await reloaded.load();
      expect(reloaded.products.single.active, isFalse);
      expect(reloaded.txs, hasLength(1));
    },
  );

  test('rejects invalid expiry dates and stale product edits', () async {
    final state = AppState();
    await state.load();

    expect(
      await state.saveProduct(
        name: 'Barang',
        sku: 'BRG-003',
        unit: 'pcs',
        cat: 'Umum',
        buy: 1000,
        sell: 1200,
        min: 0,
        stock: 0,
        exp: '2026-02-31',
      ),
      isNotNull,
    );
    expect(
      await state.saveProduct(
        id: 99,
        name: 'Tidak ada',
        sku: 'BRG-099',
        unit: 'pcs',
        cat: 'Umum',
        buy: 1000,
        sell: 1200,
        min: 0,
        stock: 0,
        exp: '',
      ),
      'Barang tidak ditemukan.',
    );
    expect(state.products, isEmpty);
  });

  test('parses comma decimals and rejects non-finite numbers', () {
    expect(parseNum('2,5'), 2.5);
    expect(parseNum('NaN'), isNull);
    expect(parseNum('Infinity'), isNull);
  });
}
