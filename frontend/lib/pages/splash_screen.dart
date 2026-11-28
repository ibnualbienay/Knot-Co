
import 'package:flutter/material.dart';
import 'login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Color _cream = Color(0xFFFFF9F1);
  static const Color _brown = Color(0xFF382D27);
  static const Color _terracotta = Color(0xFFB96848);
  static const Color _beige = Color(0xFFF1E5D6);

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
        ),
      );
    });
  }

  Widget _circle({
    required double size,
    required Color color,
    bool outlined = false,
    double borderWidth = 1.5,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: outlined ? Colors.transparent : color,
        border: outlined
            ? Border.all(
                color: color,
                width: borderWidth,
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final bool isDesktop = width >= 850;

          final double logoSize = isDesktop
              ? 145
              : width >= 600
                  ? 130
                  : 115;

          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // LINGKARAN KANAN ATAS
              Positioned(
                right: -105,
                top: -75,
                child: _circle(
                  size: isDesktop ? 250 : 195,
                  color: _beige,
                ),
              ),

              Positioned(
                right: -35,
                top: 55,
                child: _circle(
                  size: isDesktop ? 125 : 95,
                  color: _terracotta.withOpacity(0.16),
                  outlined: true,
                  borderWidth: 2,
                ),
              ),

              // LINGKARAN KIRI BAWAH
              Positioned(
                left: -115,
                bottom: -85,
                child: _circle(
                  size: isDesktop ? 270 : 205,
                  color: _terracotta.withOpacity(0.13),
                ),
              ),

              Positioned(
                left: -40,
                bottom: 55,
                child: _circle(
                  size: isDesktop ? 125 : 95,
                  color: _beige,
                  outlined: true,
                  borderWidth: 2,
                ),
              ),

              // LOGO DAN NAMA BRAND
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/logo.png',
                        width: logoSize,
                        height: logoSize,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(height: 18),

                      Text(
                        'KNOT & CO.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontSize: isDesktop ? 39 : 34,
                          fontWeight: FontWeight.w700,
                          letterSpacing: isDesktop ? 5 : 4,
                          color: _brown,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
