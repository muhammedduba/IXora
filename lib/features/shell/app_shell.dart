import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/design/motion.dart';
import '../../core/design/tokens.dart';
import '../../core/di/di.dart';
import '../../core/live/live_feed.dart';
import '../../core/models/models.dart';
import '../../core/session/session.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/overlays.dart';
import '../../core/widgets/page.dart';
import '../analysis/analysis_page.dart';
import '../dashboard/dashboard_page.dart';
import '../lemnas/lemnas_page.dart';
import '../readings/readings_page.dart';
import '../settings/settings_page.dart';
import '../users/users_page.dart';

enum Section {
  dashboard('Dashboard', Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
  lemnas('Lemnas', Icons.eco_outlined, Icons.eco_rounded),
  analysis('Analysis', Icons.insights_outlined, Icons.insights_rounded),
  readings('Readings', Icons.table_rows_outlined, Icons.table_rows_rounded),
  users('Users', Icons.group_outlined, Icons.group_rounded),
  settings('Settings', Icons.tune_outlined, Icons.tune_rounded);

  const Section(this.label, this.icon, this.activeIcon);
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Frame around every signed-in page: a sidebar on wide screens, a floating
/// tab bar on phones, and soft drifting transitions between sections.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initial = Section.dashboard});
  final Section initial;

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  late Section _section = widget.initial;

  void go(Section s) {
    if (s == _section) return;
    setState(() => _section = s);
  }

  Widget _page(Section s) => switch (s) {
        Section.dashboard => const DashboardPage(),
        Section.lemnas => const LemnasPage(),
        Section.analysis => const AnalysisPage(),
        Section.readings => const ReadingsPage(),
        Section.users => const UsersPage(),
        Section.settings => const SettingsPage(),
      };

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);
    final content = AnimatedSwitcher(
      duration: Motion.page,
      reverseDuration: const Duration(milliseconds: 220),
      switchInCurve: Motion.ease,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(children: [...previous, ?current]),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, 18 * (1 - animation.value)),
            child: Transform.scale(scale: 0.99 + 0.01 * animation.value, child: child),
          ),
        ),
      ),
      child: KeyedSubtree(key: ValueKey(_section), child: _page(_section)),
    );

    return Scaffold(
      backgroundColor: Ix.bg,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.9, -1.1),
            radius: 1.4,
            colors: [Color(0xFF13222A), Ix.bg],
          ),
        ),
        child: compact
            ? Stack(children: [
                Column(children: [
                  _TopBar(onProfile: () => _openProfile(context)),
                  Expanded(child: content),
                ]),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14 + MediaQuery.paddingOf(context).bottom,
                  child: _TabBar(current: _section, onSelect: (s) => s == null ? _openMore(context) : go(s)),
                ),
              ])
            : Row(children: [
                _Sidebar(current: _section, onSelect: go, onProfile: () => _openProfile(context)),
                Expanded(child: content),
              ]),
      ),
    );
  }

  void _openMore(BuildContext context) {
    showIxSheet<void>(
      context,
      builder: (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text('More', style: TextStyles.title),
        const SizedBox(height: 16),
        for (final s in [Section.users, Section.settings])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _MoreRow(
              icon: s.activeIcon,
              label: s.label,
              selected: _section == s,
              onTap: () {
                Navigator.pop(ctx);
                go(s);
              },
            ),
          ),
        _MoreRow(
          icon: Icons.person_rounded,
          label: 'Profile',
          onTap: () {
            Navigator.pop(ctx);
            _openProfile(context);
          },
        ),
      ]),
    );
  }

  void _openProfile(BuildContext context) {
    final c = sl<Session>().client;
    showIxSheet<void>(
      context,
      maxWidth: 400,
      builder: (ctx) => Column(mainAxisSize: MainAxisSize.min, children: [
        _Avatar(text: _initials(c), size: 64),
        const SizedBox(height: 14),
        Text(c?.displayName ?? 'User', style: TextStyles.title),
        const SizedBox(height: 4),
        Text('@${c?.username ?? ''}', style: TextStyles.bodySoft),
        const SizedBox(height: 12),
        Tag(c?.roleName ?? 'Member', color: Ix.coral, icon: Icons.verified_user_outlined),
        const SizedBox(height: 26),
        IxButton(
          label: 'Log out',
          icon: Icons.logout_rounded,
          kind: ButtonKind.danger,
          expand: true,
          onPressed: () async {
            await sl<LiveHub>().stop();
            await sl<Session>().signOut();
            if (ctx.mounted) Navigator.of(ctx).pushNamedAndRemoveUntil(AppRoutes.signIn, (_) => false);
          },
        ),
      ]),
    );
  }
}

