import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/ixora_api.dart';
import '../../core/design/motion.dart';
import '../../core/design/tokens.dart';
import '../../core/di/di.dart';
import '../../core/export/excel_export.dart';
import '../../core/live/firmware_watch.dart';
import '../../core/live/live_builder.dart';
import '../../core/live/live_feed.dart';
import '../../core/models/models.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/charts.dart';
import '../../core/widgets/firmware_gate.dart';
import '../../core/widgets/overlays.dart';
import '../../core/widgets/page.dart';
import 'lemnas_cubit.dart';
import 'widgets/lemna_picker.dart';

class LemnasPage extends StatelessWidget {
  const LemnasPage({super.key, this.initial});
  final int? initial;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LemnasCubit(sl<IxoraApi>(), sl<FirmwareWatch>(), initial: initial),
      child: const FirmwareGate(child: _LemnasBody()),
    );
  }
}

class _LemnasBody extends StatelessWidget {
  const _LemnasBody();

  @override
  Widget build(BuildContext context) {
    return LiveBuilder(builder: (context, recent, tick) {
      final latest = recent.isEmpty ? null : recent.last;
      final lemnas = latest?.lemnas ?? const <LemnaFrame>[];
      final cubit = context.read<LemnasCubit>();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) cubit.keepValid([for (final l in lemnas) l.lemnaId]);
      });
      return BlocBuilder<LemnasCubit, LemnasState>(builder: (context, s) {
        final id = s.selected;
        final current = id == null ? null : latest?.lemna(id);
        List<double> series(String key) => [
              for (final f in recent)
                if (id != null && f.lemna(id) != null) f.lemna(id)!.v(key),
            ];
        return PageScroll(children: [
          PageHeader(
            title: 'Lemnas',
            subtitle: latest == null
                ? 'Waiting for the board…'
                : lemnas.isEmpty
                    ? 'No Lemna is online right now'
                    : '${lemnas.length} modules online · readings every second',
            actions: [
              IxButton(
                label: 'Update all',
                icon: Icons.system_update_alt_rounded,
                kind: ButtonKind.soft,
                loading: s.uploading,
                onPressed: () => _update(context),
              ),
              IxButton(
                label: 'Reset all',
                icon: Icons.restart_alt_rounded,
                kind: ButtonKind.soft,
                loading: s.resetting,
                onPressed: () => _reset(context),
              ),
              IxButton(
                label: 'Export',
                icon: Icons.file_download_outlined,
                kind: ButtonKind.soft,
                onPressed: () => _export(context),
              ),
            ],
          ),
          Panel(
            title: 'Modules',
            subtitle: 'Choose a Lemna to follow',
            icon: Icons.eco_rounded,
            accent: Ix.leaf,
            child: SoftSwitcher(
              child: lemnas.isEmpty
                  ? Padding(
                      key: const ValueKey('none'),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Row(children: [
                        const LoadingDots(),
                        const SizedBox(width: 12),
                        Expanded(child: Text('Listening for Lemnas on the bus…', style: TextStyles.bodySoft)),
                      ]),
                    )
                  : LayoutBuilder(
                      key: const ValueKey('list'),
                      builder: (context, c) {
                        final picker = LemnaPicker(lemnas: lemnas, selected: id, onSelect: cubit.select);
                        final info = _SelectedInfo(lemna: current, state: s, onBlink: () => _blink(context));
                        if (c.maxWidth < 760) {
                          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [picker, const SizedBox(height: 16), info]);
                        }
                        return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                          Expanded(child: picker),
                          const SizedBox(width: 16),
                          SizedBox(width: 330, child: info),
                        ]);
                      },
                    ),
            ),
          ),
          const Gap(),
          if (current != null) ...[
            AdaptiveGrid(minItemWidth: 300, maxColumns: 3, children: [
              Panel(
                title: 'Orientation',
                subtitle: 'Pitch, roll and yaw',
                icon: Icons.threed_rotation_rounded,
                accent: Ix.leaf,
                child: SizedBox(
                  height: 178,
                  child: Row(children: [
                    Expanded(child: Center(child: OrientationTile(pitch: current.v('pitch'), roll: current.v('Roll'), yaw: current.v('Yaw')))),
                    Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _Angle('Pitch', current.v('pitch')),
                      _Angle('Roll', current.v('Roll')),
                      _Angle('Yaw', current.v('Yaw')),
                    ]),
                  ]),
                ),
              ),
              LiveChartPanel(
                title: 'Temperature',
                unit: '°C',
                tick: tick,
                height: 130,
                icon: Icons.device_thermostat_rounded,
                series: [ChartSeries('Lemna', Ix.coral, series('LemnaTemp'))],
              ),
              LiveChartPanel(
                title: 'Humidity',
                unit: '%',
                tick: tick,
                height: 130,
                icon: Icons.water_drop_outlined,
                series: [ChartSeries('Lemna', Ix.sky, series('LemnaHumdity'))],
              ),
              LiveChartPanel(
                title: 'Pressure',
                unit: 'Pa',
                tick: tick,
                height: 130,
                decimals: 0,
                icon: Icons.compress_rounded,
                series: [ChartSeries('Lemna', Ix.amber, series('Pressure'))],
              ),
              LiveChartPanel(
                title: 'Accelerometer',
                unit: 'm/s²',
                tick: tick,
                height: 130,
                decimals: 2,
                icon: Icons.speed_rounded,
                series: [
                  ChartSeries('x', Ix.coral, series('Accx')),
                  ChartSeries('y', Ix.teal, series('Accy')),
                  ChartSeries('z', Ix.violet, series('Accz')),
                ],
              ),
              LiveChartPanel(
                title: 'Gyrometer',
                unit: 'deg/s',
                tick: tick,
                height: 130,
                decimals: 2,
                icon: Icons.rotate_right_rounded,
                series: [
                  ChartSeries('x', Ix.amber, series('Gryx')),
                  ChartSeries('y', Ix.sky, series('Gryy')),
                  ChartSeries('z', Ix.rose, series('Gryz')),
                ],
              ),
            ]),
            const Gap(),
            AdaptiveGrid(minItemWidth: 420, maxColumns: 2, children: [
              LiveChartPanel(
                title: 'Pitch, yaw & roll',
                unit: 'deg',
                tick: tick,
                height: 150,
                icon: Icons.explore_outlined,
                series: [
                  ChartSeries('Pitch', Ix.teal, series('pitch')),
                  ChartSeries('Yaw', Ix.violet, series('Yaw')),
                  ChartSeries('Roll', Ix.amber, series('Roll')),
                ],
              ),
              LiveChartPanel(
                title: 'Light sensor',
                unit: 'lux',
                tick: tick,
                height: 150,
                decimals: 0,
                icon: Icons.wb_sunny_outlined,
                series: [
                  ChartSeries('Red', Ix.lightRed, series('LightRed')),
                  ChartSeries('Green', Ix.lightGreen, series('LightGreen')),
                  ChartSeries('Blue', Ix.lightBlue, series('LightBlue')),
                ],
              ),
            ]),
          ],
        ]);
      });
    });
  }

  Future<void> _blink(BuildContext context) async {
    final err = await context.read<LemnasCubit>().blink();
    if (!context.mounted) return;
    showToast(context, err ?? 'The Lemna LED is on', error: err != null, icon: err == null ? Icons.lightbulb_rounded : null);
  }

  Future<void> _reset(BuildContext context) async {
    final ok = await confirm(
      context,
      title: 'Reset all Lemnas?',
      message: 'Every Lemna restarts. Readings pause for a few seconds and then come back.',
      action: 'Reset',
      icon: Icons.restart_alt_rounded,
      danger: true,
    );
    if (!ok || !context.mounted) return;
    final err = await context.read<LemnasCubit>().resetAll();
    if (context.mounted) showToast(context, err ?? 'The Lemnas are restarting', error: err != null);
  }

  Future<void> _update(BuildContext context) async {
    final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['bin'], dialogTitle: 'Choose firmware');
    if (file == null || !context.mounted) return;
    final ok = await confirm(
      context,
      title: 'Update all Lemnas?',
      message: '${file.name} goes onto every Lemna. Readings stop until the update is done.',
      action: 'Update',
      icon: Icons.system_update_alt_rounded,
    );
    if (!ok || !context.mounted) return;
    final bytes = await file.readAsBytes();
    if (!context.mounted) return;
    final err = await context.read<LemnasCubit>().updateFirmware(bytes, file.name);
    if (context.mounted && err != null) showToast(context, err, error: true);
  }

  Future<void> _export(BuildContext context) async {
    final frames = sl<LiveHub>().session.where((f) => f.lemnas.isNotEmpty).toList();
    if (frames.isEmpty) {
      showToast(context, 'No Lemna readings yet to export', error: true);
      return;
    }
    await deliverFile(lemnasWorkbook(frames), 'Lemnas excel.xlsx');
    if (context.mounted) showToast(context, 'Lemna readings exported', icon: Icons.file_download_done_rounded);
  }
}

