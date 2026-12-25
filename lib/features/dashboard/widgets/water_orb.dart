import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/tokens.dart';

/// The Jungfrau water switch as a glass orb: water rises and moves when
/// the switch reports water, settles low and still when it is dry.
class WaterOrb extends StatefulWidget {
  const WaterOrb({super.key, required this.on, this.size = 132, this.hasData = true});
  final bool on;
  final bool hasData;
  final double size;

  @override
  State<WaterOrb> createState() => _WaterOrbState();
}

class _WaterOrbState extends State<WaterOrb> with TickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(vsync: this, duration: const Duration(seconds: 4));
  late final AnimationController _level = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    if (!Reveal.skip) _wave.repeat();
    _level.value = widget.on ? 1 : 0;
  }

  @override
  void didUpdateWidget(WaterOrb old) {
    super.didUpdateWidget(old);
    if (old.on != widget.on) {
      if (Reveal.skip) {
        _level.value = widget.on ? 1 : 0;
      } else {
        _level.animateTo(widget.on ? 1 : 0, curve: Motion.ease);
      }
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    _level.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: Listenable.merge([_wave, _level]),
          builder: (context, _) => CustomPaint(painter: _OrbPainter(_wave.value, _level.value, widget.hasData)),
        ),
      ),
      const SizedBox(height: 14),
      SoftSwitcher(
        alignment: Alignment.center,
        child: Column(key: ValueKey('${widget.on}${widget.hasData}'), children: [
          Text(
            !widget.hasData ? 'Waiting' : (widget.on ? 'Water detected' : 'Dry'),
            style: TextStyles.heading.copyWith(color: widget.on ? Ix.teal : Ix.text),
          ),
          const SizedBox(height: 2),
          Text(
            !widget.hasData ? 'No reading yet' : (widget.on ? 'The valve stays closed' : 'Valve can open'),
            style: TextStyles.small,
          ),
        ]),
      ),
    ]);
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter(this.t, this.level, this.hasData);
  final double t;
  final double level;
  final bool hasData;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final circle = Rect.fromCircle(center: c, radius: r);

    canvas.drawCircle(c, r, Paint()..color = Ix.teal.withValues(alpha: 0.05 + 0.10 * level));
    canvas.save();
    canvas.clipPath(Path()..addOval(circle.deflate(5)));
    canvas.drawRect(circle, Paint()..color = Ix.panelLow);

    final fill = 0.16 + 0.58 * level;
    final baseY = circle.bottom - circle.height * fill;
    final amp = 3 + 5 * level;
    for (var layer = 0; layer < 2; layer++) {
      final path = Path()..moveTo(circle.left, circle.bottom);
      for (var x = 0.0; x <= size.width; x += 3) {
        final phase = (t + layer * 0.35) * 2 * math.pi;
        final y = baseY + layer * 5 + math.sin(x / size.width * 2 * math.pi * 1.3 + phase) * amp * (layer == 0 ? 1 : 0.7);
        path.lineTo(circle.left + x, y);
      }
      path
        ..lineTo(circle.right, circle.bottom)
        ..close();
      final color = hasData ? Ix.teal : Ix.text3;
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: layer == 0 ? 0.55 : 0.85),
              Color.lerp(color, const Color(0xFF0B3D4A), 0.6)!.withValues(alpha: 0.95),
            ],
          ).createShader(circle),
      );
    }
    // Bubbles while water moves.
    if (level > 0.05) {
      for (var i = 0; i < 6; i++) {
        final p = ((t * (0.6 + i * 0.13)) + i / 6) % 1;
        final x = circle.left + size.width * (0.25 + 0.5 * ((i * 0.37) % 1));
        final y = circle.bottom - p * circle.height * fill;
        canvas.drawCircle(Offset(x, y), 1.5 + (i % 3), Paint()..color = Colors.white.withValues(alpha: 0.25 * level * (1 - p)));
      }
    }
    canvas.restore();

    // Glass rim and highlight.
    canvas.drawCircle(c, r - 2.5, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = Ix.lineStrong);
    canvas.drawArc(circle.deflate(14), math.pi * 1.1, math.pi * 0.38, false,
        Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round..color = Colors.white.withValues(alpha: 0.12));
  }

  @override
  bool shouldRepaint(_OrbPainter old) => old.t != t || old.level != level || old.hasData != hasData;
}
