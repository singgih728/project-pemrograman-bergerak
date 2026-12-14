/// Data barang.
class Product {
  int id;
  String name, sku, cat, unit, exp; // exp berformat yyyy-MM-dd, kosong jika tidak ada
  double buy, sell, stock, min;
  bool active;

  Product({
    required this.id, required this.name, required this.sku, required this.cat,
    required this.unit, required this.buy, required this.sell,
    required this.stock, required this.min, this.exp = '', this.active = true,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as int, name: j['name'] as String, sku: j['sku'] as String,
        cat: j['cat'] as String, unit: j['unit'] as String,
        buy: (j['buy'] as num).toDouble(), sell: (j['sell'] as num).toDouble(),
        stock: (j['stock'] as num).toDouble(), min: (j['min'] as num).toDouble(),
        exp: j['exp'] as String, active: j['active'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'sku': sku, 'cat': cat, 'unit': unit,
        'buy': buy, 'sell': sell, 'stock': stock, 'min': min,
        'exp': exp, 'active': active,
      };
}

/// Data transaksi stok. type: 'in', 'out', atau 'adjust'.
class Tx {
  int id, pid, ts; // ts = milidetik sejak epoch
  String type, note, user;
  double qty; // untuk 'adjust' berisi selisih bertanda

  Tx({
    required this.id, required this.pid, required this.type, required this.qty,
    required this.note, required this.user, required this.ts,
  });

  factory Tx.fromJson(Map<String, dynamic> j) => Tx(
        id: j['id'] as int, pid: j['pid'] as int, type: j['type'] as String,
        qty: (j['qty'] as num).toDouble(), note: j['note'] as String,
        user: j['user'] as String, ts: j['ts'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'pid': pid, 'type': type, 'qty': qty,
        'note': note, 'user': user, 'ts': ts,
      };
}
