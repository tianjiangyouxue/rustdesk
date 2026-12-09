import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated deep-space backdrop used behind the whole main window:
/// drifting colour nebulae, a perspective grid floor and rising particles.
class CosmicBackground extends StatefulWidget {
  final Widget child;

  const CosmicBackground({Key? key, required this.child}) : super(key: key);

  @override
  State<CosmicBackground> createState() => _CosmicBackgroundState();
}

class _CosmicBackgroundState extends State<CosmicBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 24))
          ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _CosmicPainter(_controller.value),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _CosmicPainter extends CustomPainter {
  final double t;

  _CosmicPainter(this.t);

  static const _base = Color(0xFF070A16);
  static const _cyan = Color(0xFF00E5FF);
  static const _violet = Color(0xFF7C4DFF);
  static const _pink = Color(0xFFFF2E88);
  static const _grid = Color(0xFF1B3A6B);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = _base);

    final angle = t * math.pi * 2;
    _nebula(canvas, size,
        Offset(size.width * 0.18 + math.sin(angle) * 60,
            size.height * 0.22 + math.cos(angle * 0.8) * 45),
        size.width * 0.55,
        _violet);
    _nebula(canvas, size,
        Offset(size.width * 0.86 + math.cos(angle * 0.7) * 55,
            size.height * 0.74 + math.sin(angle * 0.9) * 60),
        size.width * 0.5,
        _cyan);
    _nebula(canvas, size,
        Offset(size.width * 0.52 + math.sin(angle * 0.6) * 70,
            size.height * 0.95),
        size.width * 0.42,
        _pink.withOpacity(0.55));

    _gridFloor(canvas, size, angle);
    _particles(canvas, size, angle);
  }

  void _nebula(Canvas canvas, Size size, Offset c, double r, Color color) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withOpacity(0.30), color.withOpacity(0.06), Colors.transparent],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  void _gridFloor(Canvas canvas, Size size, double angle) {
    final horizon = size.height * 0.58;
    final paint = Paint()
      ..color = _grid.withOpacity(0.55)
      ..strokeWidth = 1.0;
    final vanish = Offset(size.width * 0.5, horizon);
    for (var i = -12; i <= 12; i++) {
      final x = size.width * 0.5 + i * size.width * 0.14;
      canvas.drawLine(vanish, Offset(x, size.height), paint);
    }
    final scroll = (t * 14) % 1.0;
    for (var i = 0; i < 11; i++) {
      final p = (i + 1 - scroll) / 11;
      if (p <= 0) continue;
      final y = horizon + (size.height - horizon) * p * p;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = _grid.withOpacity(0.12 + 0.34 * p)
          ..strokeWidth = 1.0,
      );
    }
    canvas.drawLine(
      Offset(0, horizon),
      Offset(size.width, horizon),
      Paint()
        ..color = _cyan.withOpacity(0.35)
        ..strokeWidth = 1.4,
    );
  }

  void _particles(Canvas canvas, Size size, double angle) {
    const count = 46;
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      final seed = i * 0.7391;
      final speed = 0.18 + (i % 7) * 0.05;
      final prog = (t * speed + seed) % 1.0;
      final x = ((seed * 977) % 1.0) * size.width +
          math.sin(angle * 1.7 + i) * 12;
      final y = size.height * (1.05 - prog * 1.15);
      final fade = math.sin(prog * math.pi);
      final color = i % 3 == 0 ? _cyan : (i % 3 == 1 ? _violet : Colors.white);
      paint.color = color.withOpacity(0.10 + 0.45 * fade);
      canvas.drawCircle(Offset(x, y), 0.8 + (i % 3) * 0.6, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CosmicPainter oldDelegate) => oldDelegate.t != t;
}

/// Glass panel: translucent gradient, soft border and neon bloom.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets margin;
  final EdgeInsets padding;
  final double radius;

  const GlassPanel({
    Key? key,
    required this.child,
    this.margin = EdgeInsets.zero,
    this.padding = EdgeInsets.zero,
    this.radius = 14,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.10),
            Colors.white.withOpacity(0.03),
          ],
        ),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.22), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00E5FF).withOpacity(0.16),
            blurRadius: 22,
            spreadRadius: -4,
          ),
          BoxShadow(
            color: const Color(0xFF7C4DFF).withOpacity(0.12),
            blurRadius: 30,
            spreadRadius: -6,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Thin neon divider with a moving highlight.
class NeonDivider extends StatefulWidget {
  final double width;
  final bool vertical;

  const NeonDivider({Key? key, this.width = 1, this.vertical = true})
      : super(key: key);

  @override
  State<NeonDivider> createState() => _NeonDividerState();
}

class _NeonDividerState extends State<NeonDivider>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.vertical ? widget.width : null,
      height: widget.vertical ? null : widget.width,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _NeonDividerPainter(_controller.value, widget.vertical),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _NeonDividerPainter extends CustomPainter {
  final double t;
  final bool vertical;

  _NeonDividerPainter(this.t, this.vertical);

  @override
  void paint(Canvas canvas, Size size) {
    if (vertical) {
      final x = size.width / 2;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        Paint()
          ..color = const Color(0xFF00E5FF).withOpacity(0.18)
          ..strokeWidth = size.width,
      );
      final y = (t * size.height * 1.6) - size.height * 0.3;
      final shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Color(0xFF00E5FF), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, y, size.width, size.height * 0.18));
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, size.height * 0.18),
        Paint()..shader = shader,
      );
      return;
    }
    final y = size.height / 2;
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      Paint()
        ..color = const Color(0xFF00E5FF).withOpacity(0.18)
        ..strokeWidth = size.height,
    );
    final x = (t * size.width * 1.6) - size.width * 0.3;
    canvas.drawRect(
      Rect.fromLTWH(x, 0, size.width * 0.18, size.height),
      Paint()
        ..shader = const LinearGradient(
          colors: [Colors.transparent, Color(0xFF00E5FF), Colors.transparent],
        ).createShader(Rect.fromLTWH(x, 0, size.width * 0.18, size.height)),
    );
  }

  @override
  bool shouldRepaint(covariant _NeonDividerPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.vertical != vertical;
}
