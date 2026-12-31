import 'package:material_ui/material_ui.dart';

/// The app's bell. Android's launch screen draws the same shape, from
/// `android/app/src/main/res/drawable/splash_bell.xml`.
class Bell extends StatelessWidget {
  const Bell({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _BellPainter(color));
}

class _BellPainter extends CustomPainter {
  const _BellPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 108);
    final fill = Paint()..color = color;
    final body = Path()
      ..moveTo(54, 31)
      ..cubicTo(42, 31, 36, 39, 35, 51)
      ..cubicTo(34, 62, 31, 67, 27, 71)
      ..lineTo(81, 71)
      ..cubicTo(77, 67, 74, 62, 73, 51)
      ..cubicTo(72, 39, 66, 31, 54, 31)
      ..close();
    canvas
      ..drawCircle(const Offset(54, 79), 5, fill)
      ..drawCircle(
        const Offset(54, 27),
        4,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      )
      ..drawPath(body, fill)
      ..drawRRect(
        RRect.fromLTRBR(25, 72.5, 83, 77.5, const Radius.circular(2.5)),
        fill,
      );
  }

  @override
  bool shouldRepaint(_BellPainter old) => old.color != color;
}
