import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/ixora_api.dart';
import '../../core/design/motion.dart';
import '../../core/design/tokens.dart';
import '../../core/di/di.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/charts.dart';
import '../../core/widgets/page.dart';
import 'analysis_cubit.dart';

class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key, this.cubit});
  final AnalysisCubit? cubit;

  /// Lets screenshot tests drive the page.
  @visibleForTesting
  static AnalysisCubit? testCubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => (cubit ?? testCubit ?? AnalysisCubit(sl<IxoraApi>()))..loadLemnas(),
      child: const _AnalysisBody(),
    );
  }
}

final _dateFmt = DateFormat('d MMM yyyy · HH:mm');

class _AnalysisBody extends StatelessWidget {
  const _AnalysisBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnalysisCubit, AnalysisState>(builder: (context, s) {
      final compact = isCompact(context);
      final query = _QueryPanel(s: s);
      final result = _ResultPanel(s: s);
      return PageScroll(children: [
        const PageHeader(title: 'Analysis', subtitle: 'Look back over any stretch of time, sensor by sensor.'),
        if (compact || MediaQuery.sizeOf(context).width < 1180) ...[
          query,
          const Gap(),
          result,
        ] else
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 390, child: query),
            const SizedBox(width: 16),
            Expanded(child: result),
          ]),
      ]);
    });
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(bottom: 10, top: 4), child: Text(text.toUpperCase(), style: TextStyles.label));
}

class _QueryPanel extends StatelessWidget {
  const _QueryPanel({required this.s});
  final AnalysisState s;

  @override
  Widget build(BuildContext context) {
    final c = context.read<AnalysisCubit>();
    final sensors = Sensor.values.where((x) => x.source == s.source).toList();
    return Panel(
      title: 'What to look at',
      icon: Icons.manage_search_rounded,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const _Label('Source'),
        Segmented<Source>(
          options: Source.values,
          value: s.source,
          labels: (x) => x == Source.jungfrau ? 'Jungfrau board' : 'Lemna module',
          onChanged: c.setSource,
        ),
        AnimatedSize(
          duration: Motion.base,
          curve: Motion.ease,
          child: s.source == Source.lemna
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const SizedBox(height: 16),
                  const _Label('Lemna'),
                  if (s.loadingLemnas)
                    const Align(alignment: Alignment.centerLeft, child: LoadingDots())
                  else if (s.lemnaIds.isEmpty)
                    Text('No Lemna has reported yet.', style: TextStyles.bodySoft)
                  else
                    ChoicePills<int>(
                      options: s.lemnaIds,
                      value: s.lemnaId,
                      labels: (id) => 'Lemna $id',
                      accent: Ix.leaf,
                      onChanged: c.setLemna,
                    ),
                ])
              : const SizedBox(width: double.infinity),
        ),
        const SizedBox(height: 16),
        const _Label('Sensor'),
        SoftSwitcher(
          child: ChoicePills<Sensor>(
            key: ValueKey(s.source),
            options: sensors,
            value: s.sensor,
            labels: (x) => x.label,
            onChanged: c.setSensor,
          ),
        ),
        const SizedBox(height: 16),
        const _Label('Period'),
        ChoicePills<QuickRange>(options: QuickRange.values, value: s.range, labels: (r) => r.label, onChanged: (r) => c.setRange(r)),
        AnimatedSize(
          duration: Motion.base,
          curve: Motion.ease,
          child: s.range == QuickRange.custom
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(children: [
                    Expanded(child: _DateBox(label: 'From', value: s.from, onPick: c.setFrom)),
                    const SizedBox(width: 10),
                    Expanded(child: _DateBox(label: 'To', value: s.to, onPick: c.setTo)),
                  ]),
                )
              : Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text('${_dateFmt.format(s.from)}  →  ${_dateFmt.format(s.to)}', style: TextStyles.small),
                ),
        ),
        const SizedBox(height: 16),
        const _Label('Step'),
        ChoicePills<TimeStep>(
          options: TimeStep.values,
          value: s.interval,
          labels: (i) => i.label,
          enabled: (i) => s.intervals.contains(i),
          onChanged: c.setInterval,
        ),
        const SizedBox(height: 16),
        const _Label('Value per step'),
        Segmented<Aggregate>(options: Aggregate.values, value: s.aggregate, labels: (a) => a.label, onChanged: c.setAggregate),
        const SizedBox(height: 22),
        IxButton(
          label: 'View data',
          icon: Icons.auto_graph_rounded,
          expand: true,
          loading: s.running,
          onPressed: s.ready ? c.run : null,
        ),
      ]),
    );
  }
}

class _DateBox extends StatelessWidget {
  const _DateBox({required this.label, required this.value, required this.onPick});
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: 0.98,
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2018),
          lastDate: DateTime.now().add(const Duration(days: 1)),
        );
        if (d == null || !context.mounted) return;
        final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(value));
        onPick(DateTime(d.year, d.month, d.day, t?.hour ?? value.hour, t?.minute ?? value.minute));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(color: Ix.panelLow, borderRadius: BorderRadius.circular(14), border: Border.all(color: Ix.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.toUpperCase(), style: TextStyles.label.copyWith(fontSize: 10)),
          const SizedBox(height: 3),
          Text(DateFormat('d MMM, HH:mm').format(value), style: TextStyles.numberSmall),
        ]),
      ),
    );
  }
}

class _ResultPanel extends StatefulWidget {
  const _ResultPanel({required this.s});
  final AnalysisState s;