String _initials(ClientModel? c) {
  final f = (c?.firstName ?? '').trim();
  final l = (c?.lastName ?? '').trim();
  final s = '${f.isNotEmpty ? f[0] : ''}${l.isNotEmpty ? l[0] : ''}';
  if (s.isNotEmpty) return s.toUpperCase();
  final u = c?.username ?? '?';
  return u.isEmpty ? '?' : u[0].toUpperCase();
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.text, this.size = 36});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [Color(0xFF2A3A44), Color(0xFF1A262E)]),
          border: Border.all(color: Ix.lineStrong),
        ),
        child: Text(text, style: TextStyles.heading.copyWith(fontSize: size * 0.36)),
      );
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.current, required this.onSelect, required this.onProfile});
  final Section current;
  final ValueChanged<Section> onSelect;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final client = sl<Session>().client;
    const itemH = 46.0;
    return Container(
      width: 248,
      decoration: const BoxDecoration(
        color: Color(0xCC0A1116),
        border: Border(right: BorderSide(color: Ix.line)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 26, 16, 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Padding(padding: EdgeInsets.only(left: 8), child: Brand(size: 30, caption: 'HEXABITZ')),
        const SizedBox(height: 34),
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 10),
          child: Text('MENU', style: TextStyles.label),
        ),
        SizedBox(
          height: itemH * Section.values.length,
          child: Stack(children: [
            AnimatedPositioned(
              duration: Motion.slow,
              curve: Motion.ease,
              top: itemH * current.index,
              left: 0,
              right: 0,
              height: itemH,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                  color: Ix.panelHi,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Ix.line),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 3,
                    height: 18,
                    decoration: BoxDecoration(color: Ix.coral, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
              ),
            ),
            Column(children: [
              for (final s in Section.values)
                SizedBox(
                  height: itemH,
                  child: _NavItem(section: s, selected: s == current, onTap: () => onSelect(s)),
                ),
            ]),
          ]),
        ),
        const Spacer(),
        ValueListenableBuilder<FeedStatus>(
          valueListenable: sl<LiveHub>().status,
          builder: (context, s, _) => Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 14),
            child: Align(alignment: Alignment.centerLeft, child: LivePill(status: s)),
          ),
        ),
        Pressable(
          onTap: onProfile,
          scale: 0.98,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Ix.panel,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Ix.line),
            ),
            child: Row(children: [
              _Avatar(text: _initials(client)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(client?.displayName ?? 'User', style: TextStyles.heading.copyWith(fontSize: 13.5), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(client?.roleName ?? '', style: TextStyles.small.copyWith(fontSize: 11.5)),
                ]),
              ),
              const Icon(Icons.unfold_more_rounded, size: 18, color: Ix.text3),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({required this.section, required this.selected, required this.onTap});
  final Section section;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.selected;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedPadding(
          duration: Motion.base,
          curve: Motion.ease,
          padding: EdgeInsets.only(left: on ? 18 : (_hover ? 16 : 14)),
          child: Row(children: [
            AnimatedSwitcher(
              duration: Motion.base,
              child: Icon(on ? widget.section.activeIcon : widget.section.icon,
                  key: ValueKey(on), size: 20, color: on ? Ix.coral : (_hover ? Ix.text : Ix.text2)),
            ),
            const SizedBox(width: 12),
            AnimatedDefaultTextStyle(
              duration: Motion.base,
              style: TextStyles.body.copyWith(
                fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                color: on ? Ix.text : (_hover ? Ix.text : Ix.text2),
              ),
              child: Text(widget.section.label),
            ),
          ]),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onProfile});
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        child: Row(children: [
          const Brand(size: 26),
          const Spacer(),
          ValueListenableBuilder<FeedStatus>(
            valueListenable: sl<LiveHub>().status,
            builder: (context, s, _) => LivePill(status: s),
          ),
          const SizedBox(width: 10),
          Pressable(onTap: onProfile, child: _Avatar(text: _initials(sl<Session>().client), size: 34)),
        ]),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.current, required this.onSelect});
  final Section current;

  /// Null means "More".
  final ValueChanged<Section?> onSelect;

  static const _tabs = [Section.dashboard, Section.lemnas, Section.analysis, Section.readings];

  @override
  Widget build(BuildContext context) {
    final idx = _tabs.contains(current) ? _tabs.indexOf(current) : 4;
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          height: 64,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xCC111B22),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Ix.lineStrong),
          ),
          child: LayoutBuilder(builder: (context, c) {
            final w = c.maxWidth / 5;
            return Stack(children: [
              AnimatedPositioned(
                duration: Motion.slow,
                curve: Motion.ease,
                left: w * idx,
                width: w,
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Ix.coral.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              Row(children: [
                for (var i = 0; i < 5; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(i < 4 ? _tabs[i] : null),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(
                          i < 4 ? (i == idx ? _tabs[i].activeIcon : _tabs[i].icon) : Icons.more_horiz_rounded,
                          size: 21,
                          color: i == idx ? Ix.coral : Ix.text2,
                        ),
                        const SizedBox(height: 3),
                        Text(i < 4 ? _tabs[i].label : 'More',
                            style: TextStyles.small.copyWith(fontSize: 10.5, color: i == idx ? Ix.text : Ix.text3, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
              ]),
            ]);
          }),
        ),
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({required this.icon, required this.label, required this.onTap, this.selected = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        scale: 0.98,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? Ix.coral.withValues(alpha: 0.12) : Ix.panel,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Ix.line),
          ),
          child: Row(children: [
            Icon(icon, size: 20, color: selected ? Ix.coral : Ix.text2),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: TextStyles.body.copyWith(fontWeight: FontWeight.w500))),
            const Icon(Icons.chevron_right_rounded, color: Ix.text3),
          ]),
        ),
      );
}
