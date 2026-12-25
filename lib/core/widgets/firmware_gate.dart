import 'package:material_ui/material_ui.dart';

import '../design/motion.dart';
import '../design/tokens.dart';
import '../di/di.dart';
import '../live/firmware_watch.dart';
import 'basics.dart';

/// Shows [child] unless the Lemnas are taking a firmware update; then a calm
/// "updating" view that waits for them, as the old app did.
class FirmwareGate extends StatefulWidget {
  const FirmwareGate({super.key, required this.child, this.showErrors = true});
  final Widget child;
  final bool showErrors;

  @override
  State<FirmwareGate> createState() => _FirmwareGateState();
}

class _FirmwareGateState extends State<FirmwareGate> {
  final _watch = sl<FirmwareWatch>();

  @override
  void initState() {
    super.initState();
    if (_watch.state.value != FirmwareState.updating) _watch.check();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<FirmwareState>(
      valueListenable: _watch.state,
      builder: (context, s, _) => SoftSwitcher(
        duration: Motion.slow,
        child: switch (s) {
          FirmwareState.updating => const _Updating(key: ValueKey('u')),
          FirmwareState.error when widget.showErrors => ErrorState(
              key: const ValueKey('e'),
              message: _watch.error ?? '',
              offline: true,
              onRetry: _watch.check,
            ),
          FirmwareState.unknown => const Center(key: ValueKey('k'), child: LoadingDots()),
          _ => KeyedSubtree(key: const ValueKey('c'), child: widget.child),
        },
      ),
    );
  }
}

class _Updating extends StatefulWidget {
  const _Updating({super.key});

  @override
  State<_Updating> createState() => _UpdatingState();
}

class _UpdatingState extends State<_Updating> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: 120,
          height: 120,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => CustomPaint(painter: _OrbitPainter(_c.value)),
          ),
        ),
        const SizedBox(height: 22),
        Text('The Lemnas are updating', style: TextStyles.title),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Text('New firmware is going onto every Lemna. This page comes back by itself when they are done.',
              style: TextStyles.bodySoft, textAlign: TextAlign.center),
        ),
      ]),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 6;
    canvas.drawCircle(c, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = Ix.line);
    for (var i = 0; i < 4; i++) {
      final a = (t + i / 4) * 2 * 3.14159265;
      final p = c + Offset.fromDirection(a - 1.5708, r);
      canvas.drawCircle(p, 9, Paint()..color = Ix.leaf.withValues(alpha: 0.15));
      canvas.drawCircle(p, 4.5, Paint()..color = Ix.leaf);
    }
    canvas.drawCircle(c, 14 + 3 * (0.5 + 0.5 * (1 - (t * 2 - 1).abs())), Paint()..color = Ix.coral.withValues(alpha: 0.2));
    canvas.drawCircle(c, 9, Paint()..color = Ix.coral);
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.t != t;
}
