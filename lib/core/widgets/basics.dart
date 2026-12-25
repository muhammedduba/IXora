import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../design/motion.dart';
import '../design/tokens.dart';

/// A calm, slightly lit panel. Everything on a page sits on one of these.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    this.title,
    this.subtitle,
    this.trailing,
    this.icon,
    this.accent,
    required this.child,
    this.padding = const EdgeInsets.all(Space.lg + 2),
    this.height,
  });

  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final IconData? icon;
  final Color? accent;
  final Widget child;
  final EdgeInsets padding;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final header = title == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: (accent ?? Ix.coral).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 17, color: accent ?? Ix.coral),
                  ),
                  const SizedBox(width: Space.md - 2),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title!, style: TextStyles.heading, maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Text(subtitle!, style: TextStyles.small, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          );
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.lg),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF121C24), Ix.panel],
        ),
        border: Border.all(color: Ix.line),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 30, offset: Offset(0, 14))],
      ),
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: height == null ? MainAxisSize.min : MainAxisSize.max,
        children: [
          ?header,
          if (height == null) child else Expanded(child: child),
        ],
      ),
    );
  }
}

enum ButtonKind { primary, soft, ghost, danger }

/// The one button of the app. Loading swaps the label for breathing dots
/// while the width eases to fit.
class IxButton extends StatelessWidget {
  const IxButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.kind = ButtonKind.primary,
    this.loading = false,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final bool loading;
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final (bg, fg, border) = switch (kind) {
      ButtonKind.primary when !enabled && !loading => (Ix.panelHi, Ix.text2, Ix.line),
      ButtonKind.primary => (null, Colors.white, Colors.transparent),
      ButtonKind.soft => (Ix.panelHi, Ix.text, Ix.lineStrong),
      ButtonKind.ghost => (Colors.transparent, Ix.text2, Ix.line),
      ButtonKind.danger => (Ix.danger.withValues(alpha: 0.14), Ix.danger, Ix.danger.withValues(alpha: 0.3)),
    };
    final h = compact ? 38.0 : 46.0;
    final content = AnimatedSize(
      duration: Motion.base,
      curve: Motion.ease,
      child: SoftSwitcher(
        alignment: Alignment.center,
        duration: Motion.fast,
        child: loading
            ? LoadingDots(key: const ValueKey('l'), color: fg)
            : Row(
                key: ValueKey(label),
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 8)],
                  Text(label, style: TextStyles.button.copyWith(color: fg)),
                ],
              ),
      ),
    );
    return Pressable(
      onTap: onPressed,
      enabled: enabled || loading,
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.ease,
        height: h,
        width: expand ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 20),
        decoration: BoxDecoration(
          color: bg,
          gradient: kind == ButtonKind.primary && (enabled || loading) ? Ix.coralGradient : null,
          borderRadius: BorderRadius.circular(compact ? 12 : 14),
          border: Border.all(color: border),
          boxShadow: kind == ButtonKind.primary && enabled
              ? [BoxShadow(color: Ix.coral.withValues(alpha: 0.22), blurRadius: 20, spreadRadius: -6, offset: const Offset(0, 8))]
              : const [],
        ),
        alignment: expand ? Alignment.center : null,
        child: content,
      ),
    );
  }
}

class IxIconButton extends StatelessWidget {
  const IxIconButton({super.key, required this.icon, this.onPressed, this.tooltip, this.color, this.size = 40, this.filled = true});
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final b = Pressable(
      onTap: onPressed,
      scale: 0.92,
      semanticLabel: tooltip,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: filled ? Ix.panelHi : Colors.transparent,
          borderRadius: BorderRadius.circular(size * 0.32),
          border: Border.all(color: filled ? Ix.line : Colors.transparent),
        ),
        child: Icon(icon, size: size * 0.45, color: color ?? Ix.text2),
      ),
    );
    return tooltip == null ? b : Tooltip(message: tooltip!, child: b);
  }
}

