import 'package:flutter/material.dart';

class SarprasLogo extends StatelessWidget {
  final double size;
  final bool showOnlyLogo;

  const SarprasLogo({
    super.key,
    this.size = 100,
    this.showOnlyLogo = false,
  });

  @override
  Widget build(BuildContext context) {
    // Tampilkan hanya logo
    if (showOnlyLogo) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E3A8A).withOpacity(0.15),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Image.asset(
          'lib/widgets/logo1.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
      );
    }

    // Tampilkan hanya teks SARPRAS-Go
    return Image.asset(
      'lib/widgets/SARPRAS-Go.png',
      height: size,
      fit: BoxFit.contain,
    );
  }
}

