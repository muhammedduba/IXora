import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/ixora_api.dart';
import '../../core/design/motion.dart';
import '../../core/design/tokens.dart';
import '../../core/di/di.dart';
import '../../core/export/excel_export.dart';
import '../../core/live/live_builder.dart';
import '../../core/live/live_feed.dart';
import '../../core/models/models.dart';
import '../../core/session/session.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/charts.dart';
import '../../core/widgets/firmware_gate.dart';
import '../../core/widgets/fluid_slider.dart';
import '../../core/widgets/overlays.dart';
import '../../core/widgets/page.dart';
import 'dashboard_cubit.dart';
import 'widgets/water_orb.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardCubit(sl<IxoraApi>())..load(),
      child: const FirmwareGate(child: _DashboardBody()),
    );
  }
}

String greeting(DateTime now) {
  final h = now.hour;
  if (h < 5) return 'Good night';
  if (h < 12) return 'Good morning';
  if (h < 18) return 'Good afternoon';
  return 'Good evening';
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  @override
  Widget build(BuildContext context) {
    final name = sl<Session>().client?.firstName ?? sl<Session>().client?.username ?? '';
    return LiveBuilder(builder: (context, recent, tick) {
      final latest = recent.isEmpty ? null : recent.last;
      if (latest != null && latest.waterSwitch) {
        // Water detected: the valve has to close.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) context.read<DashboardCubit>().closeValveForWater();
        });
      }
      List<double> pick(double Function(LiveFrame f) f) => [for (final r in recent) f(r)];
      final ntc = [
        ChartSeries('NTC1', Ix.coral, pick((f) => f.ntc1)),
        ChartSeries('NTC2', Ix.amber, pick((f) => f.ntc2)),
        ChartSeries('NTC3', Ix.teal, pick((f) => f.ntc3)),
        ChartSeries('NTC4', Ix.violet, pick((f) => f.ntc4)),
      ];
      final temp = [ChartSeries('Board', Ix.rose, pick((f) => f.boardTemp))];
      final hum = [ChartSeries('Board', Ix.sky, pick((f) => f.boardHumidity))];
      final compact = isCompact(context);
      final subtitle = latest == null
          ? 'Waiting for the Jungfrau board…'
          : 'Jungfrau ${latest.versionNumber ?? ''} · ${latest.ipAddress ?? ''} · ${latest.lemnas.length} Lemnas online';

      return PageScroll(children: [
        PageHeader(
          title: '${greeting(DateTime.now())}${name.isEmpty ? '' : ', $name'}',
          subtitle: subtitle,
          actions: [
            IxButton(
              label: 'Export Excel',
              icon: Icons.file_download_outlined,
              kind: ButtonKind.soft,
              onPressed: () => _export(context),
            ),
          ],
        ),
        AdaptiveGrid(minItemWidth: compact ? 150 : 210, spacing: compact ? 12 : 16, children: [
          _Stat(label: 'Board temperature', value: latest?.boardTemp, unit: '°C', icon: Icons.device_thermostat_rounded, color: Ix.rose),
          _Stat(label: 'Board humidity', value: latest?.boardHumidity, unit: '%', icon: Icons.water_drop_outlined, color: Ix.sky),
          _Stat(label: 'NTC average', value: latest?.ntcAverage, unit: '°C', icon: Icons.thermostat_rounded, color: Ix.coral),
          _Stat(
            label: 'Lemnas online',
            value: latest?.lemnas.length.toDouble(),
            decimals: 0,
            icon: Icons.eco_rounded,
            color: Ix.leaf,
          ),
        ]),
        const Gap(),
        if (compact) ...[
          _ControlPanel(water: latest?.waterSwitch ?? false),
          const Gap(),
          LiveChartPanel(title: 'NTC probes', unit: '°C', series: ntc, tick: tick, icon: Icons.thermostat_rounded, height: 180),
        ] else
          SizedBox(
            height: 392,
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(flex: 5, child: _ControlPanel(water: latest?.waterSwitch ?? false, height: 392)),
              const SizedBox(width: 16),
              Expanded(
                flex: 7,
                child: LiveChartPanel(
                  title: 'NTC probes',
                  unit: '°C',
                  series: ntc,
                  tick: tick,
                  icon: Icons.thermostat_rounded,
                  panelHeight: 392,
                ),
              ),
            ]),
          ),
        const Gap(),
        AdaptiveGrid(minItemWidth: 280, maxColumns: 3, children: [
          LiveChartPanel(title: 'Jungfrau temperature', unit: '°C', series: temp, tick: tick, icon: Icons.device_thermostat_rounded, height: 130),
          Panel(
            title: 'Water switch',
            subtitle: 'Jungfrau input',
            icon: Icons.water_rounded,
            accent: Ix.teal,
            child: SizedBox(
              height: 162,
              child: Center(child: WaterOrb(on: latest?.waterSwitch ?? false, hasData: latest != null, size: 104)),
            ),
          ),
          LiveChartPanel(title: 'Jungfrau humidity', unit: '%', series: hum, tick: tick, icon: Icons.water_drop_outlined, height: 130),
        ]),
      ]);
    });
  }

  Future<void> _export(BuildContext context) async {
    final frames = sl<LiveHub>().session;
    if (frames.isEmpty) {
      showToast(context, 'No readings yet to export', error: true);
      return;
    }
    await deliverFile(jungfrauWorkbook(frames), 'Jungfrau excel.xlsx');
    if (context.mounted) showToast(context, '${frames.length} Jungfrau readings exported', icon: Icons.file_download_done_rounded);
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.unit, required this.icon, required this.color, this.decimals = 1});
  final String label;
  final double? value;
  final String? unit;
  final IconData icon;
  final Color color;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: TextStyles.small, maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
        const SizedBox(height: 12),
        SoftSwitcher(
          alignment: Alignment.centerLeft,
          child: value == null
              ? const SizedBox(key: ValueKey('n'), height: 29, child: Align(alignment: Alignment.centerLeft, child: LoadingDots(size: 5)))
              : AnimatedNumber(key: const ValueKey('v'), value: value!, decimals: decimals, suffix: unit == null ? null : ' $unit'),
        ),
      ]),
    );
  }
}

