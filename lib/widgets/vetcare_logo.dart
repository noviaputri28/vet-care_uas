import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Logo merek resmi VetCare: perisai lembut bernuansa sage, telapak hewan,
/// dan palang medis di bagian tengah.
class VetCareLogo extends StatelessWidget {
  const VetCareLogo({
    super.key,
    this.size = 46,
    this.borderRadius = 14,
    this.showShadow = true,
  });

  final double size;
  final double borderRadius;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF3E6B54), Color(0xFF244333)],
        ),
        boxShadow: showShadow
            ? <BoxShadow>[
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.24),
                  offset: const Offset(0, 5),
                  blurRadius: 12,
                  spreadRadius: -2,
                ),
                const BoxShadow(
                  color: AppColors.shadowLight,
                  offset: Offset(-2, -2),
                  blurRadius: 6,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: CustomPaint(
          size: Size.square(size),
          painter: const _VetCareLogoPainter(),
        ),
      ),
    );
  }
}

class _VetCareLogoPainter extends CustomPainter {
  const _VetCareLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 100.0;

    canvas.save();
    canvas.translate(size.width / 2.0, size.height / 2.0);
    canvas.scale(0.94, 0.94);
    canvas.translate(-size.width / 2.0, -size.height / 2.0);

    final Path shieldPath = _buildShieldPath(s);
    canvas.drawPath(
      shieldPath,
      Paint()
        ..color = AppColors.sage.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      shieldPath,
      Paint()
        ..color = AppColors.sage.withValues(alpha: 0.34)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9 * s
        ..strokeJoin = StrokeJoin.round,
    );

    final Path pawPath = _buildPawPath(s);

    // Bayangan halus di bawah telapak agar tampak timbul ringan.
    canvas.drawPath(
      pawPath.shift(Offset(0, 1.8 * s)),
      Paint()
        ..color = const Color(0xFF11241A).withValues(alpha: 0.18)
        ..style = PaintingStyle.fill,
    );

    final Path crossPath = _buildCrossPath(s);
    final Path emblemPath = Path.combine(
      PathOperation.difference,
      pawPath,
      crossPath,
    );

    final Paint pawPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[AppColors.white, AppColors.bgMain],
      ).createShader(Rect.fromLTWH(0, 22 * s, size.width, 56 * s));

    canvas.drawPath(emblemPath, pawPaint);
    canvas.restore();
  }

  Path _buildShieldPath(double s) {
    return Path()
      ..moveTo(50.0 * s, 13.5 * s)
      ..cubicTo(61.0 * s, 13.5 * s, 73.5 * s, 17.5 * s, 79.5 * s, 21.5 * s)
      ..cubicTo(83.5 * s, 24.2 * s, 84.8 * s, 28.5 * s, 84.6 * s, 36.0 * s)
      ..cubicTo(84.2 * s, 52.0 * s, 79.0 * s, 67.5 * s, 69.0 * s, 77.5 * s)
      ..cubicTo(62.5 * s, 84.0 * s, 54.5 * s, 87.2 * s, 50.0 * s, 87.2 * s)
      ..cubicTo(45.5 * s, 87.2 * s, 37.5 * s, 84.0 * s, 31.0 * s, 77.5 * s)
      ..cubicTo(21.0 * s, 67.5 * s, 15.8 * s, 52.0 * s, 15.4 * s, 36.0 * s)
      ..cubicTo(15.2 * s, 28.5 * s, 16.5 * s, 24.2 * s, 20.5 * s, 21.5 * s)
      ..cubicTo(26.5 * s, 17.5 * s, 39.0 * s, 13.5 * s, 50.0 * s, 13.5 * s)
      ..close();
  }

  Path _buildPawPath(double s) {
    final Path paw = Path();
    _addRotatedToe(paw, 27.6 * s, 45.8 * s, 5.7 * s, 8.0 * s, -21);
    _addRotatedToe(paw, 41.0 * s, 33.0 * s, 6.1 * s, 8.6 * s, -7);
    _addRotatedToe(paw, 59.0 * s, 33.0 * s, 6.1 * s, 8.6 * s, 7);
    _addRotatedToe(paw, 72.4 * s, 45.8 * s, 5.7 * s, 8.0 * s, 21);

    final Path pad = Path()
      ..moveTo(50.0 * s, 47.0 * s)
      ..cubicTo(56.5 * s, 47.0 * s, 61.5 * s, 53.0 * s, 66.5 * s, 59.0 * s)
      ..cubicTo(70.4 * s, 64.2 * s, 69.4 * s, 74.2 * s, 60.5 * s, 75.7 * s)
      ..cubicTo(55.5 * s, 76.5 * s, 52.2 * s, 74.1 * s, 50.0 * s, 74.1 * s)
      ..cubicTo(47.8 * s, 74.1 * s, 44.5 * s, 76.5 * s, 39.5 * s, 75.7 * s)
      ..cubicTo(30.6 * s, 74.2 * s, 29.6 * s, 64.2 * s, 33.5 * s, 59.0 * s)
      ..cubicTo(38.5 * s, 53.0 * s, 43.5 * s, 47.0 * s, 50.0 * s, 47.0 * s)
      ..close();

    paw.addPath(pad, Offset.zero);
    return paw;
  }

  void _addRotatedToe(
    Path target,
    double cx,
    double cy,
    double rx,
    double ry,
    double angleDeg,
  ) {
    final double rad = angleDeg * math.pi / 180.0;
    final double cosA = math.cos(rad);
    final double sinA = math.sin(rad);
    final Float64List matrix = Float64List.fromList(<double>[
      cosA,
      sinA,
      0,
      0,
      -sinA,
      cosA,
      0,
      0,
      0,
      0,
      1,
      0,
      cx,
      cy,
      0,
      1,
    ]);
    final Path oval = Path()
      ..addOval(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2));
    target.addPath(oval.transform(matrix), Offset.zero);
  }

  Path _buildCrossPath(double s) {
    final double cx = 50.0 * s;
    final double cy = 62.0 * s;
    final double len = 17.6 * s;
    final double thick = 6.0 * s;
    final Radius r = Radius.circular(2.0 * s);

    final Path horizontal = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: len, height: thick),
          r,
        ),
      );
    final Path vertical = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: thick, height: len),
          r,
        ),
      );

    return Path.combine(PathOperation.union, horizontal, vertical);
  }

  @override
  bool shouldRepaint(covariant _VetCareLogoPainter oldDelegate) => false;
}
