import 'dart:math';

import 'package:flutter/material.dart';

import '../controller.dart';

/// Pip. One hand, always: it's holding the spatula. The other sleeve is
/// pinned, because he lost that one cooking.
class PipView extends StatefulWidget {
  const PipView({super.key, required this.mood, this.size = 120, this.onTap});

  final Mood mood;
  final double size;
  final VoidCallback? onTap;

  @override
  State<PipView> createState() => _PipViewState();
}

class _PipViewState extends State<PipView> with SingleTickerProviderStateMixin {
  late final _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hold still for anyone who's asked their phone for less motion.
    if (MediaQuery.disableAnimationsOf(context)) {
      _bob.stop();
    } else if (!_bob.isAnimating) {
      _bob.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Pip, a small chef with one hand',
    hint: 'Ask what happened to his hand',
    button: widget.onTap != null,
    child: GestureDetector(
      onTap: widget.onTap,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size(widget.size * 0.8, widget.size),
          painter: PipPainter(mood: widget.mood, bob: _bob),
        ),
      ),
    ),
  );
}

class PipPainter extends CustomPainter {
  PipPainter({this.mood = Mood.cheeky, this.bob}) : super(repaint: bob);

  final Mood mood;
  final Animation<double>? bob;

  static const _ink = Color(0xFF3A2A20);
  static const _skin = Color(0xFFEDB98A);
  static const _white = Color(0xFFFFFDF8);
  static const _teal = Color(0xFF2F8596);
  static const _pocket = Color(0xFF56AFC0);
  static const _scarf = Color(0xFFF2672E);

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 160 x 200 board.
    final k = min(size.width / 160, size.height / 200);
    canvas.translate((size.width - 160 * k) / 2, size.height - 200 * k);
    canvas.scale(k);

    final t = Curves.easeInOut.transform(bob?.value ?? 0);
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Paint fill(Color c) => Paint()..color = c;
    void shape(Path p, Color c) => canvas
      ..drawPath(p, fill(c))
      ..drawPath(p, line);
    Path rr(double l, double top, double r, double b, double rad) =>
        Path()..addRRect(RRect.fromLTRBR(l, top, r, b, Radius.circular(rad)));

    // Legs and shoes
    shape(rr(58, 172, 76, 192, 5), const Color(0xFF4A5568));
    shape(rr(86, 172, 104, 192, 5), const Color(0xFF4A5568));
    shape(rr(52, 186, 78, 197, 6), _ink);
    shape(rr(84, 186, 110, 197, 6), _ink);

    canvas.save();
    canvas.translate(0, t * 2.5);

    // The spatula, and the one hand holding it
    canvas.save();
    canvas.translate(32, 152);
    canvas.rotate(
      0.22 + (mood == Mood.shouting ? sin(t * pi) * 0.25 : t * 0.05),
    );
    shape(rr(-3.5, -14, 3.5, 24, 3), const Color(0xFF8A5A3C));
    shape(rr(-10, 22, 10, 42, 3), const Color(0xFFC3CAD3));
    for (final x in [-4.5, 0.0, 4.5]) {
      canvas.drawLine(Offset(x, 28), Offset(x, 36), line..strokeWidth = 2);
    }
    line.strokeWidth = 3.5;
    canvas.restore();

    // Sleeves. The right one is folded over and pinned.
    final left = Path()
      ..moveTo(56, 122)
      ..quadraticBezierTo(36, 128, 26, 144)
      ..lineTo(41, 154)
      ..quadraticBezierTo(48, 144, 60, 142)
      ..close();
    shape(left, _white);
    canvas
      ..drawCircle(const Offset(32, 152), 8.5, fill(_skin))
      ..drawCircle(const Offset(32, 152), 8.5, line);
    final right = Path()
      ..moveTo(104, 122)
      ..quadraticBezierTo(122, 127, 128, 142)
      ..quadraticBezierTo(131, 153, 121, 154)
      ..quadraticBezierTo(111, 153, 100, 142)
      ..close();
    shape(right, _white);
    canvas
      ..drawLine(
        const Offset(112, 146),
        const Offset(126, 143),
        line..strokeWidth = 2.5,
      )
      ..drawCircle(const Offset(119, 149.5), 2.2, fill(_scarf));
    line.strokeWidth = 3.5;

