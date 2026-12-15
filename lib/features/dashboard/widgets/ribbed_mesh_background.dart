import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Used exclusively by hero bento cards — pure vector ribs over a
/// multi-stop gradient. No blur, no BackdropFilter.
class RibbedMeshBackground extends StatelessWidget {
  const RibbedMeshBackground({
    super.key,
    required this.gradient,
    required this.borderRadius,
    this.child,
  });

  final Gradient gradient;
  final BorderRadius borderRadius;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: CustomPaint(
        painter: _RibbedMeshPainter(gradient: gradient),
        child: child,
      ),
    );
  }
}

class _RibbedMeshPainter extends CustomPainter {
  const _RibbedMeshPainter({required this.gradient});

  final Gradient gradient;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Base mesh gradient.
    canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));

    // 2. Soft vertical sheen for depth.
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.14),
          Colors.transparent,
          Colors.black.withValues(alpha: 0.18),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(rect)
      ..blendMode = BlendMode.softLight;
    canvas.drawRect(rect, sheenPaint);

    // 3. Pleated ribs: vertical strokes with a slow sinusoidal drift
    //    and a horizontal color sweep, low alpha so the gradient leads.
    final ribPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withValues(alpha: 0.18),
          Colors.white.withValues(alpha: 0.03),
          Colors.black.withValues(alpha: 0.16),
          Colors.white.withValues(alpha: 0.14),
          Colors.black.withValues(alpha: 0.10),
        ],
        stops: const [0.0, 0.25, 0.52, 0.78, 1.0],
      ).createShader(rect);

    const double spacing = 3.0;
    const double amplitude = 7.0;
    const double step = 6.0;

    for (double x = -amplitude; x <= size.width + amplitude; x += spacing) {
      final path = Path()..moveTo(x, -2);
      for (double y = 0; y <= size.height + step; y += step) {
        final progress = (y / size.height).clamp(0.0, 1.0);
        final drift =
            math.sin(progress * math.pi * 2 + x * 0.055) * amplitude * progress;
        path.lineTo(x + drift, y);
      }
      canvas.drawPath(path, ribPaint);
    }

    // 4. Subtle radial glow in the upper-left corner.
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.7, -0.9),
        radius: 1.3,
        colors: [Colors.white.withValues(alpha: 0.20), Colors.transparent],
      ).createShader(rect)
      ..blendMode = BlendMode.softLight;
    canvas.drawRect(rect, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _RibbedMeshPainter oldDelegate) {
    return oldDelegate.gradient != gradient;
  }
}