  @override
  State<_ResultPanel> createState() => _ResultPanelState();
}

class _ResultPanelState extends State<_ResultPanel> {
  final _chart = GlobalKey<HistoryChartState>();
  HistoryStyle _style = HistoryStyle.line;

  static const _palette = [Ix.coral, Ix.teal, Ix.amber, Ix.violet];

  List<Color> _colors(Sensor sensor, int n) {
    if (sensor == Sensor.light) return const [Ix.lightRed, Ix.lightBlue, Ix.lightGreen];
    return [for (var i = 0; i < n; i++) _palette[i % _palette.length]];
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final q = s.ranQuery;
    final result = s.result;
    Widget body;
    if (s.error != null && result == null) {
      body = ErrorState(key: const ValueKey('e'), message: s.error!, onRetry: context.read<AnalysisCubit>().run);
    } else if (result == null) {
      body = _Empty(key: const ValueKey('empty'), running: s.running);
    } else if (result.isEmpty || result.first.points.isEmpty) {
      body = Padding(
        key: const ValueKey('none'),
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Center(child: Text('No readings in that period.', style: TextStyles.bodySoft)),
      );
    } else {
      final colors = _colors(q!.sensor, result.length);
      final series = [for (var i = 0; i < result.length; i++) ChartSeries(result[i].sensorName, colors[i], [for (final p in result[i].points) p.value])];
      body = Column(key: ValueKey(result), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: ChartLegend(series: [for (final x in series) ChartSeries(x.name, x.color, const [])])),
          SizedBox(width: 168, child: Segmented<HistoryStyle>(
            height: 34,
            options: HistoryStyle.values,
            value: _style,
            labels: (x) => x == HistoryStyle.line ? 'Line' : 'Bars',
            onChanged: (x) => setState(() => _style = x),
          )),
        ]),
        const SizedBox(height: 14),
        HistoryChart(
          key: _chart,
          labels: [for (final p in result.first.points) p.date],
          series: series,
          unit: q.sensor.unit,
          style: _style,
          height: isCompact(context) ? 260 : 340,
        ),
        const SizedBox(height: 16),
        _Summary(series: series, unit: q.sensor.unit),
      ]);
    }

    return Panel(
      title: result != null && result.isNotEmpty ? result.first.graphName : 'Result',
      subtitle: q == null
          ? 'Nothing yet'
          : '${q.aggregate.label} per ${q.interval.label.toLowerCase()} · ${q.sensor.unit}${q.source == Source.lemna ? ' · Lemna ${q.lemnaId}' : ''}',
      icon: Icons.insights_rounded,
      accent: Ix.amber,
      trailing: result != null && result.isNotEmpty
          ? Row(mainAxisSize: MainAxisSize.min, children: [
              IxIconButton(icon: Icons.zoom_in_rounded, tooltip: 'Zoom in', size: 34, onPressed: () => _chart.currentState?.zoomIn()),
              const SizedBox(width: 6),
              IxIconButton(icon: Icons.zoom_out_rounded, tooltip: 'Zoom out', size: 34, onPressed: () => _chart.currentState?.zoomOut()),
              const SizedBox(width: 6),
              IxIconButton(icon: Icons.fit_screen_rounded, tooltip: 'Show all', size: 34, onPressed: () => _chart.currentState?.reset()),
            ])
          : null,
      child: Stack(children: [
        SoftSwitcher(duration: Motion.slow, child: body),
        if (s.running && result != null)
          Positioned.fill(
            child: ColoredBox(color: Ix.panel.withValues(alpha: 0.55), child: const Center(child: LoadingDots())),
          ),
      ]),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({super.key, required this.running});
  final bool running;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        SizedBox(width: 160, height: 70, child: CustomPaint(painter: _GhostLine())),
        const SizedBox(height: 18),
        if (running) const LoadingDots() else Text('Pick a sensor and a period, then View data.', style: TextStyles.bodySoft, textAlign: TextAlign.center),
      ]),
    );
  }
}

class _GhostLine extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(0, size.height * 0.7);
    for (var x = 0.0; x <= size.width; x += 4) {
      path.lineTo(x, size.height * (0.55 - 0.3 * math.sin(x / size.width * math.pi * 2.2)));
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(colors: [Ix.coral.withValues(alpha: 0), Ix.coral.withValues(alpha: 0.6), Ix.amber.withValues(alpha: 0)])
            .createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Summary extends StatelessWidget {
  const _Summary({required this.series, required this.unit});
  final List<ChartSeries> series;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 10, runSpacing: 10, children: [
      for (final s in series)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: Ix.panelLow, borderRadius: BorderRadius.circular(14), border: Border.all(color: Ix.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: s.color, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 8),
            Text(s.name, style: TextStyles.small.copyWith(color: Ix.text)),
            const SizedBox(width: 14),
            for (final (k, v) in [
              ('min', s.values.reduce(math.min)),
              ('avg', s.values.reduce((a, b) => a + b) / s.values.length),
              ('max', s.values.reduce(math.max)),
            ]) ...[
              Text(k, style: TextStyles.small.copyWith(fontSize: 11, color: Ix.text3)),
              const SizedBox(width: 4),
              Text(v.abs() >= 1000 ? v.toStringAsFixed(0) : v.toStringAsFixed(2), style: TextStyles.numberSmall.copyWith(fontSize: 12.5)),
              const SizedBox(width: 12),
            ],
          ]),
        ),
    ]);
  }
}
