import 'dart:math' as math;

/// Simulated Hexabitz hardware: one Jungfrau board (4 NTC probes, on-board
/// temperature and humidity, a water switch) and a few Lemna modules
/// (environment, IMU and light sensors).
///
/// Every value is a smooth function of time plus a little deterministic
/// noise, so the same moment always gives the same reading. That keeps the
/// live feed calm and the history requests repeatable.
class IxoraSimulator {
  IxoraSimulator({DateTime Function()? clock, List<int>? lemnaIds})
      : _clock = clock ?? DateTime.now,
        lemnaIds = lemnaIds ?? [1, 2, 3, 4];

  final DateTime Function() _clock;
  final List<int> lemnaIds;

  // ---- device state the app can change ----
  int pwmMotor1 = 35;
  int pwmMotor2 = 60;
  int valve = 40;
  String ipAddress = '192.168.1.100';
  String jungfrauVersion = '3.2.0';
  final Map<int, String> lemnaVersions = {};
  DateTime? _updatingUntil;
  DateTime? _resetUntil;
  final Map<int, DateTime> _ledUntil = {};
  Duration clockOffset = Duration.zero;

  DateTime get now => _clock();

  bool get isUpdatingFirmware {
    final until = _updatingUntil;
    if (until == null) return false;
    if (now.isAfter(until)) {
      _updatingUntil = null;
      for (final id in lemnaIds) {
        lemnaVersions[id] = _bump(versionOf(id));
      }
      return false;
    }
    return true;
  }

  String versionOf(int lemnaId) => lemnaVersions[lemnaId] ??= '2.4.${lemnaId % 3}';

  String _bump(String v) {
    final parts = v.split('.').map(int.parse).toList();
    parts[2] += 1;
    return parts.join('.');
  }

  void startFirmwareUpdate({Duration duration = const Duration(seconds: 25)}) {
    _updatingUntil = now.add(duration);
  }

  void resetLemnas({Duration duration = const Duration(seconds: 4)}) {
    _resetUntil = now.add(duration);
  }

  bool lightLed(int lemnaId) {
    if (!lemnaIds.contains(lemnaId)) return false;
    _ledUntil[lemnaId] = now.add(const Duration(seconds: 3));
    return true;
  }

  bool isLedOn(int lemnaId) {
    final until = _ledUntil[lemnaId];
    return until != null && now.isBefore(until);
  }

  /// Lemnas that are online right now (none while they reboot or update).
  List<int> get onlineLemnas {
    if (isUpdatingFirmware) return const [];
    final r = _resetUntil;
    if (r != null && now.isBefore(r)) return const [];
    return lemnaIds;
  }

  // ---- signal shapes ----
  static double _hash(int a, int b) {
    var h = a * 374761393 + b * 668265263;
    h = (h ^ (h >> 13)) * 1274126177;
    h = h ^ (h >> 16);
    return (h & 0xffff) / 0xffff; // 0..1
  }

  /// Smooth noise: interpolated hash at a few time scales.
  static double _noise(double t, int seed) {
    double octave(double scale, int s) {
      final x = t / scale;
      final i = x.floor();
      final f = x - i;
      final u = f * f * (3 - 2 * f);
      final a = _hash(i, s), b = _hash(i + 1, s);
      return (a + (b - a) * u) * 2 - 1; // -1..1
    }

    return octave(40, seed) * 0.6 + octave(9, seed + 7) * 0.3 + octave(2.5, seed + 13) * 0.1;
  }

  static double _day(DateTime t) {
    final h = t.hour + t.minute / 60 + t.second / 3600;
    return math.sin((h - 9) / 24 * 2 * math.pi); // peak mid-afternoon
  }

  double _s(DateTime t) => t.millisecondsSinceEpoch / 1000.0;

  double ntc(int i, DateTime t) {
    final base = [24.2, 26.8, 29.5, 31.0][i - 1];
    final motor = i >= 3 ? (i == 3 ? pwmMotor1 : pwmMotor2) / 100 * 3.2 : 0.0;
    return base + _day(t) * 1.6 + _noise(_s(t), 10 + i) * 0.9 + motor;
  }

  double boardTemp(DateTime t) => 27.4 + _day(t) * 1.2 + _noise(_s(t), 21) * 0.6;

