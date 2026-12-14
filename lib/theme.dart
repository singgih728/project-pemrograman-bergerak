import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kLime = Color(0xFFC6F432);
const kInk = Color(0xFF14121F);
const kCoral = Color(0xFFFF6B4A);

/// Palet warna untuk mode terang dan gelap.
class Pal {
  final Color bg, card, ink, mut, ind, onInd, line, soft;
  final Color okB, okT, wnB, wnT, bdB, bdT;
  const Pal({
    required this.bg, required this.card, required this.ink, required this.mut,
    required this.ind, required this.onInd, required this.line, required this.soft,
    required this.okB, required this.okT, required this.wnB, required this.wnT,
    required this.bdB, required this.bdT,
  });

  static const light = Pal(
    bg: Color(0xFFF3F1FF), card: Colors.white, ink: Color(0xFF14121F),
    mut: Color(0xFF5E5A78), ind: Color(0xFF4B3FE0), onInd: Colors.white,
    line: Color(0xFFCFC9F5), soft: Color(0xFFE9E6FF),
    okB: Color(0xFFDDF7E8), okT: Color(0xFF0B6B44),
    wnB: Color(0xFFFFE9B8), wnT: Color(0xFF7A4300),
    bdB: Color(0xFFFFE1DB), bdT: Color(0xFFB3261E),
  );

  static const dark = Pal(
    bg: Color(0xFF14121F), card: Color(0xFF1F1C33), ink: Color(0xFFF3F1FF),
    mut: Color(0xFFB7B2D9), ind: Color(0xFF8C82FF), onInd: Color(0xFF14121F),
    line: Color(0xFF3A3560), soft: Color(0xFF2B2750),
    okB: Color(0xFF12382A), okT: Color(0xFF8FE5B8),
    wnB: Color(0xFF4A3310), wnT: Color(0xFFFFD98A),
    bdB: Color(0xFF4A1D1A), bdT: Color(0xFFFFB4A9),
  );

  static Pal of(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? dark : light;
}

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  final base = ThemeData(brightness: b, useMaterial3: true);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  return base.copyWith(
    colorScheme: ColorScheme.fromSeed(seedColor: p.ind, brightness: b)
        .copyWith(primary: p.ind, onPrimary: p.onInd),
    scaffoldBackgroundColor: p.bg,
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
        .apply(bodyColor: p.ink, displayColor: p.ink),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.ind, foregroundColor: p.onInd,
        minimumSize: const Size(64, 52), shape: shape,
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ind, side: BorderSide(color: p.ind, width: 2),
        minimumSize: const Size(64, 52), shape: shape,
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.card, indicatorColor: p.soft,
    ),
  );
}
