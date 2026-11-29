import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Circular sci-fi "3D" orb: tilted orbit rings, travelling particles,
/// tick ring and a shaded sphere in the middle.
class TechOrb extends StatefulWidget {
  final double size;
  final double opacity;

  const TechOrb({Key? key, this.size = 128, this.opacity = 1.0})
      : super(key: key);

  @override
  State<TechOrb> createState() => _TechOrbState();
}

class _TechOrbState extends State<TechOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 16))
          ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: Opacity(
        opacity: widget.opacity,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            size: Size.square(widget.size),
            painter: _TechOrbPainter(t: _controller.value, isDark: isDark),
          ),
        ),
      ),
    );
  }
}

class _TechOrbPainter extends CustomPainter {
  final double t;
  final bool isDark;

  _TechOrbPainter({required this.t, required this.isDark});

  static const _cyan = Color(0xFF00E5FF);
  static const _blue = Color(0xFF0071FF);
  static const _violet = Color(0xFF7C4DFF);

  Offset _rotate(Offset p, double a) => Offset(
        p.dx * math.cos(a) - p.dy * math.sin(a),
        p.dx * math.sin(a) + p.dy * math.cos(a),
      );

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final angle = t * math.pi * 2;

    _paintGlow(canvas, c, r);
    _paintTicks(canvas, c, r * 0.94, angle * 0.12, r);

    final rings = [
      _Ring(radius: r * 0.78, squash: 0.32, rotation: angle * 0.55, color: _cyan),
      _Ring(
          radius: r * 0.64,
          squash: 0.56,
          rotation: -angle * 0.9 + 0.7,
          color: _blue),
      _Ring(
          radius: r * 0.50,
          squash: 0.80,
          rotation: angle * 1.35 + 2.1,
          color: _violet),
    ];

    for (final ring in rings) {
      _paintOrbit(canvas, c, ring, r);
    }

    _paintParticle(canvas, c, rings[0], rings[0].rotation + 1.1, r);
    _paintParticle(canvas, c, rings[0], rings[0].rotation + math.pi, r);
    _paintParticle(canvas, c, rings[1], rings[1].rotation + 2.4, r);
    _paintParticle(canvas, c, rings[2], rings[2].rotation + 0.5, r);

    _paintSphere(canvas, c, r, angle);
  }

  void _paintGlow(Canvas canvas, Offset c, double r) {
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          _blue.withOpacity(isDark ? 0.20 : 0.10),
          _cyan.withOpacity(0.05),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, glow);
  }

  void _paintTicks(
      Canvas canvas, Offset c, double radius, double rotation, double r) {
    final paint = Paint()
      ..color = _blue.withOpacity(isDark ? 0.38 : 0.28)
      ..strokeWidth = r * 0.007
      ..strokeCap = StrokeCap.round;
    const count = 48;
    for (var i = 0; i < count; i++) {
      final a = rotation + i * 2 * math.pi / count;
      final dir = Offset(math.cos(a), math.sin(a));
      final long = i % 4 == 0;
      canvas.drawLine(
        c + dir * radius,
        c + dir * (radius - (long ? r * 0.075 : r * 0.038)),
        paint,
      );
    }
  }

  void _paintOrbit(Canvas canvas, Offset c, _Ring ring, double r) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(ring.rotation);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: ring.radius * 2,
      height: ring.radius * 2 * ring.squash,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.014
      ..color = ring.color.withOpacity(isDark ? 0.75 : 0.6);
    canvas.drawOval(rect, paint);
    // soft inner edge for a lit look
    canvas.drawOval(
      rect.deflate(r * 0.006),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.006
        ..color = Colors.white.withOpacity(isDark ? 0.35 : 0.55),
    );
    canvas.restore();
  }

  void _paintParticle(
      Canvas canvas, Offset c, _Ring ring, double theta, double r) {
    final local = Offset(
      math.cos(theta) * ring.radius,
      math.sin(theta) * ring.radius * ring.squash,
    );
    final p = c + _rotate(local, ring.rotation);
    canvas.drawCircle(
      p,
      r * 0.075,
      Paint()
        ..shader = RadialGradient(
          colors: [ring.color.withOpacity(0.85), ring.color.withOpacity(0.0)],
        ).createShader(Rect.fromCircle(center: p, radius: r * 0.075)),
    );
    canvas.drawCircle(p, r * 0.02, Paint()..color = Colors.white);
  }

  void _paintSphere(Canvas canvas, Offset c, double r, double angle) {
    final breathe = 1 + 0.04 * math.sin(angle * 2);
    final sphereR = r * 0.30 * breathe;
    final rect = Rect.fromCircle(center: c, radius: sphereR);
    final sphere = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.4),
        radius: 0.95,
        colors: [
          Colors.white.withOpacity(0.98),
          _cyan.withOpacity(0.92),
          _blue.withOpacity(0.88),
          _blue.withOpacity(0.10),
        ],
        stops: const [0.0, 0.18, 0.58, 1.0],
      ).createShader(rect);
    canvas.drawCircle(c, sphereR, sphere);
    canvas.drawCircle(
      c,
      sphereR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.014
        ..color = _cyan.withOpacity(0.65),
    );

    final pulse = (math.sin(angle * 2) + 1) / 2;
    canvas.drawCircle(
      c,
      sphereR * (1.3 + pulse * 0.22),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.012
        ..color = _cyan.withOpacity(0.3 * (1 - pulse)),
    );
  }

  @override
  bool shouldRepaint(covariant _TechOrbPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.isDark != isDark;
}

class _Ring {
  final double radius;
  final double squash;
  final double rotation;
  final Color color;

  const _Ring({
    required this.radius,
    required this.squash,
    required this.rotation,
    required this.color,
  });
}