  double boardHumidity(DateTime t) =>
      (48 - _day(t) * 6 + _noise(_s(t), 22) * 3 + valve / 100 * 4).clamp(5, 99).toDouble();

  bool waterSwitch(DateTime t) {
    // On for about 12 s in every 50 s.
    final phase = (_s(t) % 50);
    return phase > 36 && phase < 48;
  }

  Map<String, double> lemnaSensors(int id, DateTime t) {
    final s = _s(t);
    final k = id * 31;
    double n(int seed) => _noise(s, k + seed);
    final pitch = 6 * math.sin(s / 7 + id) + n(1) * 2;
    final roll = 9 * math.sin(s / 11 + id * 2) + n(2) * 2;
    final yaw = (s * 3 + id * 40) % 360 - 180;
    final rad = math.pi / 180;
    final light = (380 + _day(t) * 260 + n(3) * 40).clamp(0, 2000).toDouble();
    return {
      'LemnaTemp': 25.1 + id * 0.35 + _day(t) * 1.1 + n(4) * 0.5,
      'Pressure': 101325 + n(5) * 180 + id * 12,
      'LemnaHumdity': (52 + id - _day(t) * 5 + n(6) * 3).clamp(5, 99).toDouble(),
      'Accx': 9.81 * math.sin(roll * rad) + n(7) * 0.05,
      'Accy': -9.81 * math.sin(pitch * rad) + n(8) * 0.05,
      'Accz': 9.81 * math.cos(pitch * rad) * math.cos(roll * rad) + n(9) * 0.05,
      'Gryx': 6 / 7 * math.cos(s / 7 + id) * 6 + n(10) * 0.8,
      'Gryy': 9 / 11 * math.cos(s / 11 + id * 2) * 6 + n(11) * 0.8,
      'Gryz': 3 + n(12) * 0.6,
      'pitch': pitch,
      'Yaw': yaw,
      'Roll': roll,
      'LightRed': light * (0.36 + n(13) * 0.02),
      'LightBlue': light * (0.27 + n(14) * 0.02),
      'LightGreen': light * (0.41 + n(15) * 0.02),
    };
  }

  static double _r(double v, [int digits = 2]) {
    final p = math.pow(10, digits);
    return (v * p).roundToDouble() / p;
  }

  /// One frame of the `RecieveData` hub message, in the same shape as the
  /// real server's `DashboardModel` / `LemnasModel`.
  Map<String, Object?> frame([DateTime? at]) {
    final t = at ?? now;
    final water = waterSwitch(t);
    return {
      'id': t.millisecondsSinceEpoch ~/ 1000,
      'ntC1': _r(ntc(1, t)),
      'ntC2': _r(ntc(2, t)),
      'ntC3': _r(ntc(3, t)),
      'ntC4': _r(ntc(4, t)),
      'obHumdity': _r(boardHumidity(t)),
      'obTemp': _r(boardTemp(t)),
      'waterSwitch': water,
      'ipAddress': ipAddress,
      'versionNumber': jungfrauVersion,
      'timeStamp': t.add(clockOffset).toIso8601String(),
      'lemnas': [
        for (final id in onlineLemnas)
          {
            'id': id,
            'lemnaId': id,
            'versionNumber': versionOf(id),
            'lemnaData': [
              for (final e in lemnaSensors(id, t).entries)
                {'sensorName': e.key, 'value': _r(e.value, e.key == 'Pressure' ? 1 : 3)},
            ],
          },
      ],
    };
  }

  // ---- history (Consumption/GetSensorValue) ----

  static const _groupNames = {
    'ntc': ('NTC', ['NTC1', 'NTC2', 'NTC3', 'NTC4']),
    'obHumdity': ('Jungfrau Humidity', ['Humidity']),
    'obTemp': ('Jungfrau Temperature', ['Temperature']),
    'LemnaTemp': ('Lemna Temperature', ['Temperature']),
    'LemnaHumdity': ('Lemna Humidity', ['Humidity']),
    'Pressure': ('Lemna Pressure', ['Pressure']),
    'accelerometer': ('Accelerometer', ['X', 'Y', 'Z']),
    'gyrometer': ('Gyrometer', ['X', 'Y', 'Z']),
    'PYR': ('Pitch, Yaw & Roll', ['Pitch', 'Yaw', 'Roll']),
    'light': ('Light Sensor', ['Red', 'Blue', 'Green']),
  };