class _Angle extends StatelessWidget {
  const _Angle(this.label, this.value);
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.toUpperCase(), style: TextStyles.label.copyWith(fontSize: 10)),
          AnimatedNumber(value: value, decimals: 1, style: TextStyles.numberSmall.copyWith(fontSize: 15), suffix: '°'),
        ]),
      );
}

class _SelectedInfo extends StatelessWidget {
  const _SelectedInfo({required this.lemna, required this.state, required this.onBlink});
  final LemnaFrame? lemna;
  final LemnasState state;
  final VoidCallback onBlink;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Ix.panelLow, borderRadius: BorderRadius.circular(18), border: Border.all(color: Ix.line)),
      child: Row(children: [
        _Bulb(lit: state.blinkedAt != null && DateTime.now().difference(state.blinkedAt!) < const Duration(seconds: 3)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(lemna == null ? 'No Lemna selected' : 'Lemna ${lemna!.lemnaId}', style: TextStyles.heading),
            Text('Firmware ${lemna?.versionNumber ?? '–'}', style: TextStyles.small),
          ]),
        ),
        IxButton(label: 'Blink LED', compact: true, kind: ButtonKind.soft, loading: state.blinking, onPressed: lemna == null ? null : onBlink),
      ]),
    );
  }
}

class _Bulb extends StatelessWidget {
  const _Bulb({required this.lit});
  final bool lit;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: Motion.slow,
        curve: Motion.ease,
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: lit ? Ix.amber.withValues(alpha: 0.2) : Ix.panelHi,
          boxShadow: lit ? [BoxShadow(color: Ix.amber.withValues(alpha: 0.45), blurRadius: 22)] : const [],
        ),
        child: Icon(lit ? Icons.lightbulb_rounded : Icons.lightbulb_outline_rounded, size: 19, color: lit ? Ix.amber : Ix.text3),
      );
}
