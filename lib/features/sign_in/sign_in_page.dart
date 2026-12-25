import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_urls.dart';
import '../../core/api/ixora_api.dart';
import '../../core/design/motion.dart';
import '../../core/design/tokens.dart';
import '../../core/di/di.dart';
import '../../core/live/live_feed.dart';
import '../../core/session/session.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/page.dart';
import 'widgets/server_sheet.dart';

class SignInState {
  const SignInState({this.busy = false, this.error, this.done = false, this.attempt = 0});
  final bool busy;
  final String? error;
  final bool done;
  final int attempt;
}

class SignInCubit extends Cubit<SignInState> {
  SignInCubit() : super(const SignInState());

  Future<void> signIn(String user, String pass) async {
    emit(SignInState(busy: true, attempt: state.attempt));
    try {
      final client = await sl<IxoraApi>().login(user.trim(), pass);
      await sl<Session>().signIn(client);
      sl<LiveHub>()
        ..clear()
        ..start(ApiUrls.hubUrl);
      emit(SignInState(done: true, attempt: state.attempt));
    } on ApiException catch (e) {
      emit(SignInState(error: e.message, attempt: state.attempt + 1));
    }
  }
}

class SignInPage extends StatelessWidget {
  const SignInPage({super.key, this.frozen = false});
  final bool frozen;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignInCubit(),
      child: Scaffold(
        body: PondBackground(
          frozenAt: frozen ? 18 : null,
          child: SafeArea(
            child: LayoutBuilder(builder: (context, c) {
              final wide = c.maxWidth >= 900;
              if (wide) {
                return Row(children: [
                  const Expanded(child: _Story()),
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: SizedBox(width: 440, child: Center(child: Reveal(delay: const Duration(milliseconds: 150), child: const _Form()))),
                  ),
                ]);
              }
              return ListView(padding: const EdgeInsets.fromLTRB(20, 36, 20, 24), children: [
                Reveal(child: const Brand(size: 34, caption: 'HEXABITZ')),
                const SizedBox(height: 44),
                Reveal(
                  delay: const Duration(milliseconds: 80),
                  child: Text('Your pond,\nlive.', style: TextStyles.display.copyWith(fontSize: 36)),
                ),
                const SizedBox(height: 10),
                Reveal(
                  delay: const Duration(milliseconds: 140),
                  child: Text('Watch the Jungfrau board and every Lemna as the readings arrive.', style: TextStyles.bodySoft),
                ),
                const SizedBox(height: 32),
                Reveal(delay: const Duration(milliseconds: 220), child: const _Form()),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}

class _Story extends StatelessWidget {
  const _Story();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(64, 56, 32, 56),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Reveal(child: const Brand(size: 36, caption: 'HEXABITZ')),
        const Spacer(),
        Reveal(
          delay: const Duration(milliseconds: 80),
          child: Text('Your pond,\nlive.', style: TextStyles.display.copyWith(fontSize: 56, height: 1.05, letterSpacing: -1.6)),
        ),
        const SizedBox(height: 18),
        Reveal(
          delay: const Duration(milliseconds: 160),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              'Watch the Jungfrau board and every Lemna module as the readings arrive, steer the motors and the valve, and look back over any stretch of time.',
              style: TextStyles.bodySoft.copyWith(fontSize: 16, height: 1.6),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Reveal(
          delay: const Duration(milliseconds: 240),
          child: const Wrap(spacing: 10, runSpacing: 10, children: [
            Tag('4 NTC probes', color: Ix.coral, icon: Icons.thermostat_rounded),
            Tag('Water switch', color: Ix.teal, icon: Icons.water_drop_rounded),
            Tag('Lemna sensors', color: Ix.leaf, icon: Icons.eco_rounded),
            Tag('History', color: Ix.amber, icon: Icons.insights_rounded),
          ]),
        ),
        const Spacer(flex: 2),
      ]),
    );
  }
}

class _Form extends StatefulWidget {
  const _Form();

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _form = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _pass = TextEditingController();

  void _submit() {
    if (_form.currentState?.validate() ?? false) {
      context.read<SignInCubit>().signIn(_user.text, _pass.text);
    }
  }

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignInCubit, SignInState>(
      listener: (context, s) {
        if (s.done) Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      },
      builder: (context, s) => _Shake(
        trigger: s.attempt,
        child: Panel(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _form,
            child: AutofillGroup(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                Text('Welcome to Ixora', style: TextStyles.title.copyWith(fontSize: 22)),
                const SizedBox(height: 4),
                Text('Sign in to reach your board.', style: TextStyles.bodySoft),
                const SizedBox(height: 26),
                IxField(
                  controller: _user,
                  label: 'Username',
                  icon: Icons.person_outline_rounded,
                  autofillHints: const [AutofillHints.username],
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your username' : null,
                ),
                const SizedBox(height: 16),
                IxField(
                  controller: _pass,
                  label: 'Password',
                  icon: Icons.lock_outline_rounded,
                  obscure: true,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
                ),
                AnimatedSize(
                  duration: Motion.base,
                  curve: Motion.ease,
                  child: s.error == null
                      ? const SizedBox(height: 24)
                      : Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(children: [
                            const Icon(Icons.error_outline_rounded, size: 16, color: Ix.danger),
                            const SizedBox(width: 8),
                            Expanded(child: Text(s.error!, style: TextStyles.small.copyWith(color: Ix.danger))),
                          ]),
                        ),
                ),
                IxButton(label: 'Sign in', icon: Icons.arrow_forward_rounded, expand: true, loading: s.busy, onPressed: _submit),
                const SizedBox(height: 18),
                const _ServerChip(),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServerChip extends StatefulWidget {
  const _ServerChip();

  @override
  State<_ServerChip> createState() => _ServerChipState();
}

class _ServerChipState extends State<_ServerChip> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Pressable(
        onTap: () async {
          await showServerSheet(context);
          if (mounted) setState(() {});
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: Ix.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.dns_outlined, size: 15, color: Ix.text3),
            const SizedBox(width: 8),
            Text(ApiUrls.url.replaceFirst(RegExp('^https?://'), ''), style: TextStyles.numberSmall.copyWith(color: Ix.text2, fontSize: 12)),
            const SizedBox(width: 6),
            const Icon(Icons.edit_outlined, size: 13, color: Ix.text3),
          ]),
        ),
      ),
    );
  }
}

/// Shakes its child gently each time [trigger] grows.
class _Shake extends StatefulWidget {
  const _Shake({required this.trigger, required this.child});
  final int trigger;
  final Widget child;

  @override
  State<_Shake> createState() => _ShakeState();
}

class _ShakeState extends State<_Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));

  @override
  void didUpdateWidget(_Shake old) {
    super.didUpdateWidget(old);
    if (widget.trigger > old.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = _c.value;
        final dx = math.sin(t * math.pi * 5) * 7 * (1 - t);
        return Transform.translate(offset: Offset(isCompact(context) ? dx * 0.7 : dx, 0), child: child);
      },
    );
  }
}
