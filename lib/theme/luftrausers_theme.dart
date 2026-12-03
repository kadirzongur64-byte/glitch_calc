import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LuftrausersPalette {
  static const Color bgDark = Color(0xFF0E100C);
  static const Color screenDark = Color(0xFF171912);
  static const Color oliveDark = Color(0xFF434232);
  static const Color oliveMid = Color(0xFF69674E);
  static const Color oliveLight = Color(0xFF8C8969);
  static const Color khakiCream = Color(0xFFDAD5B2);
  static const Color alertSepia = Color(0xFFB85D3B);
}

TextStyle pixelTextStyle({
  double size = 14,
  Color color = LuftrausersPalette.khakiCream,
  FontWeight weight = FontWeight.normal,
}) {
  return GoogleFonts.pressStart2p(
    fontSize: size,
    color: color,
    fontWeight: weight,
    height: 1.3,
  );
}

class MechanicalBrokenPainter extends CustomPainter {
  final int variant;

  MechanicalBrokenPainter({required this.variant});

  @override
  void paint(Canvas canvas, Size size) {
    final pDark = Paint()..color = LuftrausersPalette.bgDark;
    final pScreen = Paint()..color = LuftrausersPalette.screenDark;
    final pOliveDark = Paint()..color = LuftrausersPalette.oliveDark;
    final pOliveLight = Paint()..color = LuftrausersPalette.oliveLight;
    final pCream = Paint()..color = LuftrausersPalette.khakiCream;

    final double w = size.width;
    final double h = size.height;

    if (variant == 0) {
      // TİP 0: Kapağı tamamen kopmuş tuş (Switch yuvası + artı gövde + yay)
      canvas.drawRect(Rect.fromLTWH(2, 2, w - 4, h - 4), pScreen);
      canvas.drawRect(
        Rect.fromLTWH(6, 6, w - 12, h - 12),
        Paint()
          ..color = LuftrausersPalette.oliveDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );

      final double cx = w / 2;
      final double cy = h * 0.42;
      canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: 18, height: 18), pOliveDark);
      canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: 12, height: 4), pCream);
      canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: 4, height: 12), pCream);

      for (int i = 0; i < 3; i++) {
        final double sy = cy + 13 + (i * 5);
        canvas.drawRect(Rect.fromCenter(center: Offset(cx, sy), width: 12, height: 2), pOliveLight);
      }
    } else if (variant == 1) {
      // TİP 1: Alt yarısı kırılıp kopmuş kapak + sarkan yay
      canvas.drawRect(Rect.fromLTWH(2, h * 0.52, w - 4, h * 0.46), pScreen);

      const int cols = 10;
      final double cw = w / cols;
      for (int i = 0; i < cols; i++) {
        final double jag = (i % 2 == 0) ? -4.0 : 4.0;
        canvas.drawRect(
          Rect.fromLTWH(i * cw, h * 0.48 + jag, cw + 1, 8),
          pDark,
        );
      }

      final double cx = w / 2;
      for (int i = 0; i < 2; i++) {
        canvas.drawRect(
          Rect.fromCenter(center: Offset(cx, h * 0.68 + i * 5), width: 10, height: 2),
          pOliveLight,
        );
      }
    } else {
      // TİP 2: Köşeleri kırılmış ve ortadan çatlamış tuş kapağı
      canvas.drawRect(Rect.fromLTWH(0, h - 14, 14, 14), pDark);
      canvas.drawRect(Rect.fromLTWH(w - 12, 0, 12, 12), pDark);

      const int steps = 12;
      final double sw = w / steps;
      final double sh = h / steps;
      for (int i = 1; i < steps - 1; i++) {
        canvas.drawRect(
          Rect.fromLTWH(w - (i + 1) * sw, i * sh, sw * 1.4, sh * 1.4),
          pDark,
        );
        if (i > 3 && i < 9) {
          canvas.drawRect(
            Rect.fromLTWH(i * sw, i * sh, sw * 1.2, sh * 1.2),
            pDark,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant MechanicalBrokenPainter oldDelegate) =>
      oldDelegate.variant != variant;
}

class PixelButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final bool isStrikethrough;
  final int brokenVariant;
  final EdgeInsetsGeometry padding;

  const PixelButton({
    super.key,
    required this.child,
    required this.onPressed,
    required this.backgroundColor,
    required this.borderColor,
    this.shadowColor = LuftrausersPalette.bgDark,
    this.isStrikethrough = false,
    this.brokenVariant = 0,
    this.padding = const EdgeInsets.all(8),
  });

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null;
    final double offset = (_isPressed && enabled) ? 3.0 : 0.0;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _isPressed = false);
              widget.onPressed!();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _isPressed = false) : null,
      child: Container(
        margin: EdgeInsets.only(top: offset, bottom: 4.0 - offset),
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          border: Border.all(
            color: widget.isStrikethrough
                ? LuftrausersPalette.oliveDark
                : widget.borderColor,
            width: 3,
          ),
          boxShadow: [
            if (!(_isPressed && enabled) && !widget.isStrikethrough)
              BoxShadow(
                color: widget.shadowColor,
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (!(widget.isStrikethrough && widget.brokenVariant == 0))
              Padding(
                padding: widget.padding,
                child: widget.child,
              ),
            if (widget.isStrikethrough)
              Positioned.fill(
                child: CustomPaint(
                  painter: MechanicalBrokenPainter(
                    variant: widget.brokenVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
