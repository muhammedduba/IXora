import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../design/motion.dart';
import '../design/tokens.dart';

/// A thick, soft slider (0–100 by default). The fill follows the finger on
/// a spring, the thumb swells while held, and the value rides above it.
class FluidSlider extends StatefulWidget {
  const FluidSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.suffix = '%',
    this.color = Ix.coral,
    this.enabled = true,
    this.disabledNote,
    this.icon,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final String suffix;
  final Color color;
  final bool enabled;
  final String? disabledNote;
  final IconData? icon;

  @override
  State<FluidSlider> createState() => _FluidSliderState();
}

class _FluidSliderState extends State<FluidSlider> with TickerProviderStateMixin {
  late final AnimationController _pos = AnimationController.unbounded(vsync: this, value: _frac(widget.value));
  late final AnimationController _hold = AnimationController(vsync: this, duration: Motion.base);
  bool _dragging = false;

  double _frac(double v) => ((v - widget.min) / (widget.max - widget.min)).clamp(0, 1);

  static final _spring = SpringDescription.withDampingRatio(mass: 1, stiffness: 260, ratio: 0.9);

  void _springTo(double f) => _pos.animateWith(SpringSimulation(_spring, _pos.value, f, _pos.velocity));

  @override
  void didUpdateWidget(FluidSlider old) {
    super.didUpdateWidget(old);
    if (!_dragging && (_frac(widget.value) - _pos.value).abs() > 0.001) _springTo(_frac(widget.value));
  }

  @override
  void dispose() {
    _pos.dispose();
    _hold.dispose();
    super.dispose();
  }

  void _update(double dx, double width) {
    final f = (dx / width).clamp(0.0, 1.0);
    final v = (widget.min + f * (widget.max - widget.min)).roundToDouble();
    _springTo(_frac(v));
    if (v != widget.value) widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    return AnimatedOpacity(
      duration: Motion.base,
      opacity: enabled ? 1 : 0.55,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          if (widget.icon != null) ...[Icon(widget.icon, size: 16, color: Ix.text3), const SizedBox(width: 8)],
          Expanded(child: Text(widget.label, style: TextStyles.body.copyWith(fontWeight: FontWeight.w500))),
          AnimatedBuilder(
            animation: _pos,
            builder: (context, _) {
              final v = widget.min + _pos.value.clamp(0.0, 1.0) * (widget.max - widget.min);
              return Text('${v.round()}${widget.suffix}', style: TextStyles.numberSmall.copyWith(fontSize: 14));
            },
          ),
        ]),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: enabled
                ? (d) {
                    _dragging = true;
                    _hold.forward();
                    _update(d.localPosition.dx, w);
                  }
                : null,
            onHorizontalDragUpdate: enabled ? (d) => _update(d.localPosition.dx, w) : null,
            onHorizontalDragEnd: enabled
                ? (_) {
                    _dragging = false;
                    _hold.reverse();
                  }
                : null,
            onTapDown: enabled
                ? (d) {
                    _hold.forward().then((_) => _hold.reverse());
                    _update(d.localPosition.dx, w);
                  }
                : null,
            child: MouseRegion(
              cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
              child: SizedBox(
                height: 30,
                child: AnimatedBuilder(
                  animation: Listenable.merge([_pos, _hold]),
                  builder: (context, _) {
                    final f = _pos.value.clamp(0.0, 1.0);
                    final h = Motion.ease.transform(_hold.value);
                    final trackH = 12 + 4 * h;
                    final thumb = 22 + 6 * h;
                    final x = (w - thumb) * f;
                    return Stack(alignment: Alignment.centerLeft, clipBehavior: Clip.none, children: [
                      Container(
                        height: trackH,
                        decoration: BoxDecoration(
                          color: Ix.panelLow,
                          borderRadius: BorderRadius.circular(trackH),
                          border: Border.all(color: Ix.line),
                        ),
                      ),
                      Container(
                        height: trackH,
                        width: x + thumb / 2 + 4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(trackH),
                          gradient: LinearGradient(colors: [
                            widget.color.withValues(alpha: enabled ? 0.55 : 0.2),
                            widget.color.withValues(alpha: enabled ? 1 : 0.3),
                          ]),
                        ),
                      ),
                      Positioned(
                        left: x,
                        child: Container(
                          width: thumb,
                          height: thumb,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: widget.color.withValues(alpha: 0.35 + 0.25 * h), blurRadius: 12 + 10 * h),
                              const BoxShadow(color: Color(0x55000000), blurRadius: 6, offset: Offset(0, 2)),
                            ],
                          ),
                          child: Center(
                            child: Container(
                              width: 6 + 2 * h,
                              height: 6 + 2 * h,
                              decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
                            ),
                          ),
                        ),
                      ),
                    ]);
                  },
                ),
              ),
            ),
          );
        }),
        AnimatedSize(
          duration: Motion.base,
          curve: Motion.ease,
          child: !enabled && widget.disabledNote != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(children: [
                    const Icon(Icons.lock_rounded, size: 13, color: Ix.teal),
                    const SizedBox(width: 6),
                    Expanded(child: Text(widget.disabledNote!, style: TextStyles.small.copyWith(color: Ix.teal))),
                  ]),
                )
              : const SizedBox(width: double.infinity),
        ),
      ]),
    );
  }
}