    // Body, apron, pocket
    shape(rr(50, 114, 110, 178, 18), _white);
    shape(rr(56, 132, 104, 180, 9), _teal);
    shape(rr(68, 148, 92, 164, 4), _pocket);

    // Neckerchief
    shape(
      Path()
        ..moveTo(60, 116)
        ..lineTo(100, 116)
        ..lineTo(80, 134)
        ..close(),
      _scarf,
    );

    // Head
    shape(Path()..addOval(const Rect.fromLTRB(34, 48, 126, 122)), _skin);

    // Hat
    final hat = Path()
      ..moveTo(47, 66)
      ..lineTo(45, 48)
      ..cubicTo(22, 44, 26, 14, 50, 18)
      ..cubicTo(58, 0, 102, 0, 110, 18)
      ..cubicTo(134, 14, 138, 44, 115, 48)
      ..lineTo(113, 66)
      ..quadraticBezierTo(80, 56, 47, 66)
      ..close();
    shape(hat, _white);
    canvas
      ..drawLine(
        const Offset(62, 34),
        const Offset(64, 46),
        line..strokeWidth = 2.5,
      )
      ..drawLine(const Offset(98, 34), const Offset(96, 46), line);
    line.strokeWidth = 3.5;

    _face(canvas, line, fill);
    canvas.restore();
  }

  void _face(Canvas canvas, Paint line, Paint Function(Color) fill) {
    final blush = fill(const Color(0x88F07B5A));
    canvas
      ..drawOval(
        Rect.fromCenter(center: const Offset(50, 98), width: 15, height: 9),
        blush,
      )
      ..drawOval(
        Rect.fromCenter(center: const Offset(110, 98), width: 15, height: 9),
        blush,
      );

    void eye(double x) => canvas
      ..drawCircle(Offset(x, 87), 5.2, fill(_ink))
      ..drawCircle(Offset(x + 1.6, 85), 1.7, fill(Colors.white));

    switch (mood) {
      case Mood.happy:
        eye(64);
        eye(96);
        canvas.drawArc(
          const Rect.fromLTRB(68, 90, 92, 108),
          0.25,
          pi - 0.5,
          false,
          line,
        );
      case Mood.cheeky:
        eye(64);
        eye(96);
        canvas
          ..drawLine(const Offset(88, 75), const Offset(103, 72), line)
          ..drawPath(
            Path()
              ..moveTo(69, 101)
              ..quadraticBezierTo(84, 112, 94, 97),
            line,
          );
      case Mood.shouting:
        eye(64);
        eye(96);
        canvas
          ..drawLine(const Offset(55, 74), const Offset(71, 80), line)
          ..drawLine(const Offset(105, 74), const Offset(89, 80), line);
        final mouth = Path()..addOval(const Rect.fromLTRB(69, 94, 91, 114));
        canvas
          ..drawPath(mouth, fill(const Color(0xFF8E2F2A)))
          ..drawPath(mouth, line);
      case Mood.sleepy:
        canvas
          ..drawArc(
            const Rect.fromLTRB(56, 80, 72, 92),
            0.2,
            pi - 0.4,
            false,
            line,
          )
          ..drawArc(
            const Rect.fromLTRB(88, 80, 104, 92),
            0.2,
            pi - 0.4,
            false,
            line,
          )
          ..drawArc(
            const Rect.fromLTRB(73, 96, 87, 106),
            0.3,
            pi - 0.6,
            false,
            line,
          );
    }
  }

  @override
  bool shouldRepaint(PipPainter old) => old.mood != mood || old.bob != bob;
}
