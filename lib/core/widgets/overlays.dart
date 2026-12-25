import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../design/motion.dart';
import '../design/tokens.dart';
import 'basics.dart';

/// Opens [builder] over a blurred backdrop. On wide screens it is a centred
/// card that settles in; on phones it rises from the bottom like a sheet.
Future<T?> showIxSheet<T>(BuildContext context, {required WidgetBuilder builder, double maxWidth = 460}) {
  final compact = MediaQuery.sizeOf(context).width < 640;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 520),
    pageBuilder: (context, _, _) => const SizedBox.shrink(),
    transitionBuilder: (context, animation, _, _) {
      final t = CurvedAnimation(parent: animation, curve: Motion.ease, reverseCurve: Curves.easeInCubic);
      return AnimatedBuilder(
        animation: t,
        builder: (context, _) {
          final card = Material(
            type: MaterialType.transparency,
            child: Container(
              constraints: BoxConstraints(maxWidth: compact ? double.infinity : maxWidth),
              decoration: BoxDecoration(
                color: Ix.panelHi,
                borderRadius: compact
                    ? const BorderRadius.vertical(top: Radius.circular(Radii.xl))
                    : BorderRadius.circular(Radii.xl),
                border: Border.all(color: Ix.lineStrong),
                boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 60, offset: Offset(0, 30))],
              ),
              padding: EdgeInsets.fromLTRB(
                  Space.xl, compact ? Space.md : Space.xl, Space.xl, Space.xl + MediaQuery.paddingOf(context).bottom),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (compact)
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: Space.lg),
                      decoration: BoxDecoration(color: Ix.lineStrong, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                Builder(builder: builder),
              ]),
            ),
          );
          return Stack(children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14 * t.value, sigmaY: 14 * t.value),
                  child: ColoredBox(color: Colors.black.withValues(alpha: 0.45 * t.value)),
                ),
              ),
            ),
            if (compact)
              Align(
                alignment: Alignment.bottomCenter,
                child: FractionalTranslation(translation: Offset(0, 1 - t.value), child: card),
              )
            else
              Center(
                child: Opacity(
                  opacity: t.value,
                  child: Transform.translate(
                    offset: Offset(0, (1 - t.value) * 24),
                    child: Transform.scale(scale: 0.95 + 0.05 * t.value, child: card),
                  ),
                ),
              ),
          ]);
        },
      );
    },
  );
}

/// Asks before something that changes the device. Returns true on confirm.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  IconData icon = Icons.help_outline_rounded,
  bool danger = false,
}) async {
  final ok = await showIxSheet<bool>(
    context,
    maxWidth: 420,
    builder: (context) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: (danger ? Ix.danger : Ix.coral).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: danger ? Ix.danger : Ix.coral),
      ),
      const SizedBox(height: Space.lg),
      Text(title, style: TextStyles.title),
      const SizedBox(height: 6),
      Text(message, style: TextStyles.bodySoft),
      const SizedBox(height: Space.xl),
      Row(children: [
        Expanded(
          child: IxButton(label: 'Cancel', kind: ButtonKind.ghost, onPressed: () => Navigator.pop(context, false)),
        ),
        const SizedBox(width: Space.md),
        Expanded(
          child: IxButton(
            label: action,
            kind: danger ? ButtonKind.danger : ButtonKind.primary,
            onPressed: () => Navigator.pop(context, true),
          ),
        ),
      ]),
    ]),
  );
  return ok ?? false;
}

/// A small message that glides down from the top and leaves on its own.
void showToast(BuildContext context, String message, {bool error = false, IconData? icon}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late OverlayEntry entry;
  entry = OverlayEntry(builder: (_) => _Toast(message: message, error: error, icon: icon, onDone: () => entry.remove()));
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  const _Toast({required this.message, required this.error, this.icon, required this.onDone});
  final String message;
  final bool error;
  final IconData? icon;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 560), reverseDuration: const Duration(milliseconds: 320));
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _c.forward();
    _t = Timer(const Duration(milliseconds: 2800), () async {
      if (!mounted) return;
      await _c.reverse();
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.error ? Ix.danger : Ix.leaf;
    final t = CurvedAnimation(parent: _c, curve: Motion.settle, reverseCurve: Curves.easeInCubic);
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 16,
      left: 16,
      right: 16,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: t,
          builder: (context, child) => Opacity(
            opacity: t.value.clamp(0, 1),
            child: Transform.translate(offset: Offset(0, -30 * (1 - t.value)), child: child),
          ),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: Ix.panelHi.withValues(alpha: 0.86),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Ix.lineStrong),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(widget.icon ?? (widget.error ? Icons.error_outline_rounded : Icons.check_circle_rounded),
                        size: 18, color: color),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Material(
                        type: MaterialType.transparency,
                        child: Text(widget.message, style: TextStyles.body.copyWith(fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
