import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../design/motion.dart';
import '../design/tokens.dart';

/// The Ixora mark — four petals inside a ring — drawn in code so it can
/// bloom. [bloom] goes 0 → 1.
class IxoraMark extends StatelessWidget {
  const IxoraMark({super.key, this.size = 40, this.bloom = 1, this.color = Ix.text, this.petalColor});
  final double size;
  final double bloom;
  final Color color;
  final Color? petalColor;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _MarkPainter(bloom, color, petalColor ?? Ix.coral)),
      );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.bloom, this.color, this.petal);
  final double bloom;
  final Color color;
  final Color petal;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, size.width * 0.045)
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.9);
    final ringT = Motion.ease.transform(bloom.clamp(0, 1));
    canvas.drawArc(Rect.fromCircle(center: c, radius: r * 0.93), -math.pi / 2, 2 * math.pi * ringT, false, ring);

    for (var i = 0; i < 4; i++) {
      final start = 0.15 + i * 0.12;
      final t = Motion.settle.transform(((bloom - start) / 0.5).clamp(0.0, 1.0));
      if (t <= 0) continue;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(math.pi / 4 + i * math.pi / 2);
      final len = r * 0.74 * t;
      final w = r * 0.36 * t;
      final path = Path()
        ..moveTo(0, -r * 0.04)
        ..quadraticBezierTo(w, -len * 0.55, 0, -len)
        ..quadraticBezierTo(-w, -len * 0.55, 0, -r * 0.04)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [petal, Color.lerp(petal, Colors.white, 0.35)!],
          ).createShader(Rect.fromLTWH(-w, -len, w * 2, len)),
      );
      canvas.drawLine(
        Offset(0, -len * 0.22),
        Offset(0, -len * 0.78),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.18)
          ..strokeWidth = math.max(0.8, size.width * 0.018)
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.bloom != bloom || old.color != color || old.petal != petal;
}

/// "ixora" wordmark next to the mark.
class Brand extends StatelessWidget {
  const Brand({super.key, this.size = 30, this.showName = true, this.caption});
  final double size;
  final bool showName;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      IxoraMark(size: size),
      if (showName) ...[
        SizedBox(width: size * 0.38),
        Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('ixora',
              style: TextStyles.title.copyWith(fontSize: size * 0.72, letterSpacing: 1.5, height: 1, fontWeight: FontWeight.w500)),
          if (caption != null) Text(caption!, style: TextStyles.label.copyWith(fontSize: 10, letterSpacing: 1.2)),
        ]),
      ],
    ]);
  }
}

/// Slow, living backdrop: dark water with rings spreading out and tiny
/// lemna leaves drifting. Calm enough to sit behind a form.
class PondBackground extends StatefulWidget {
  const PondBackground({super.key, this.child, this.intensity = 1, this.frozenAt});
  final Widget? child;
  final double intensity;

  /// Fixed time (seconds) for screenshots.
  final double? frozenAt;

  @override
  State<PondBackground> createState() => _PondBackgroundState();
}

class _PondBackgroundState extends State<PondBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 60));

  @override
  void initState() {
    super.initState();
    if (widget.frozenAt == null) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => CustomPaint(
          painter: _PondPainter(widget.frozenAt ?? _c.value * 60, widget.intensity),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

class _PondPainter extends CustomPainter {
  _PondPainter(this.t, this.intensity);
  final double t;
  final double intensity;

  static double _h(int i) {
    final x = math.sin(i * 12.9898) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.4, -0.6),
          radius: 1.3,
          colors: [Color(0xFF10232A), Color(0xFF081217), Ix.bg],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );
    // A coral glow, like a flower reflected in the water.
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.22),
      size.shortestSide * 0.55,
      Paint()
        ..shader = RadialGradient(colors: [Ix.coral.withValues(alpha: 0.10 * intensity), Colors.transparent])
            .createShader(Rect.fromCircle(center: Offset(size.width * 0.78, size.height * 0.22), radius: size.shortestSide * 0.55)),
    );

    // Ripples: each source spawns a ring every 9 s; rings grow and fade.
    final ring = Paint()..style = PaintingStyle.stroke;
    for (var s = 0; s < 4; s++) {
      final origin = Offset(size.width * (0.15 + _h(s) * 0.7), size.height * (0.2 + _h(s + 9) * 0.65));
      for (var k = 0; k < 3; k++) {
        final phase = ((t + s * 2.3 + k * 3) % 9) / 9;
        final radius = size.shortestSide * (0.04 + phase * 0.42);
        ring
          ..strokeWidth = 1.2
          ..color = Ix.teal.withValues(alpha: 0.16 * (1 - phase) * intensity);
        canvas.drawOval(Rect.fromCenter(center: origin, width: radius * 2, height: radius * 1.25), ring);
      }
    }

    // Lemna leaves drifting with the current.
    for (var i = 0; i < 18; i++) {
      final speed = 6 + _h(i) * 10;
      final x = ((_h(i + 3) * size.width + t * speed) % (size.width + 60)) - 30;
      final y = size.height * _h(i + 7) + math.sin(t / 5 + i) * 8;
      final r = 3.5 + _h(i + 11) * 6;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(_h(i + 5) * math.pi + t / (12 + i));
      final leaf = Paint()..color = Ix.leaf.withValues(alpha: (0.10 + _h(i + 1) * 0.18) * intensity);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 2.2, height: r * 1.6), leaf);
      canvas.drawOval(Rect.fromCenter(center: Offset(r * 1.3, r * 0.3), width: r * 1.5, height: r * 1.1), leaf);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PondPainter old) => old.t != t || old.intensity != intensity;
}
