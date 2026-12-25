import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Motion language: calm and soft. Things ease out for a long tail (like
/// iOS sheets), springs settle without overshooting much, nothing snaps.
abstract final class Motion {
  /// The main curve — a long, quiet ease-out.
  static const ease = Cubic(0.22, 1, 0.36, 1);

  /// Ease-in-out for things that move in place (pills, indicators).
  static const glide = Cubic(0.45, 0, 0.15, 1);

  /// A whisper of overshoot for things that appear (dialogs, toasts).
  static const settle = Cubic(0.2, 0.9, 0.3, 1.04);

  static const fast = Duration(milliseconds: 220);
  static const base = Duration(milliseconds: 420);
  static const slow = Duration(milliseconds: 650);
  static const page = Duration(milliseconds: 560);

  /// Spring for press feedback.
  static final press = SpringDescription.withDampingRatio(mass: 1, stiffness: 420, ratio: 0.82);
}

/// Page route used between the top-level screens: the new page rises a few
/// pixels while it fades in, the old one recedes slightly.
class IxPageRoute<T> extends PageRouteBuilder<T> {
  IxPageRoute({required WidgetBuilder builder, super.settings})
      : super(
          transitionDuration: Motion.page,
          reverseTransitionDuration: const Duration(milliseconds: 380),
          pageBuilder: (context, _, _) => builder(context),
          transitionsBuilder: (context, animation, secondary, child) {
            final inCurve = CurvedAnimation(parent: animation, curve: Motion.ease, reverseCurve: Curves.easeInCubic);
            final outCurve = CurvedAnimation(parent: secondary, curve: Motion.ease);
            return AnimatedBuilder(
              animation: Listenable.merge([inCurve, outCurve]),
              child: child,
              builder: (context, child) {
                final t = inCurve.value;
                final o = outCurve.value;
                return Opacity(
                  opacity: (t * (1 - o * 0.6)).clamp(0, 1),
                  child: Transform.translate(
                    offset: Offset(0, (1 - t) * 22),
                    child: Transform.scale(scale: (0.985 + t * 0.015) * (1 - o * 0.02), child: child),
                  ),
                );
              },
            );
          },
        );
}

/// Fades a child in and drifts it up, after [delay]. Used to stagger the
/// panels of a page so it assembles itself calmly.
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child, this.delay = Duration.zero, this.offset = 16, this.duration});

  /// Delay for the [index]-th item of a staggered group.
  Reveal.staggered({super.key, required this.child, required int index, this.offset = 16, this.duration})
      : delay = Duration(milliseconds: 70 * index.clamp(0, 10));

  final Widget child;
  final Duration delay;
  final double offset;
  final Duration? duration;

  /// Set to true in tests/screenshots to show everything at rest.
  static bool skip = false;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration ?? const Duration(milliseconds: 700));
  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: Motion.ease);

  @override
  void initState() {
    super.initState();
    if (Reveal.skip) {
      _c.value = 1;
    } else if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _t.value,
        child: Transform.translate(offset: Offset(0, (1 - _t.value) * widget.offset), child: child),
      ),
    );
  }
}

/// Wraps anything tappable: it sinks a little under the finger on a spring
/// and comes back the same way.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.965,
    this.enabled = true,
    this.cursor = SystemMouseCursors.click,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool enabled;
  final MouseCursor cursor;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController.unbounded(vsync: this, value: 0);
  bool _hover = false;

  void _to(double target) => _c.animateWith(SpringSimulation(Motion.press, _c.value, target, _c.velocity));

  bool get _active => widget.enabled && widget.onTap != null;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      enabled: _active,
      child: MouseRegion(
        cursor: _active ? widget.cursor : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _active ? (_) => _to(1) : null,
          onTapCancel: _active ? () => _to(0) : null,
          onTapUp: _active
              ? (_) {
                  _to(0);
                  widget.onTap!();
                }
              : null,
          child: AnimatedBuilder(
            animation: _c,
            child: widget.child,
            builder: (context, child) {
              final s = 1 - (1 - widget.scale) * _c.value.clamp(0.0, 1.2);
              return Transform.scale(
                scale: s,
                child: AnimatedOpacity(
                  duration: Motion.fast,
                  opacity: _active ? 1 : 0.45,
                  child: _HoverLift(hover: _hover && _active, child: child!),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HoverLift extends StatelessWidget {
  const _HoverLift({required this.hover, required this.child});
  final bool hover;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: hover ? 1 : 0),
      duration: Motion.base,
      curve: Motion.ease,
      child: child,
      builder: (context, v, child) => Transform.translate(offset: Offset(0, -1.5 * v), child: child),
    );
  }
}

/// Cross-fades between children with a soft drift — used when a page
/// section swaps content (loading → content, one chart → another).
class SoftSwitcher extends StatelessWidget {
  const SoftSwitcher({super.key, required this.child, this.duration = Motion.base, this.alignment = Alignment.topLeft});
  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      reverseDuration: const Duration(milliseconds: 240),
      switchInCurve: Motion.ease,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: alignment,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) =>
              Transform.translate(offset: Offset(0, (1 - animation.value) * 10), child: child),
        ),
      ),
      child: child,
    );
  }
}
