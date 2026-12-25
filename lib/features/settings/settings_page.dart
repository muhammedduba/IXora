import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_urls.dart';
import '../../core/api/ixora_api.dart';
import '../../core/design/tokens.dart';
import '../../core/di/di.dart';
import '../../core/session/session.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/overlays.dart';
import '../../core/widgets/page.dart';
import '../sign_in/widgets/server_sheet.dart';

final _ipPattern = RegExp(r'^(25[0-5]|2[0-4]\d|[01]?\d\d?)\.(25[0-5]|2[0-4]\d|[01]?\d\d?)\.(25[0-5]|2[0-4]\d|[01]?\d\d?)\.(25[0-5]|2[0-4]\d|[01]?\d\d?)$');

bool isValidIp(String v) => _ipPattern.hasMatch(v.trim());

class SettingsState {
  const SettingsState({this.loading = true, this.ip = '', this.draft = '', this.error, this.saving = false, this.syncing = false, this.syncedAt});
  final bool loading;
  final String ip;
  final String draft;
  final String? error;
  final bool saving;
  final bool syncing;
  final DateTime? syncedAt;

  bool get canChange => isValidIp(draft) && draft.trim() != ip;

  SettingsState copyWith({bool? loading, String? ip, String? draft, String? error, bool? saving, bool? syncing, DateTime? syncedAt, bool clear = false}) =>
      SettingsState(
        loading: loading ?? this.loading,
        ip: ip ?? this.ip,
        draft: draft ?? this.draft,
        error: clear ? null : error ?? this.error,
        saving: saving ?? this.saving,
        syncing: syncing ?? this.syncing,
        syncedAt: syncedAt ?? this.syncedAt,
      );
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._api) : super(const SettingsState());
  final IxoraApi _api;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clear: true));
    try {
      final ip = (await _api.deviceIp()).trim();
      final shown = ip.isEmpty ? '1.1.1.1' : ip;
      emit(state.copyWith(loading: false, ip: shown, draft: shown));
    } on ApiException catch (e) {
      emit(state.copyWith(loading: false, error: e.message));
    }
  }

  void edit(String v) => emit(state.copyWith(draft: v));

  Future<String?> changeIp() async {
    emit(state.copyWith(saving: true));
    try {
      await _api.setDeviceIp(state.draft.trim());
      emit(state.copyWith(saving: false, ip: state.draft.trim()));
      return null;
    } on ApiException catch (e) {
      emit(state.copyWith(saving: false));
      return e.message;
    }
  }

  Future<String?> syncClock() async {
    emit(state.copyWith(syncing: true));
    try {
      await _api.syncTime();
      emit(state.copyWith(syncing: false, syncedAt: DateTime.now()));
      return null;
    } on ApiException catch (e) {
      emit(state.copyWith(syncing: false));
      return e.message;
    }
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => SettingsCubit(sl<IxoraApi>())..load(), child: const _SettingsBody());
  }
}

class _SettingsBody extends StatefulWidget {
  const _SettingsBody();

