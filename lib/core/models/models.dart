/// Data shapes of the Ixora server. JSON keys follow the server exactly
/// (including its spellings such as `obHumdity` and `RecieveData`).
library;

double _d(Object? v) => (v as num?)?.toDouble() ?? 0;

class ClientModel {
  ClientModel({this.userId, this.username, this.firstName, this.lastName, this.userRole, this.token});

  final int? userId;
  final String? username;
  final String? firstName;
  final String? lastName;
  final int? userRole;
  final String? token;

  String get displayName {
    final full = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    return full.isEmpty ? (username ?? 'User') : full;
  }

  String get roleName => roleLabel(userRole ?? 0);

  factory ClientModel.fromJson(Map<String, dynamic> j) => ClientModel(
        userId: (j['userId'] as num?)?.toInt(),
        username: j['username'] as String?,
        firstName: j['firstName'] as String?,
        lastName: j['lastName'] as String?,
        userRole: (j['userRole'] as num?)?.toInt(),
        token: j['token'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'username': username,
        'firstName': firstName,
        'lastName': lastName,
        'userRole': userRole,
        'token': token,
      };
}

String roleLabel(int role) => switch (role) {
      1 => 'Admin',
      2 => 'Operator',
      3 => 'Owner',
      4 => 'Renter',
      _ => 'Member',
    };

/// Motor and valve set points (`Hardware/GetControl`, `PostControls`).
class DeviceControl {
  const DeviceControl({this.pwmMotor1 = 0, this.pwmMotor2 = 0, this.valve = 0});
  final int pwmMotor1;
  final int pwmMotor2;
  final int valve;

