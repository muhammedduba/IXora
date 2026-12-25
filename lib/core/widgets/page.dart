import 'package:material_ui/material_ui.dart';

import '../design/motion.dart';
import '../design/tokens.dart';
import '../live/live_feed.dart';
import 'basics.dart';

bool isCompact(BuildContext context) => MediaQuery.sizeOf(context).width < 760;

/// Scrollable page body with the standard padding and a comfortable max width.
class PageScroll extends StatelessWidget {
  const PageScroll({super.key, required this.children, this.maxWidth = 1280});
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(compact ? 16 : 32, compact ? 8 : 28, compact ? 16 : 32, compact ? 120 : 40),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var i = 0; i < children.length; i++) Reveal.staggered(index: i, child: children[i]),
            ]),
          ),
        ),
      ],
    );
  }
}

/// Big page title with an optional line under it and actions on the right.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.actions = const []});
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: compact ? TextStyles.display.copyWith(fontSize: 26) : TextStyles.display),
      if (subtitle != null) ...[
        const SizedBox(height: 4),
        Text(subtitle!, style: TextStyles.bodySoft),
      ],
    ]);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xl),
      child: compact
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              text,
              if (actions.isNotEmpty) ...[
                const SizedBox(height: Space.lg),
                Wrap(spacing: 10, runSpacing: 10, children: actions),
              ],
            ])
          : Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: text),
              for (final a in actions) Padding(padding: const EdgeInsets.only(left: 10), child: a),
            ]),
    );
  }
}

/// Lays children out in as many equal columns as fit.
class AdaptiveGrid extends StatelessWidget {
  const AdaptiveGrid({super.key, required this.children, this.minItemWidth = 300, this.spacing = 16, this.maxColumns = 4, this.equalHeights = true});
  final List<Widget> children;
  final bool equalHeights;
  final double minItemWidth;
  final double spacing;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = ((c.maxWidth + spacing) / (minItemWidth + spacing)).floor().clamp(1, maxColumns);
      final w = (c.maxWidth - spacing * (cols - 1)) / cols;
      if (!equalHeights || cols == 1) {
        return Wrap(spacing: spacing, runSpacing: spacing, children: [
          for (final child in children) SizedBox(width: w, child: child),
        ]);
      }
      // Rows whose items share the tallest item's height.
      final rows = <Widget>[];
      for (var i = 0; i < children.length; i += cols) {
        final items = children.sublist(i, (i + cols).clamp(0, children.length));
        rows.add(IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var j = 0; j < cols; j++) ...[
              if (j > 0) SizedBox(width: spacing),
              SizedBox(width: w, child: j < items.length ? items[j] : null),
            ],
          ]),
        ));
        if (i + cols < children.length) rows.add(SizedBox(height: spacing));
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
    });
  }
}

/// Gap between page sections.
class Gap extends StatelessWidget {
  // ignore: use_key_in_widget_constructors
  const Gap([this.size = Space.lg]);
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(height: size, width: size);
}

/// "Live", "Connecting…", "Offline" — with a breathing dot.
class LivePill extends StatelessWidget {
  const LivePill({super.key, required this.status});
  final FeedStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, breathe) = switch (status) {
      FeedStatus.live => ('Live', Ix.leaf, true),
      FeedStatus.connecting => ('Connecting', Ix.amber, true),
      FeedStatus.reconnecting => ('Reconnecting', Ix.amber, true),
      FeedStatus.offline => ('Offline', Ix.danger, false),
      FeedStatus.idle => ('Idle', Ix.text3, false),
    };
    return AnimatedContainer(
      duration: Motion.base,
      padding: const EdgeInsets.only(left: 4, right: 12, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        BreathingDot(color: color, size: 7, active: breathe),
        SoftSwitcher(
          alignment: Alignment.centerLeft,
          child: Text(label, key: ValueKey(label), style: TextStyles.small.copyWith(color: color, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}
