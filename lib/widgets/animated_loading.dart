import 'package:flutter/material.dart';

class AnimatedColorLoadingIndicator extends StatefulWidget {
  final double size;
  final double strokeWidth;

  const AnimatedColorLoadingIndicator({
    super.key,
    this.size = 50,
    this.strokeWidth = 3.5,
  });

  @override
  State<AnimatedColorLoadingIndicator> createState() =>
      _AnimatedColorLoadingIndicatorState();
}

class _AnimatedColorLoadingIndicatorState
    extends State<AnimatedColorLoadingIndicator> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _colorController;

  @override
  void initState() {
    super.initState();

    // Controller untuk rotasi (putaran)
    _rotationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();

    // Controller untuk perubahan warna (setiap 2 detik, putaran 2x)
    _colorController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Color _getColor(double value) {
    // Dari biru (0.0) ke merah (1.0)
    if (value < 0.5) {
      // Biru ke Cyan
      return Color.lerp(
        Colors.blue,
        Colors.cyan,
        value * 2,
      )!;
    } else {
      // Cyan ke Merah
      return Color.lerp(
        Colors.cyan,
        Colors.red,
        (value - 0.5) * 2,
      )!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_rotationController, _colorController]),
      builder: (context, child) {
        return Transform.rotate(
          angle: _rotationController.value * 2 * 3.14159,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CircularProgressIndicator(
              strokeWidth: widget.strokeWidth,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getColor(_colorController.value).withOpacity(0.9),
              ),
            ),
          ),
        );
      },
    );
  }
}