class _ControlPanel extends StatelessWidget {
  const _ControlPanel({required this.water, this.height});
  final bool water;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DashboardCubit, DashboardState>(
      listenWhen: (a, b) => a.savedAt != b.savedAt || (b.saveError != null && a.saveError != b.saveError),
      listener: (context, s) {
        if (s.saveError != null) {
          showToast(context, s.saveError!, error: true);
        } else {
          showToast(context, 'Sent to the Jungfrau board');
        }
      },
      builder: (context, s) {
        final cubit = context.read<DashboardCubit>();
        Widget body;
        if (s.loading) {
          body = const Center(key: ValueKey('l'), child: LoadingDots());
        } else if (s.error != null) {
          body = ErrorState(key: const ValueKey('e'), message: s.error!, offline: s.offline, onRetry: cubit.load);
        } else {
          body = Column(key: const ValueKey('c'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FluidSlider(label: 'PWM motor 1', icon: Icons.cyclone_rounded, value: s.draft.pwmMotor1.toDouble(), onChanged: cubit.setMotor1),
            const SizedBox(height: 22),
            FluidSlider(
              label: 'PWM motor 2',
              icon: Icons.cyclone_rounded,
              color: Ix.amber,
              value: s.draft.pwmMotor2.toDouble(),
              onChanged: cubit.setMotor2,
            ),
            const SizedBox(height: 22),
            FluidSlider(
              label: 'Valve',
              icon: Icons.plumbing_rounded,
              color: Ix.teal,
              value: water ? 0 : s.draft.valve.toDouble(),
              enabled: !water,
              disabledNote: 'Water detected — the valve stays closed.',
              onChanged: cubit.setValve,
            ),
            if (height != null) const Spacer() else const SizedBox(height: 24),
            Row(children: [
              Expanded(
                child: SoftSwitcher(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    s.changed ? 'Unsaved changes' : 'In sync with the board',
                    key: ValueKey(s.changed),
                    style: TextStyles.small.copyWith(color: s.changed ? Ix.amber : Ix.text3),
                  ),
                ),
              ),
              IxButton(label: 'Save', icon: Icons.check_rounded, loading: s.saving, onPressed: s.changed ? cubit.save : null),
            ]),
          ]);
        }
        return Panel(
          title: 'Control',
          subtitle: 'Motors and valve',
          icon: Icons.tune_rounded,
          height: height,
          child: SoftSwitcher(child: body),
        );
      },
    );
  }
}
