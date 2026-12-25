import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_client.dart';
import '../../core/api/ixora_api.dart';
import '../../core/models/models.dart';

enum Source { jungfrau, lemna }

/// What can be charted, with the server's sensor key and unit.
enum Sensor {
  ntc('NTC probes', 'ntc', '°C', Source.jungfrau),
  boardHumidity('Humidity', 'obHumdity', '%', Source.jungfrau),
  boardTemp('Temperature', 'obTemp', '°C', Source.jungfrau),
  lemnaTemp('Temperature', 'LemnaTemp', '°C', Source.lemna),
  lemnaHumidity('Humidity', 'LemnaHumdity', '%', Source.lemna),
  pressure('Pressure', 'Pressure', 'Pa', Source.lemna),
  accelerometer('Accelerometer', 'accelerometer', 'm/s²', Source.lemna),
  gyrometer('Gyrometer', 'gyrometer', 'deg/s', Source.lemna),
  pyr('Pitch · Yaw · Roll', 'PYR', 'deg', Source.lemna),
  light('Light', 'light', 'lux', Source.lemna);

  const Sensor(this.label, this.key, this.unit, this.source);
  final String label;
  final String key;
  final String unit;
  final Source source;
}

enum TimeStep {
  minute('Minute', 1),
  hour('Hour', 2),
  day('Day', 3),
  week('Week', 4),
  month('Month', 5),
  year('Year', 6);

  const TimeStep(this.label, this.id);
  final String label;
  final int id;
}

enum Aggregate {
  min('Min', 1),
  max('Max', 2),
  avg('Avg', 3);

  const Aggregate(this.label, this.id);
  final String label;
  final int id;
}

enum QuickRange {
  hour('Last hour'),
  day('24 hours'),
  week('7 days'),
  month('30 days'),
  custom('Custom');

  const QuickRange(this.label);
  final String label;
}

/// Same rule as before: the longer the range, the coarser the steps on offer.
List<TimeStep> intervalsFor(DateTime from, DateTime to) {
  final d = to.difference(from);
  if (d.inMinutes <= 100) return TimeStep.values;
  if (d.inHours <= 100) return TimeStep.values.sublist(1);
  if (d.inDays < 100) return TimeStep.values.sublist(2);
  if (d.inDays < 700) return TimeStep.values.sublist(3);
  if (d.inDays < 2940) return TimeStep.values.sublist(4);
  return const [TimeStep.year];
}

class AnalysisState {
  const AnalysisState({
    required this.source,
    required this.sensor,
    this.lemnaId,
    this.lemnaIds = const [],
    required this.from,
    required this.to,
    required this.range,
    required this.interval,
    this.aggregate = Aggregate.avg,
    this.loadingLemnas = true,
    this.running = false,
    this.result,
    this.error,
    this.ranQuery,
  });

  final Source source;
  final Sensor sensor;
  final int? lemnaId;
  final List<int> lemnaIds;
  final DateTime from;
  final DateTime to;
  final QuickRange range;
  final TimeStep interval;
  final Aggregate aggregate;
  final bool loadingLemnas;
  final bool running;
  final List<AnalysisSeries>? result;
  final String? error;
  final AnalysisState? ranQuery;

  List<TimeStep> get intervals => intervalsFor(from, to);
  bool get ready => to.isAfter(from) && (source == Source.jungfrau || lemnaId != null);

  AnalysisState copyWith({
    Source? source,
    Sensor? sensor,
    int? lemnaId,
    List<int>? lemnaIds,
    DateTime? from,
    DateTime? to,
    QuickRange? range,
    TimeStep? interval,
    Aggregate? aggregate,
    bool? loadingLemnas,
    bool? running,
    List<AnalysisSeries>? result,
    String? error,
    AnalysisState? ranQuery,
    bool clearError = false,
  }) =>
      AnalysisState(
        source: source ?? this.source,
        sensor: sensor ?? this.sensor,
        lemnaId: lemnaId ?? this.lemnaId,
        lemnaIds: lemnaIds ?? this.lemnaIds,
        from: from ?? this.from,
        to: to ?? this.to,
        range: range ?? this.range,
        interval: interval ?? this.interval,
        aggregate: aggregate ?? this.aggregate,
        loadingLemnas: loadingLemnas ?? this.loadingLemnas,
        running: running ?? this.running,
        result: result ?? this.result,
        error: clearError ? null : error ?? this.error,
        ranQuery: ranQuery ?? this.ranQuery,
      );
}