/// Three dots that breathe one after another.
class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key, this.color = Ix.text2, this.size = 6});
  final Color color;
  final double size;

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Builder(builder: (context) {
              final t = (math.sin((_c.value - i * 0.18) * 2 * math.pi) + 1) / 2;
              return Container(
                margin: EdgeInsets.symmetric(horizontal: widget.size * 0.4),
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: 0.3 + 0.7 * t),
                ),
                transform: Matrix4.translationValues(0, -2.5 * t, 0),
              );
            }),
        ],
      ),
    );
  }
}

/// A dot that slowly breathes; used for "live" and "working" signals.
class BreathingDot extends StatefulWidget {
  const BreathingDot({super.key, required this.color, this.size = 8, this.active = true});
  final Color color;
  final double size;
  final bool active;

  @override
  State<BreathingDot> createState() => _BreathingDotState();
}

class _BreathingDotState extends State<BreathingDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    if (widget.active) _c.repeat();
  }

  @override
  void didUpdateWidget(BreathingDot old) {
    super.didUpdateWidget(old);
    if (widget.active && !_c.isAnimating) _c.repeat();
    if (!widget.active) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 2.6,
      height: widget.size * 2.6,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeOut.transform(_c.value);
          return Stack(alignment: Alignment.center, children: [
            if (widget.active)
              Container(
                width: widget.size * (1 + 1.6 * t),
                height: widget.size * (1 + 1.6 * t),
                decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color.withValues(alpha: 0.35 * (1 - t))),
              ),
            AnimatedContainer(
              duration: Motion.base,
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color),
            ),
          ]);
        },
      ),
    );
  }
}

/// Number that glides to its new value instead of jumping.
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber({
    super.key,
    required this.value,
    this.decimals = 1,
    this.style = TextStyles.number,
    this.suffix,
    this.suffixStyle,
    this.duration = const Duration(milliseconds: 900),
  });

  final double value;
  final int decimals;
  final TextStyle style;
  final String? suffix;
  final TextStyle? suffixStyle;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: duration,
      curve: Motion.ease,
      builder: (context, v, _) => Text.rich(
        TextSpan(children: [
          TextSpan(text: v.toStringAsFixed(decimals), style: style),
          if (suffix != null)
            TextSpan(
              text: suffix,
              style: suffixStyle ?? style.copyWith(fontSize: (style.fontSize ?? 14) * 0.55, color: Ix.text2, letterSpacing: 0),
            ),
        ]),
        maxLines: 1,
      ),
    );
  }
}

/// Text field with a quiet fill and a soft coral glow when focused.
class IxField extends StatefulWidget {
  const IxField({
    super.key,
    this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.obscure = false,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction,
    this.enabled = true,
    this.autofocus = false,
    this.errorText,
  });

  final TextEditingController? controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final bool obscure;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final bool enabled;
  final bool autofocus;
  final String? errorText;

  @override
  State<IxField> createState() => _IxFieldState();
}

class _IxFieldState extends State<IxField> {
  final _focus = FocusNode();
  bool _hidden = true;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    OutlineInputBorder b(Color c) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: 1.2));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 7),
          child: AnimatedDefaultTextStyle(
            duration: Motion.fast,
            style: TextStyles.label.copyWith(color: focused ? Ix.coralSoft : Ix.text3),
            child: Text(widget.label.toUpperCase()),
          ),
        ),
        Theme(
          data: Theme.of(context),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focus,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            obscureText: widget.obscure && _hidden,
            validator: widget.validator,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onSubmitted,
            inputFormatters: widget.inputFormatters,
            keyboardType: widget.keyboardType,
            autofillHints: widget.autofillHints,
            textInputAction: widget.textInputAction,
            style: TextStyles.body.copyWith(fontSize: 15),
            decoration: InputDecoration(
              isDense: true,
              hintText: widget.hint,
              hintStyle: TextStyles.bodySoft.copyWith(color: Ix.text3),
              errorText: widget.errorText,
              errorStyle: TextStyles.small.copyWith(color: Ix.danger),
              errorMaxLines: 2,
              filled: true,
              fillColor: focused ? Ix.panelHi : Ix.panelLow,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              prefixIcon: widget.icon == null
                  ? null
                  : Icon(widget.icon, size: 19, color: focused ? Ix.coralSoft : Ix.text3),
              suffixIcon: widget.obscure
                  ? IconButton(
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          size: 19, color: Ix.text3),
                    )
                  : null,
              enabledBorder: b(Ix.line),
              focusedBorder: b(Ix.coral.withValues(alpha: 0.7)),
              errorBorder: b(Ix.danger.withValues(alpha: 0.6)),
              focusedErrorBorder: b(Ix.danger),
              disabledBorder: b(Colors.transparent),
            ),
          ),
        ),
      ],
    );
  }
}

