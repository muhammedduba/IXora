import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/ixora_api.dart';
import '../../core/design/motion.dart';
import '../../core/design/tokens.dart';
import '../../core/di/di.dart';
import '../../core/models/models.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/overlays.dart';
import '../../core/widgets/page.dart';
import 'users_cubit.dart';
import 'widgets/user_editor.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => UsersCubit(sl<IxoraApi>())..load(), child: const _UsersBody());
  }
}

class _UsersBody extends StatelessWidget {
  const _UsersBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UsersCubit, UsersState>(builder: (context, s) {
      final cubit = context.read<UsersCubit>();
      Widget list;
      if (s.loading) {
        list = Column(key: const ValueKey('l'), children: [
          for (var i = 0; i < 4; i++) const Padding(padding: EdgeInsets.only(bottom: 12), child: Shimmer(height: 76)),
        ]);
      } else if (s.error != null && s.users.isEmpty) {
        list = ErrorState(key: const ValueKey('e'), message: s.error!, offline: s.offline, onRetry: cubit.load);
      } else if (s.visible.isEmpty) {
        list = Padding(
          key: const ValueKey('none'),
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Center(child: Text('No one matches “${s.query}”.', style: TextStyles.bodySoft)),
        );
      } else {
        list = AdaptiveGrid(
          key: const ValueKey('list'),
          minItemWidth: 340,
          maxColumns: 3,
          spacing: 12,
          children: [
            for (var i = 0; i < s.visible.length; i++)
              Reveal.staggered(
                key: ValueKey(s.visible[i].id),
                index: i,
                child: _UserCard(
                  user: s.visible[i],
                  busy: s.busyId == s.visible[i].id,
                  onEdit: () => _edit(context, s.visible[i]),
                  onDelete: () => _delete(context, s.visible[i]),
                ),
              ),
          ],
        );
      }
      return PageScroll(children: [
        PageHeader(
          title: 'Users',
          subtitle: s.loading ? 'Loading…' : '${s.users.length} people can sign in to Ixora',
          actions: [IxButton(label: 'New user', icon: Icons.person_add_alt_1_rounded, onPressed: () => _edit(context, null))],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(width: 420, child: _SearchBox(onChanged: cubit.search)),
        ),
        const Gap(),
        SoftSwitcher(child: list),
      ]);
    });
  }

  Future<void> _edit(BuildContext context, UserModel? user) async {
    final cubit = context.read<UsersCubit>();
    final saved = await showUserEditor(context, user: user, onSave: (u) => cubit.save(u, isNew: user == null));
    if (saved == true && context.mounted) {
      showToast(context, user == null ? 'User added' : 'Changes saved');
    }
  }

  Future<void> _delete(BuildContext context, UserModel user) async {
    final ok = await confirm(
      context,
      title: 'Delete ${user.fullName.isEmpty ? user.userName : user.fullName}?',
      message: '@${user.userName} will no longer be able to sign in. This can\'t be undone.',
      action: 'Delete',
      icon: Icons.person_remove_alt_1_rounded,
      danger: true,
    );
    if (!ok || !context.mounted) return;
    final err = await context.read<UsersCubit>().delete(user);
    if (context.mounted) showToast(context, err ?? 'User deleted', error: err != null);
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.onChanged});
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      style: TextStyles.body,
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Search by name or username',
        hintStyle: TextStyles.bodySoft.copyWith(color: Ix.text3),
        prefixIcon: const Icon(Icons.search_rounded, size: 20, color: Ix.text3),
        filled: true,
        fillColor: Ix.panel,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Ix.line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Ix.coral.withValues(alpha: 0.6))),
      ),
    );
  }
}

const _roleColors = {1: Ix.coral, 2: Ix.teal, 3: Ix.amber, 4: Ix.violet};

class _UserCard extends StatefulWidget {
  const _UserCard({required this.user, required this.onEdit, required this.onDelete, this.busy = false});
  final UserModel user;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool busy;

  @override
  State<_UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<_UserCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    final color = _roleColors[u.role] ?? Ix.text2;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.ease,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _hover ? Ix.panelHi : Ix.panel,
          borderRadius: BorderRadius.circular(Radii.lg),
          border: Border.all(color: _hover ? Ix.lineStrong : Ix.line),
        ),
        child: AnimatedOpacity(
          duration: Motion.base,
          opacity: widget.busy ? 0.4 : 1,
          child: Row(children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0.12)]),
              ),
              child: Text(u.initials, style: TextStyles.heading.copyWith(color: Ix.text)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(u.fullName.isEmpty ? u.userName : u.fullName, style: TextStyles.heading, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Row(children: [
                  Flexible(child: Text('@${u.userName}', style: TextStyles.small, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  if (u.role != 0) ...[const SizedBox(width: 8), Tag(roleLabel(u.role), color: color)],
                ]),
              ]),
            ),
            IxIconButton(icon: Icons.edit_outlined, tooltip: 'Edit', size: 36, onPressed: widget.onEdit),
            const SizedBox(width: 6),
            IxIconButton(icon: Icons.delete_outline_rounded, tooltip: 'Delete', size: 36, color: Ix.danger, onPressed: widget.onDelete),
          ]),
        ),
      ),
    );
  }
}
