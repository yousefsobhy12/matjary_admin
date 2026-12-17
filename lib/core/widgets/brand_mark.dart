import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';

/// The Matjary "M" mark drawn with widgets (no image asset): white M
/// with the amber bag-handle arc on an indigo tile, matching the
/// customer app logo and the web favicon.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF5B4BD6),
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size * 0.62, size * 0.62),
            painter: _MarkPainter(accent: colors.accent),
          ),
        ],
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final arc = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.11
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(w * 0.28, h * 0.02, w * 0.44, h * 0.4),
      3.14159,
      3.14159,
      false,
      arc,
    );

    final m = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(w * 0.08, h * 0.95)
      ..lineTo(w * 0.08, h * 0.38)
      ..lineTo(w * 0.5, h * 0.72)
      ..lineTo(w * 0.92, h * 0.38)
      ..lineTo(w * 0.92, h * 0.95);
    canvas.drawPath(path, m);
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => accent != oldDelegate.accent;
}
