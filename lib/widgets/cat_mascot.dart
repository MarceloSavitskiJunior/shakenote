import 'package:flutter/material.dart';

class CatMascot extends StatefulWidget {
  final double size;
  final bool isAnimated;
  final Color? color;

  const CatMascot({
    super.key,
    this.size = 80,
    this.isAnimated = false,
    this.color,
  });

  @override
  State<CatMascot> createState() => _CatMascotState();
}

class _CatMascotState extends State<CatMascot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnim;
  late Animation<double> _blinkAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _floatAnim = Tween<double>(begin: 0, end: 6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _blinkAnim = TweenSequence([
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 1), weight: 88),
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0), weight: 6),
      TweenSequenceItem(tween: Tween<double>(begin: 0, end: 1), weight: 6),
    ]).animate(_controller);

    if (widget.isAnimated) _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? const Color(0xFFFF8C42);
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, widget.isAnimated ? -_floatAnim.value : 0),
        child: CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _CatPainter(color: color, blink: _blinkAnim.value),
        ),
      ),
    );
  }
}

class _CatPainter extends CustomPainter {
  final Color color;
  final double blink;
  _CatPainter({required this.color, this.blink = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final body = Paint()..color = color;
    final bodyDark = Paint()..color = color.withValues(alpha: 0.65);
    final white = Paint()..color = Colors.white;
    final dark = Paint()..color = const Color(0xFF2A1A0A).withValues(alpha: 0.85);

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(s * .5, s * .63), width: s * .58, height: s * .5),
        Radius.circular(s * .18),
      ),
      body,
    );
    // Head
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(s * .5, s * .36), width: s * .54, height: s * .46),
        Radius.circular(s * .2),
      ),
      body,
    );
    // Ears
    void ear(List<Offset> pts, Paint p) {
      final path = Path()..addPolygon(pts, true);
      canvas.drawPath(path, p);
    }
    ear([Offset(s*.22,s*.18),Offset(s*.1,s*.02),Offset(s*.34,s*.16)], body);
    ear([Offset(s*.22,s*.17),Offset(s*.14,s*.06),Offset(s*.31,s*.17)], bodyDark);
    ear([Offset(s*.78,s*.18),Offset(s*.9,s*.02),Offset(s*.66,s*.16)], body);
    ear([Offset(s*.78,s*.17),Offset(s*.86,s*.06),Offset(s*.69,s*.17)], bodyDark);

    // Eyes
    final er = s * .065;
    final le = Offset(s * .36, s * .34);
    final re = Offset(s * .64, s * .34);
    canvas.drawCircle(le, er, dark);
    canvas.drawCircle(re, er, dark);
    if (blink > 0.3) {
      final shine = white..color = white.color.withValues(alpha: blink);
      canvas.drawCircle(Offset(le.dx - er*.3, le.dy - er*.3), er*.3, shine);
      canvas.drawCircle(Offset(re.dx - er*.3, re.dy - er*.3), er*.3, shine);
    }
    if (blink < 0.9) {
      final blinkPaint = Paint()..color = color;
      canvas.drawOval(Rect.fromCenter(center: le, width: er*2.2, height: er*2.2*(1-blink)), blinkPaint);
      canvas.drawOval(Rect.fromCenter(center: re, width: er*2.2, height: er*2.2*(1-blink)), blinkPaint);
    }

    // Nose
    final nose = Paint()..color = const Color(0xFFFF6B9D);
    final np = Path()
      ..moveTo(s*.5, s*.43)..lineTo(s*.46, s*.47)..lineTo(s*.54, s*.47)..close();
    canvas.drawPath(np, nose);

    // Mouth
    final mouth = Paint()
      ..color = dark.color..style = PaintingStyle.stroke
      ..strokeWidth = s*.025..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s*.5,s*.47), Offset(s*.44,s*.51), mouth);
    canvas.drawLine(Offset(s*.5,s*.47), Offset(s*.56,s*.51), mouth);

    // Whiskers
    final wh = Paint()
      ..color = dark.color.withValues(alpha: 0.4)..style = PaintingStyle.stroke
      ..strokeWidth = s*.014..strokeCap = StrokeCap.round;
    for (var pts in [
      [Offset(s*.14,s*.44),Offset(s*.42,s*.46)],
      [Offset(s*.12,s*.48),Offset(s*.41,s*.49)],
      [Offset(s*.14,s*.52),Offset(s*.42,s*.51)],
      [Offset(s*.86,s*.44),Offset(s*.58,s*.46)],
      [Offset(s*.88,s*.48),Offset(s*.59,s*.49)],
      [Offset(s*.86,s*.52),Offset(s*.58,s*.51)],
    ]) canvas.drawLine(pts[0], pts[1], wh);

    // Tail
    final tail = Paint()
      ..color = bodyDark.color..style = PaintingStyle.stroke
      ..strokeWidth = s*.075..strokeCap = StrokeCap.round;
    final tp = Path()..moveTo(s*.72,s*.82)
      ..quadraticBezierTo(s*1.05,s*.75,s*.9,s*.55);
    canvas.drawPath(tp, tail);

    // Belly
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s*.5,s*.68), width: s*.28, height: s*.22),
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );
    // Paws
    for (var cx in [s*.36, s*.58]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx,s*.88), width: s*.18, height: s*.1),
          Radius.circular(s*.06),
        ),
        body,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}