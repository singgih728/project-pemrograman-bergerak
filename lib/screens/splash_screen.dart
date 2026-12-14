import 'package:flutter/material.dart';
import '../theme.dart';
import 'home_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const HomeShell(),
        transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      ));
    });
  }

  Widget _circle(double size, Color c) => Container(
      width: size, height: size, decoration: BoxDecoration(color: c, shape: BoxShape.circle));

  @override
  Widget build(BuildContext context) {
    const indigo = Color(0xFF4B3FE0);
    return Scaffold(
      backgroundColor: indigo,
      body: Stack(children: [
        Positioned(right: -70, top: -70, child: _circle(220, const Color(0xFF6256F0))),
        Positioned(left: -60, bottom: 90, child: _circle(180, kLime)),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Transform.rotate(
              angle: -0.1,
              child: Container(
                width: 104, height: 104,
                decoration: BoxDecoration(color: kLime, borderRadius: BorderRadius.circular(32)),
                child: const Icon(Icons.inventory_2_outlined, size: 56, color: kInk),
              ),
            ),
            const SizedBox(height: 20),
            const Text('StokKu',
                style: TextStyle(color: Colors.white, fontSize: 46, fontWeight: FontWeight.w800, letterSpacing: -1)),
            const SizedBox(height: 8),
            const Text('Stok rapi, usaha jalan terus',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 24),
            Row(mainAxisSize: MainAxisSize.min, children: [
              _circle(10, kLime), const SizedBox(width: 8),
              _circle(10, Colors.white), const SizedBox(width: 8),
              _circle(10, const Color(0xFF9A92F5)),
            ]),
          ]),
        ),
        const Positioned(
          left: 0, right: 0, bottom: 32,
          child: Text('Versi 1.0', textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFE3E0FF), fontWeight: FontWeight.w600, fontSize: 13)),
        ),
      ]),
    );
  }
}