  factory DeviceControl.fromJson(Map<String, dynamic> j) => DeviceControl(
        pwmMotor1: (j['pwmMotor1'] as num?)?.toInt() ?? 0,
        pwmMotor2: (j['pwmMotor2'] as num?)?.toInt() ?? 0,
        valve: (j['valve'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {'pwmMotor1': pwmMotor1, 'pwmMotor2': pwmMotor2, 'valve': valve};

  DeviceControl copyWith({int? pwmMotor1, int? pwmMotor2, int? valve}) => DeviceControl(
      pwmMotor1: pwmMotor1 ?? this.pwmMotor1, pwmMotor2: pwmMotor2 ?? this.pwmMotor2, valve: valve ?? this.valve);

  @override
  bool operator ==(Object other) =>
      other is DeviceControl && other.pwmMotor1 == pwmMotor1 && other.pwmMotor2 == pwmMotor2 && other.valve == valve;

  @override
  int get hashCode => Object.hash(pwmMotor1, pwmMotor2, valve);
}

/// Readings of one Lemna module inside a live frame.
class LemnaFrame {
  LemnaFrame({required this.lemnaId, this.versionNumber, required this.values});
  final int lemnaId;
  final String? versionNumber;
  final Map<String, double> values;

  double v(String sensor) => values[sensor] ?? 0;

  factory LemnaFrame.fromJson(Map<String, dynamic> j) => LemnaFrame(
        lemnaId: (j['lemnaId'] as num?)?.toInt() ?? (j['id'] as num?)?.toInt() ?? 0,
        versionNumber: j['versionNumber'] as String?,
        values: {
          for (final e in (j['lemnaData'] as List? ?? const []))
            if (e is Map) '${e['sensorName']}': _d(e['value']),
        },
      );
}

/// One `RecieveData` message from the `/readsHub` SignalR hub.
class LiveFrame {
  LiveFrame({
    required this.ntc1,
    required this.ntc2,
    required this.ntc3,
    required this.ntc4,
    required this.boardHumidity,
    required this.boardTemp,
    required this.waterSwitch,
    this.ipAddress,
    this.versionNumber,
    this.timeStamp,
    required this.lemnas,
    required this.receivedAt,
  });

  final double ntc1, ntc2, ntc3, ntc4, boardHumidity, boardTemp;
  final bool waterSwitch;
  final String? ipAddress;
  final String? versionNumber;
  final String? timeStamp;
  final List<LemnaFrame> lemnas;
  final DateTime receivedAt;

  double get ntcAverage => (ntc1 + ntc2 + ntc3 + ntc4) / 4;

  LemnaFrame? lemna(int id) {
    for (final l in lemnas) {
      if (l.lemnaId == id) return l;
    }
    return null;
  }

  factory LiveFrame.fromJson(Map<String, dynamic> j, {DateTime? receivedAt}) => LiveFrame(
        ntc1: _d(j['ntC1']),
        ntc2: _d(j['ntC2']),
        ntc3: _d(j['ntC3']),
        ntc4: _d(j['ntC4']),
        boardHumidity: _d(j['obHumdity']),
        boardTemp: _d(j['obTemp']),
        waterSwitch: j['waterSwitch'] == true,
        ipAddress: j['ipAddress'] as String?,
        versionNumber: j['versionNumber'] as String?,
        timeStamp: j['timeStamp'] as String?,
        lemnas: [
          for (final l in (j['lemnas'] as List? ?? const []))
            if (l is Map) LemnaFrame.fromJson(Map<String, dynamic>.from(l)),
        ],
        receivedAt: receivedAt ?? DateTime.now(),
      );
}

class UserModel {
  const UserModel({
    required this.id,
    required this.userName,
    required this.role,
    required this.password,
    required this.firstName,
    required this.lastName,
  });

  final int id;
  final String userName;
  final int role;
  final String password;
  final String firstName;
  final String lastName;

  String get fullName => '$firstName $lastName'.trim();
  String get initials {
    final a = firstName.isNotEmpty ? firstName[0] : (userName.isNotEmpty ? userName[0] : '?');
    final b = lastName.isNotEmpty ? lastName[0] : '';
    return (a + b).toUpperCase();
  }

  bool matches(String q) {
    final s = q.toLowerCase().trim();
    return s.isEmpty ||
        userName.toLowerCase().contains(s) ||
        firstName.toLowerCase().contains(s) ||
        lastName.toLowerCase().contains(s);
  }

  factory UserModel.fromJson(Map<String, dynamic> m) => UserModel(
        id: (m['id'] as num?)?.toInt() ?? 0,
        userName: (m['username'] ?? m['userName'] ?? '') as String,
        role: (m['role'] as num?)?.toInt() ?? 0,
        password: (m['password'] ?? '') as String,
        firstName: (m['firstName'] ?? '') as String,
        lastName: (m['lastName'] ?? '') as String,
      );

  /// Body for `PostUser` / `PutUser`, as the server expects it.
  Map<String, dynamic> toJson() => {
        'id': id,
        'userName': userName,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
      };
}

/// Body of `Consumption/GetSensorValue`.
class GraphInfo {
  GraphInfo({
    required this.date1,
    required this.date2,
    required this.dateGroup,
    required this.groupBy,
    required this.sensorName,
    required this.lemnaId,
  });
  final DateTime date1;
  final DateTime date2;

  /// 1 minute, 2 hour, 3 day, 4 week, 5 month, 6 year.
  final int dateGroup;

  /// 1 min, 2 max, 3 average.
  final int groupBy;
  final String sensorName;
  final int lemnaId;

  Map<String, dynamic> toJson() => {
        'date1': date1.toIso8601String(),
        'date2': date2.toIso8601String(),
        'dateGroup': dateGroup,
        'sensorName': sensorName,
        'lemnaId': lemnaId,
        'groupBy': groupBy,
      };
}

class GraphPoint {
  const GraphPoint(this.date, this.value);
  final String date;
  final double value;
}

/// One series of a history answer.
class AnalysisSeries {
  AnalysisSeries({required this.graphName, required this.sensorName, required this.points});
  final String graphName;
  final String sensorName;
  final List<GraphPoint> points;

  factory AnalysisSeries.fromJson(Map<String, dynamic> j) => AnalysisSeries(
        graphName: (j['graphName'] ?? '') as String,
        sensorName: (j['sensorName'] ?? '') as String,
        points: [
          for (final p in (j['details'] as List? ?? const []))
            if (p is Map) GraphPoint('${p['date'] ?? ''}', _d(p['value'])),
        ],
      );
}
