import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'simulator.dart';

/// A demo user of the mock server. The JSON keys match what the app reads
/// from `Account/GetUsers` and `Account/Login`.
class MockUser {
  MockUser(this.id, this.username, this.password, this.firstName, this.lastName, this.role);
  final int id;
  String username;
  String password;
  String firstName;
  String lastName;
  int role; // 1 admin, 2 operator, 3 owner, 4 renter

  Map<String, Object?> toJson() => {
        'id': id,
        'username': username,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
        'role': role,
      };
}

/// Stand-in for the Ixora .NET server. Same paths, same JSON shapes, same
/// SignalR hub (`/readsHub`, method `RecieveData`).
class IxoraMockServer {
  IxoraMockServer({IxoraSimulator? simulator, this.frameInterval = const Duration(seconds: 1)})
      : simulator = simulator ?? IxoraSimulator();

  final IxoraSimulator simulator;
  final Duration frameInterval;
  final List<String> log = [];

  final List<MockUser> users = [
    MockUser(1, 'admin', 'Admin@2026', 'Lina', 'Haddad', 1),
    MockUser(2, 'operator', 'Operator@2026', 'Rami', 'Khoury', 2),
    MockUser(3, 'lab.sara', 'Lab@2026', 'Sara', 'Nasser', 2),
    MockUser(4, 'omar.d', 'Lab@2026', 'Omar', 'Darwish', 3),
    MockUser(5, 'huda.s', 'Lab@2026', 'Huda', 'Saleh', 4),
  ];
  int _nextUserId = 6;
  int firmwareUploads = 0;
  DateTime? lastTimeSync;

  // ---------------------------------------------------------------- helpers
  static const _sep = '\u001e';

  Response _json(Object? body, [int status = 200]) => Response(status,
      body: jsonEncode(body), headers: {'content-type': 'application/json; charset=utf-8'});

  Response _bad(String message) => _json({'message': message}, 400);

  Future<Map<String, dynamic>> _body(Request r) async {
    final text = await r.readAsString();
    if (text.trim().isEmpty) return {};
    final v = jsonDecode(text);
    return v is Map<String, dynamic> ? v : {};
  }

  String? _q(Request r, String key) => r.url.queryParameters[key];

  String _token(MockUser u) =>
      base64Url.encode(utf8.encode('${u.id}:${u.username}:${DateTime.now().millisecondsSinceEpoch}'));

