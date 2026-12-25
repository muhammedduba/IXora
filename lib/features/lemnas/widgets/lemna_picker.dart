import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/tokens.dart';
import '../../../core/models/models.dart';

/// Lemnas as little floating leaves. The chosen one fills with green and
/// floats gently; the others rest.
class LemnaPicker extends StatelessWidget {
  const LemnaPicker({super.key, required this.lemnas, required this.selected, required this.onSelect});
  final List<LemnaFrame> lemnas;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 12, runSpacing: 12, children: [
      for (var i = 0; i < lemnas.length; i++)
        _Leaf(lemna: lemnas[i], selected: lemnas[i].lemnaId == selected, phase: i * 0.7, onTap: () => onSelect(lemnas[i].lemnaId)),
    ]);
  }
}

class _Leaf extends StatefulWidget {
  const _Leaf({required this.lemna, required this.selected, required this.phase, required this.onTap});
  final LemnaFrame lemna;
  final bool selected;
  final double phase;
  final VoidCallback onTap;

  @override
  State<_Leaf> createState() => _LeafState();
}

class _LeafState extends State<_Leaf> with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));

  @override
  void initState() {
    super.initState();
    if (!Reveal.skip) _float.repeat();
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.selected;
    return Pressable(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _float,
        builder: (context, child) {
          final dy = on ? math.sin(_float.value * 2 * math.pi + widget.phase) * 2.5 : 0.0;
          return Transform.translate(offset: Offset(0, dy), child: child);
        },
        child: AnimatedContainer(
          duration: Motion.slow,
          curve: Motion.ease,
          padding: const EdgeInsets.fromLTRB(10, 10, 18, 10),
          decoration: BoxDecoration(
            color: on ? Ix.leaf.withValues(alpha: 0.14) : Ix.panelLow,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
              topRight: Radius.circular(10),
              bottomLeft: Radius.circular(10),
            ),
            border: Border.all(color: on ? Ix.leaf.withValues(alpha: 0.6) : Ix.line),
            boxShadow: on ? [BoxShadow(color: Ix.leaf.withValues(alpha: 0.18), blurRadius: 24, offset: const Offset(0, 8))] : const [],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            AnimatedContainer(
              duration: Motion.slow,
              curve: Motion.ease,
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? Ix.leaf : Ix.panelHi,
              ),
              child: Icon(Icons.eco_rounded, size: 18, color: on ? Ix.bg : Ix.text3),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Lemna ${widget.lemna.lemnaId}', style: TextStyles.heading.copyWith(fontSize: 14)),
              Text('v${widget.lemna.versionNumber ?? '–'}', style: TextStyles.numberSmall.copyWith(color: on ? Ix.leaf : Ix.text3, fontSize: 11.5)),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// A tile that tilts with the module's pitch and roll, with a compass
/// needle for yaw.
class OrientationTile extends StatelessWidget {
  const OrientationTile({super.key, required this.pitch, required this.roll, required this.yaw});
  final double pitch, roll, yaw;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Offset>(
      tween: Tween(end: Offset(pitch, roll)),
      duration: const Duration(milliseconds: 900),
      curve: Motion.ease,
      builder: (context, pr, _) {
        return TweenAnimationBuilder<double>(
          tween: Tween(end: yaw),
          duration: const Duration(milliseconds: 900),
          curve: Motion.ease,
          builder: (context, y, _) {
            const rad = math.pi / 180;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0016)
                ..rotateX(-pr.dx * rad * 1.6)
                ..rotateY(pr.dy * rad * 1.6),
              child: Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF233731), Color(0xFF14211D)],
                  ),
                  border: Border.all(color: Ix.leaf.withValues(alpha: 0.4)),
                  boxShadow: [BoxShadow(color: Ix.leaf.withValues(alpha: 0.12), blurRadius: 30, offset: const Offset(0, 16))],
                ),
                child: Stack(alignment: Alignment.center, children: [
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Ix.lineStrong)),
                  ),
                  Transform.rotate(
                    angle: y * rad,
                    child: SizedBox(
                      width: 92,
                      height: 92,
                      child: CustomPaint(painter: _NeedlePainter()),
                    ),
                  ),
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Ix.text, shape: BoxShape.circle)),
                ]),
              ),
            );
          },
        );
      },
    );
  }
}

class _NeedlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final n = Path()
      ..moveTo(c.dx, 8)
      ..lineTo(c.dx + 6, c.dy)
      ..lineTo(c.dx - 6, c.dy)
      ..close();
    canvas.drawPath(n, Paint()..color = Ix.coral);
    final s = Path()
      ..moveTo(c.dx, size.height - 8)
      ..lineTo(c.dx + 6, c.dy)
      ..lineTo(c.dx - 6, c.dy)
      ..close();
    canvas.drawPath(s, Paint()..color = Ix.text3);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