/// Pill segmented control whose highlight glides between options.
class Segmented<T> extends StatelessWidget {
  const Segmented({super.key, required this.options, required this.value, required this.onChanged, this.labels, this.height = 40});
  final List<T> options;
  final T value;
  final ValueChanged<T> onChanged;
  final String Function(T)? labels;
  final double height;

  @override
  Widget build(BuildContext context) {
    final index = options.indexOf(value).clamp(0, options.length - 1);
    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Ix.panelLow,
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(color: Ix.line),
      ),
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth / options.length;
        return Stack(children: [
          AnimatedPositioned(
            duration: Motion.slow,
            curve: Motion.ease,
            left: w * index,
            top: 0,
            bottom: 0,
            width: w,
            child: Container(
              decoration: BoxDecoration(
                color: Ix.panelHi,
                borderRadius: BorderRadius.circular(height / 2),
                border: Border.all(color: Ix.lineStrong),
                boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 10, offset: Offset(0, 3))],
              ),
            ),
          ),
          Row(children: [
            for (final o in options)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(o),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: Motion.base,
                        style: TextStyles.button.copyWith(
                            fontSize: 13, color: o == value ? Ix.text : Ix.text3, fontWeight: FontWeight.w600),
                        child: Text(labels?.call(o) ?? '$o', maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ]);
      }),
    );
  }
}

/// Wrap of pill choices; the chosen one fills with the accent colour.
class ChoicePills<T> extends StatelessWidget {
  const ChoicePills({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.labels,
    this.accent = Ix.coral,
    this.enabled,
  });
  final List<T> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final String Function(T)? labels;
  final Color accent;
  final bool Function(T)? enabled;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          Builder(builder: (context) {
            final on = o == value;
            final ok = enabled?.call(o) ?? true;
            return Pressable(
              onTap: ok ? () => onChanged(o) : null,
              enabled: ok,
              child: AnimatedContainer(
                duration: Motion.base,
                curve: Motion.ease,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: on ? accent.withValues(alpha: 0.16) : Ix.panelLow,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: on ? accent.withValues(alpha: 0.55) : Ix.line),
                ),
                child: AnimatedDefaultTextStyle(
                  duration: Motion.base,
                  style: TextStyles.button.copyWith(fontSize: 13, color: on ? Ix.text : Ix.text2),
                  child: Text(labels?.call(o) ?? '$o'),
                ),
              ),
            );
          }),
      ],
    );
  }
}

/// Small coloured tag.
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.color = Ix.text2, this.icon});
  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: color), const SizedBox(width: 5)],
        Text(text, style: TextStyles.small.copyWith(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
      ]),
    );
  }
}

/// Shown when something failed: what happened, and a way to try again.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, this.onRetry, this.offline = false});
  final String message;
  final VoidCallback? onRetry;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: Ix.danger.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded, color: Ix.danger, size: 26),
          ),
          const SizedBox(height: Space.lg),
          Text(offline ? 'Server unreachable' : 'That didn\'t work', style: TextStyles.title),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Text(message, style: TextStyles.bodySoft, textAlign: TextAlign.center),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: Space.lg),
            IxButton(label: 'Try again', icon: Icons.refresh_rounded, kind: ButtonKind.soft, onPressed: onRetry),
          ],
        ]),
      ),
    );
  }
}

/// Soft shimmering placeholder block.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, this.height = 120, this.radius = Radii.lg});
  final double height;
  final double radius;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: Ix.line),
          gradient: LinearGradient(
            begin: Alignment(-1.5 + _c.value * 3, -0.2),
            end: Alignment(-0.5 + _c.value * 3, 0.2),
            colors: const [Ix.panel, Color(0xFF16222B), Ix.panel],
          ),
        ),
      ),
    );
  }
}