  // ---------------------------------------------------------------- routes
  Router _api() {
    final r = Router();

    // Account
    r.post('/Account/Login', (Request req) {
      final name = _q(req, 'username')?.trim() ?? '';
      final pass = _q(req, 'password') ?? '';
      final user = users.where((u) => u.username.toLowerCase() == name.toLowerCase()).firstOrNull;
      if (user == null || user.password != pass) return _bad('Wrong username or password');
      return _json({
        'userId': user.id,
        'username': user.username,
        'firstName': user.firstName,
        'lastName': user.lastName,
        'userRole': user.role,
        'token': _token(user),
      });
    });
    r.get('/Account/GetUsers', (Request req) => _json({'result': [for (final u in users) u.toJson()]}));
    r.post('/Account/PostUser', (Request req) async {
      final b = await _body(req);
      final name = (b['userName'] ?? b['username'] ?? '').toString().trim();
      if (name.isEmpty) return _bad('User name is required');
      if (users.any((u) => u.username.toLowerCase() == name.toLowerCase())) {
        return _bad('This user name is already taken');
      }
      final u = MockUser(_nextUserId++, name, '${b['password'] ?? ''}', '${b['firstName'] ?? ''}',
          '${b['lastName'] ?? ''}', (b['role'] as num?)?.toInt() ?? 2);
      users.add(u);
      return _json(u.toJson());
    });
    r.put('/Account/PutUser', (Request req) async {
      final b = await _body(req);
      final id = (b['id'] as num?)?.toInt();
      final u = users.where((x) => x.id == id).firstOrNull;
      if (u == null) return _bad('User not found');
      final name = (b['userName'] ?? b['username'] ?? u.username).toString().trim();
      if (users.any((x) => x.id != id && x.username.toLowerCase() == name.toLowerCase())) {
        return _bad('This user name is already taken');
      }
      u
        ..username = name
        ..firstName = '${b['firstName'] ?? u.firstName}'
        ..lastName = '${b['lastName'] ?? u.lastName}';
      final pass = '${b['password'] ?? ''}';
      if (pass.isNotEmpty) u.password = pass;
      return _json(u.toJson());
    });
    r.delete('/Account/DeleteUser', (Request req) {
      final id = int.tryParse(_q(req, 'userId') ?? '');
      if (id == 1) return _bad("The main admin account can't be deleted");
      final before = users.length;
      users.removeWhere((u) => u.id == id);
      if (users.length == before) return _bad('User not found');
      return _json(true);
    });

    // Hardware
    r.get('/Hardware/GetControl', (Request req) => _json({
          'pwmMotor1': simulator.pwmMotor1,
          'pwmMotor2': simulator.pwmMotor2,
          'valve': simulator.valve,
        }));
    r.post('/Hardware/PostControls', (Request req) async {
      final b = await _body(req);
      int clamp(Object? v, int old) => ((v as num?)?.toInt() ?? old).clamp(0, 100);
      simulator
        ..pwmMotor1 = clamp(b['pwmMotor1'], simulator.pwmMotor1)
        ..pwmMotor2 = clamp(b['pwmMotor2'], simulator.pwmMotor2)
        ..valve = clamp(b['valve'], simulator.valve);
      return _json(true);
    });
    r.post('/Hardware/PostTime', (Request req) {
      final start = DateTime.tryParse(_q(req, 'start') ?? '');
      if (start == null) return _bad('Invalid time');
      lastTimeSync = start;
      simulator.clockOffset = start.difference(DateTime.now());
      return _json(true);
    });
    r.get('/Hardware/GetIP', (Request req) => _json(simulator.ipAddress));
    r.post('/Hardware/PostIP', (Request req) {
      final ip = _q(req, 'ip') ?? '';
      final ok = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$').hasMatch(ip) &&
          ip.split('.').every((p) => int.parse(p) <= 255);
      if (!ok) return _bad('Invalid IP address');
      simulator.ipAddress = ip;
      return _json(true);
    });
    r.get('/Hardware/GetLemnas', (Request req) => _json(simulator.onlineLemnas));
    r.post('/Hardware/PostLemnaId', (Request req) {
      final id = int.tryParse(_q(req, 'id') ?? '');
      if (id == null || !simulator.lightLed(id)) return _bad('Lemna not found');
      return _json(true);
    });
    r.post('/Hardware/PostReset', (Request req) {
      simulator.resetLemnas();
      return _json(true);
    });
    r.post('/Hardware/PostFirmwareFile', (Request req) async {
      final type = req.headers['content-type'] ?? '';
      final bytes = await req.read().fold<int>(0, (n, c) => n + c.length);
      if (!type.startsWith('multipart/form-data') || bytes == 0) return _bad('No firmware file');
      firmwareUploads++;
      simulator.startFirmwareUpdate();
      return _json(true);
    });
    r.get('/Hardware/GetUpdateFirmwareStatus', (Request req) => _json(simulator.isUpdatingFirmware ? 1 : 0));

    // History
    r.post('/Consumption/GetSensorValue', (Request req) async {
      final b = await _body(req);
      final from = DateTime.tryParse('${b['date1'] ?? ''}');
      final to = DateTime.tryParse('${b['date2'] ?? ''}');
      final sensor = '${b['sensorName'] ?? ''}';
      if (from == null || to == null || !to.isAfter(from)) return _bad('Choose a valid date range');
      if (!IxoraSimulator.knowsSensor(sensor)) return _bad('Unknown sensor');
      return _json(simulator.history(
        from: from,
        to: to,
        dateGroup: ((b['dateGroup'] as num?)?.toInt() ?? 3).clamp(1, 6),
        groupBy: ((b['groupBy'] as num?)?.toInt() ?? 3).clamp(1, 3),
        sensorName: sensor,
        lemnaId: (b['lemnaId'] as num?)?.toInt() ?? 0,
      ));
    });
    return r;
  }