class AnalysisCubit extends Cubit<AnalysisState> {
  AnalysisCubit(this._api, {DateTime? now})
      : super(_initial(now ?? DateTime.now()));

  final IxoraApi _api;

  static AnalysisState _initial(DateTime now) {
    final to = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    return AnalysisState(
      source: Source.jungfrau,
      sensor: Sensor.ntc,
      from: to.subtract(const Duration(hours: 24)),
      to: to,
      range: QuickRange.day,
      interval: TimeStep.hour,
    );
  }

  Future<void> loadLemnas() async {
    try {
      final ids = await _api.lemnaIds();
      emit(state.copyWith(lemnaIds: ids, loadingLemnas: false, lemnaId: ids.isEmpty ? null : (state.lemnaId ?? ids.first)));
    } on ApiException catch (e) {
      emit(state.copyWith(loadingLemnas: false, error: e.message));
    }
  }

  void setSource(Source s) {
    if (s == state.source) return;
    final sensor = Sensor.values.firstWhere((x) => x.source == s);
    emit(state.copyWith(source: s, sensor: sensor, clearError: true));
  }

  void setSensor(Sensor s) => emit(state.copyWith(sensor: s, clearError: true));
  void setLemna(int id) => emit(state.copyWith(lemnaId: id, clearError: true));
  void setAggregate(Aggregate a) => emit(state.copyWith(aggregate: a, clearError: true));
  void setInterval(TimeStep i) => emit(state.copyWith(interval: i, clearError: true));

  void setRange(QuickRange r, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final to = DateTime(n.year, n.month, n.day, n.hour, n.minute);
    final from = switch (r) {
      QuickRange.hour => to.subtract(const Duration(hours: 1)),
      QuickRange.day => to.subtract(const Duration(hours: 24)),
      QuickRange.week => to.subtract(const Duration(days: 7)),
      QuickRange.month => to.subtract(const Duration(days: 30)),
      QuickRange.custom => state.from,
    };
    _setDates(from, r == QuickRange.custom ? state.to : to, r);
  }

  void setFrom(DateTime d) => _setDates(d, state.to, QuickRange.custom);
  void setTo(DateTime d) => _setDates(state.from, d, QuickRange.custom);

  void _setDates(DateTime from, DateTime to, QuickRange r) {
    final allowed = intervalsFor(from, to);
    var interval = state.interval;
    if (!allowed.contains(interval)) {
      // Keep a sensible number of points: prefer the finest step that fits.
      interval = allowed.length > 1 ? allowed[allowed.length > 2 ? 1 : 0] : allowed.first;
      if (allowed.contains(TimeStep.hour) && to.difference(from).inHours <= 48) interval = TimeStep.hour;
    }
    emit(state.copyWith(from: from, to: to, range: r, interval: interval, clearError: true));
  }

  Future<void> run() async {
    if (!state.ready) return;
    emit(state.copyWith(running: true, clearError: true));
    try {
      final r = await _api.sensorHistory(GraphInfo(
        date1: state.from,
        date2: state.to,
        dateGroup: state.interval.id,
        groupBy: state.aggregate.id,
        sensorName: state.sensor.key,
        lemnaId: state.source == Source.lemna ? (state.lemnaId ?? 0) : 0,
      ));
      emit(state.copyWith(running: false, result: r, ranQuery: state));
    } on ApiException catch (e) {
      emit(state.copyWith(running: false, error: e.message));
    }
  }
}