  static bool knowsSensor(String name) => _groupNames.containsKey(name);

  double _historyValue(String sensor, int series, int lemnaId, DateTime t) {
    switch (sensor) {
      case 'ntc':
        return ntc(series + 1, t);
      case 'obHumdity':
        return boardHumidity(t);
      case 'obTemp':
        return boardTemp(t);
    }
    final m = lemnaSensors(lemnaId == 0 ? 1 : lemnaId, t);
    switch (sensor) {
      case 'LemnaTemp':
        return m['LemnaTemp']!;
      case 'LemnaHumdity':
        return m['LemnaHumdity']!;
      case 'Pressure':
        return m['Pressure']!;
      case 'accelerometer':
        return [m['Accx']!, m['Accy']!, m['Accz']!][series];
      case 'gyrometer':
        return [m['Gryx']!, m['Gryy']!, m['Gryz']!][series];
      case 'PYR':
        return [m['pitch']!, m['Yaw']!, m['Roll']!][series];
      case 'light':
        return [m['LightRed']!, m['LightBlue']!, m['LightGreen']!][series];
    }
    return 0;
  }

  static DateTime _floor(DateTime t, int group) {
    switch (group) {
      case 1:
        return DateTime(t.year, t.month, t.day, t.hour, t.minute);
      case 2:
        return DateTime(t.year, t.month, t.day, t.hour);
      case 3:
        return DateTime(t.year, t.month, t.day);
      case 4:
        final d = DateTime(t.year, t.month, t.day);
        return d.subtract(Duration(days: d.weekday - 1));
      case 5:
        return DateTime(t.year, t.month);
      default:
        return DateTime(t.year);
    }
  }

  static DateTime _next(DateTime t, int group) {
    switch (group) {
      case 1:
        return t.add(const Duration(minutes: 1));
      case 2:
        return t.add(const Duration(hours: 1));
      case 3:
        return DateTime(t.year, t.month, t.day + 1);
      case 4:
        return DateTime(t.year, t.month, t.day + 7);
      case 5:
        return DateTime(t.year, t.month + 1);
      default:
        return DateTime(t.year + 1);
    }
  }

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static String _two(int v) => v.toString().padLeft(2, '0');

  static String _label(DateTime t, int group) {
    final md = '${t.day} ${_months[t.month - 1]}';
    switch (group) {
      case 1:
        return '${_two(t.hour)}:${_two(t.minute)}';
      case 2:
        return '$md ${_two(t.hour)}:00';
      case 3:
      case 4:
        return md;
      case 5:
        return '${_months[t.month - 1]} ${t.year}';
      default:
        return '${t.year}';
    }
  }

  /// Answer for `POST Consumption/GetSensorValue`.
  List<Map<String, Object?>> history({
    required DateTime from,
    required DateTime to,
    required int dateGroup,
    required int groupBy,
    required String sensorName,
    required int lemnaId,
    int maxBuckets = 240,
  }) {
    final spec = _groupNames[sensorName]!;
    final buckets = <DateTime>[];
    var cursor = _floor(from, dateGroup);
    while (!cursor.isAfter(to) && buckets.length < maxBuckets) {
      buckets.add(cursor);
      cursor = _next(cursor, dateGroup);
    }
    return [
      for (var s = 0; s < spec.$2.length; s++)
        {
          'graphName': spec.$1,
          'sensorName': spec.$2[s],
          'details': [
            for (final b in buckets)
              {
                'date': _label(b, dateGroup),
                'value': _r(_aggregate(sensorName, s, lemnaId, b, _next(b, dateGroup), groupBy)),
              },
          ],
        },
    ];
  }

  double _aggregate(String sensor, int series, int lemnaId, DateTime a, DateTime b, int groupBy) {
    // Sample the bucket at 12 points.
    final span = b.difference(a).inSeconds;
    final values = [
      for (var i = 0; i < 12; i++)
        _historyValue(sensor, series, lemnaId, a.add(Duration(seconds: (span * (i + 0.5) / 12).round()))),
    ];
    switch (groupBy) {
      case 1:
        return values.reduce(math.min);
      case 2:
        return values.reduce(math.max);
      default:
        return values.reduce((x, y) => x + y) / values.length;
    }
  }
}