  // ---------------------------------------------------------------- SignalR
  int _connections = 0;
  int get liveConnections => _connections;

  Response _negotiate(Request req) {
    final id = _randomId();
    return _json({
      'negotiateVersion': 1,
      'connectionId': id,
      'connectionToken': id,
      'availableTransports': [
        {
          'transport': 'WebSockets',
          'transferFormats': ['Text', 'Binary'],
        },
      ],
    });
  }

  String _randomId() {
    final rnd = math.Random();
    return base64Url.encode(List.generate(16, (_) => rnd.nextInt(256))).replaceAll('=', '');
  }

  late final Handler _hub = webSocketHandler((WebSocketChannel ws, String? protocol) {
    var handshaken = false;
    Timer? frames;
    Timer? pings;
    _connections++;
    void send(Map<String, Object?> m) => ws.sink.add('${jsonEncode(m)}$_sep');
    void stop() {
      frames?.cancel();
      pings?.cancel();
    }

    ws.stream.listen((data) {
      final text = data is String ? data : utf8.decode(data as List<int>);
      for (final part in text.split(_sep).where((p) => p.trim().isNotEmpty)) {
        final msg = jsonDecode(part) as Map<String, dynamic>;
        if (!handshaken) {
          handshaken = true;
          ws.sink.add('{}$_sep');
          send({'type': 1, 'target': 'RecieveData', 'arguments': [simulator.frame()]});
          frames = Timer.periodic(frameInterval, (_) {
            send({'type': 1, 'target': 'RecieveData', 'arguments': [simulator.frame()]});
          });
          pings = Timer.periodic(const Duration(seconds: 15), (_) => send({'type': 6}));
        } else if (msg['type'] == 7) {
          stop();
          ws.sink.close();
        }
      }
    }, onDone: () {
      stop();
      _connections--;
    }, onError: (_) => stop());
  });

  // ---------------------------------------------------------------- handler
  Handler get handler {
    final api = _api();
    Future<Response> route(Request req) async {
      final path = req.url.path;
      if (path == 'readsHub/negotiate') return _negotiate(req);
      if (path == 'readsHub') return _hub(req);
      if (path.startsWith('api/')) {
        final res = await api(req.change(path: 'api/'));
        return res;
      }
      return Response.notFound('Not found');
    }

    return const Pipeline().addMiddleware(_cors()).addMiddleware(_log()).addHandler(route);
  }

  Middleware _log() => (inner) => (req) async {
        final res = await inner(req);
        if (req.url.path != 'readsHub') {
          log.add('${req.method} /${req.url} -> ${res.statusCode}');
          if (log.length > 500) log.removeAt(0);
        }
        return res;
      };

  Middleware _cors() => (inner) => (req) async {
        final origin = req.headers['origin'];
        final headers = {
          'access-control-allow-origin': origin ?? '*',
          if (origin != null) 'access-control-allow-credentials': 'true',
          'access-control-allow-methods': 'GET, POST, PUT, DELETE, OPTIONS',
          'access-control-allow-headers':
              req.headers['access-control-request-headers'] ?? 'authorization, content-type, x-requested-with, x-signalr-user-agent',
          'vary': 'Origin',
        };
        if (req.method == 'OPTIONS') return Response.ok('', headers: headers);
        final res = await inner(req);
        return res.change(headers: headers);
      };
}