  @override
  State<_SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends State<_SettingsBody> {
  final _ip = TextEditingController();

  @override
  void dispose() {
    _ip.dispose();
    super.dispose();
  }

  Future<void> _change(BuildContext context) async {
    final cubit = context.read<SettingsCubit>();
    final ip = cubit.state.draft.trim();
    final ok = await confirm(
      context,
      title: 'Move the device to $ip?',
      message: 'The Jungfrau board and the server take the new address. Ixora then opens at http://$ip.',
      action: 'Change address',
      icon: Icons.lan_outlined,
    );
    if (!ok || !context.mounted) return;
    final err = await cubit.changeIp();
    if (!context.mounted) return;
    if (err != null) {
      showToast(context, err, error: true);
      return;
    }
    await sl<Session>().setServer('http://$ip');
    if (context.mounted) showToast(context, 'Address changed to $ip');
    if (kIsWeb) await launchUrl(Uri.parse('http://$ip'), webOnlyWindowName: '_self');
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsCubit, SettingsState>(
      listenWhen: (a, b) => a.loading && !b.loading,
      listener: (context, s) => _ip.text = s.draft,
      builder: (context, s) {
        final cubit = context.read<SettingsCubit>();
        final network = Panel(
          title: 'Device network',
          subtitle: 'IP address of the Jungfrau board',
          icon: Icons.lan_outlined,
          accent: Ix.teal,
          child: s.loading
              ? const Padding(padding: EdgeInsets.symmetric(vertical: 30), child: Center(child: LoadingDots()))
              : s.error != null
                  ? ErrorState(message: s.error!, offline: true, onRetry: cubit.load)
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Row(children: [
                        Text('Current', style: TextStyles.small),
                        const SizedBox(width: 10),
                        Tag(s.ip, color: Ix.teal, icon: Icons.router_outlined),
                      ]),
                      const SizedBox(height: 18),
                      IxField(
                        controller: _ip,
                        label: 'New IP address',
                        hint: '192.168.1.100',
                        icon: Icons.edit_location_alt_outlined,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.]')), LengthLimitingTextInputFormatter(15)],
                        onChanged: cubit.edit,
                        errorText: s.draft.isNotEmpty && !isValidIp(s.draft) ? 'Four numbers 0–255 separated by dots' : null,
                      ),
                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.centerRight,
                        child: IxButton(label: 'Change', icon: Icons.swap_horiz_rounded, loading: s.saving, onPressed: s.canChange ? () => _change(context) : null),
                      ),
                    ]),
        );
        final server = Panel(
          title: 'Server address',
          subtitle: 'Where this app reaches the Ixora server',
          icon: Icons.dns_outlined,
          child: Row(children: [
            Expanded(child: Text(ApiUrls.url, style: TextStyles.numberSmall.copyWith(fontSize: 14))),
            IxButton(
              label: 'Edit',
              kind: ButtonKind.soft,
              compact: true,
              onPressed: () async {
                await showServerSheet(context);
                if (mounted) setState(() {});
              },
            ),
          ]),
        );
        final clock = Panel(
          title: 'Device clock',
          subtitle: 'The board takes the time from this device',
          icon: Icons.schedule_rounded,
          accent: Ix.amber,
          child: Row(children: [
            Expanded(
              child: Text(
                s.syncedAt == null ? 'Synced each time the dashboard opens.' : 'Synced at ${DateFormat('HH:mm:ss').format(s.syncedAt!)}',
                style: TextStyles.bodySoft,
              ),
            ),
            IxButton(
              label: 'Sync now',
              kind: ButtonKind.soft,
              compact: true,
              loading: s.syncing,
              onPressed: () async {
                final err = await cubit.syncClock();
                if (context.mounted) showToast(context, err ?? 'Clock synced', error: err != null);
              },
            ),
          ]),
        );
        final about = Panel(
          title: 'About',
          icon: Icons.info_outline_rounded,
          accent: Ix.violet,
          child: Column(children: const [
            _KV('App', 'Ixora 2.0.0'),
            _KV('Built with', 'Flutter 3.50.4 · Dart 3.14'),
            _KV('Live feed', 'SignalR · /readsHub'),
          ]),
        );
        return PageScroll(maxWidth: 1000, children: [
          const PageHeader(title: 'Settings', subtitle: 'Network, server and device.'),
          AdaptiveGrid(minItemWidth: 400, maxColumns: 2, equalHeights: false, children: [network, Column(children: [server, const Gap(), clock, const Gap(), about])]),
        ]);
      },
    );
  }
}

class _KV extends StatelessWidget {
  const _KV(this.k, this.v);
  final String k, v;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(child: Text(k, style: TextStyles.small)),
          Text(v, style: TextStyles.body),
        ]),
      );
}
