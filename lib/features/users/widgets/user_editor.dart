import 'package:material_ui/material_ui.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/widgets/basics.dart';
import '../../../core/widgets/overlays.dart';

/// Same password rule as before: 6+ characters with at least one digit.
String? passwordRule(String? v) {
  final p = v ?? '';
  if (p.isEmpty) return 'Password is required';
  if (p.length < 6) return 'Use at least 6 characters';
  if (!RegExp(r'[0-9]').hasMatch(p)) return 'Add at least one digit (0-9)';
  return null;
}

/// New/edit user sheet. [onSave] returns an error message or null.
Future<bool?> showUserEditor(BuildContext context, {UserModel? user, required Future<String?> Function(UserModel) onSave}) {
  return showIxSheet<bool>(context, maxWidth: 480, builder: (_) => _Editor(user: user, onSave: onSave));
}

class _Editor extends StatefulWidget {
  const _Editor({this.user, required this.onSave});
  final UserModel? user;
  final Future<String?> Function(UserModel) onSave;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user?.userName ?? '');
  late final _first = TextEditingController(text: widget.user?.firstName ?? '');
  late final _last = TextEditingController(text: widget.user?.lastName ?? '');
  late final _pass = TextEditingController(text: widget.user?.password ?? '');
  bool _busy = false;
  String? _error;

  bool get _isNew => widget.user == null;

  @override
  void dispose() {
    _name.dispose();
    _first.dispose();
    _last.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await widget.onSave(UserModel(
      id: widget.user?.id ?? 0,
      userName: _name.text.trim(),
      role: widget.user?.role ?? 0,
      password: _pass.text,
      firstName: _first.text.trim(),
      lastName: _last.text.trim(),
    ));
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _busy = false;
        _error = err;
      });
    }
  }

  String? _required(String? v) => (v ?? '').trim().isEmpty ? "This field can't be empty" : null;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text(_isNew ? 'New user' : 'Edit user', style: TextStyles.title),
        const SizedBox(height: 4),
        Text(_isNew ? 'They sign in with this username and password.' : 'Change their details or set a new password.',
            style: TextStyles.bodySoft),
        const SizedBox(height: 22),
        IxField(controller: _name, label: 'Username', icon: Icons.alternate_email_rounded, validator: _required, autofocus: _isNew),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: IxField(controller: _first, label: 'First name', validator: _required)),
          const SizedBox(width: 12),
          Expanded(child: IxField(controller: _last, label: 'Last name', validator: _required)),
        ]),
        const SizedBox(height: 14),
        IxField(controller: _pass, label: 'Password', icon: Icons.key_rounded, obscure: true, validator: passwordRule, onSubmitted: (_) => _submit()),
        AnimatedSize(
          duration: Motion.base,
          curve: Motion.ease,
          child: _error == null
              ? const SizedBox(height: 22, width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(children: [
                    const Icon(Icons.error_outline_rounded, size: 16, color: Ix.danger),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_error!, style: TextStyles.small.copyWith(color: Ix.danger))),
                  ]),
                ),
        ),
        Row(children: [
          Expanded(child: IxButton(label: 'Cancel', kind: ButtonKind.ghost, onPressed: () => Navigator.pop(context, false))),
          const SizedBox(width: 12),
          Expanded(child: IxButton(label: _isNew ? 'Add user' : 'Save', loading: _busy, onPressed: _submit)),
        ]),
      ]),
    );
  }
}
