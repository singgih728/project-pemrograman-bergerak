import 'package:intl/intl.dart';
import 'models.dart';

final _n = NumberFormat('#,##0.##', 'id_ID');
final _r = NumberFormat('#,##0', 'id_ID');
final _d = DateFormat('d MMM y', 'id_ID');
final _t = DateFormat('HH.mm');
final _k = DateFormat('yyyy-MM-dd');

String fmtNum(num n) => _n.format(n); // 2,5 atau 42
String rp(num n) => 'Rp ${_r.format(n.round())}';
String fmtDate(DateTime d) => _d.format(d);
String fmtTime(int ts) => _t.format(DateTime.fromMillisecondsSinceEpoch(ts));
String dayKey(DateTime d) => _k.format(d);
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Ubah teks jadi angka. Koma dianggap koma desimal. Null jika format salah.
double? parseNum(String s) {
  final t = s.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  final value = double.tryParse(t);
  return value != null && value.isFinite ? value : null;
}

/// Seperti parseNum, tetapi teks kosong dianggap 0.
double? parseNum0(String s) => s.trim().isEmpty ? 0 : parseNum(s);

String plain(double n) => n == n.roundToDouble() ? n.toInt().toString() : n.toString();

/// Sisa hari menuju kedaluwarsa (negatif = sudah lewat), null jika tidak ada tanggal.
int? daysLeft(Product p) {
  if (p.exp.isEmpty) return null;
  final d = DateTime.tryParse(p.exp);
  if (d == null) return null;
  return dateOnly(d).difference(dateOnly(DateTime.now())).inDays;
}
