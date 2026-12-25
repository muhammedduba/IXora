// Starts the mock server on a real port and talks to it the way the app
// does in production: Dio over HTTP, and SignalR over a WebSocket.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ixora_garphs_hexabitz_mk/core/api/api_client.dart';
import 'package:ixora_garphs_hexabitz_mk/core/api/api_urls.dart';
import 'package:ixora_garphs_hexabitz_mk/core/api/ixora_api.dart';
import 'package:ixora_garphs_hexabitz_mk/core/live/live_feed.dart';
import 'package:ixora_garphs_hexabitz_mk/core/live/signalr_feed.dart';
import 'package:ixora_garphs_hexabitz_mk/core/models/models.dart';
import 'package:ixora_mock_server/ixora_mock_server.dart';
import 'package:shelf/shelf_io.dart' as io;

void main() {
  late HttpServer server;
  late IxoraMockServer mock;
  late IxoraApi api;

  setUpAll(() async {
    mock = IxoraMockServer(frameInterval: const Duration(milliseconds: 200));
    server = await io.serve(mock.handler, InternetAddress.loopbackIPv4, 0);
    ApiUrls.url = 'http://127.0.0.1:${server.port}';
    api = IxoraApi(ApiClient());
  });

  tearDownAll(() => server.close(force: true));

  test('login works and a wrong password is refused with a readable message', () async {
    final c = await api.login('admin', 'Admin@2026');
    expect(c.userRole, 1);
    expect(c.token, isNotEmpty);
    await expectLater(api.login('admin', 'nope'), throwsA(isA<ApiException>().having((e) => e.message, 'msg', 'Wrong username or password')));
  });

  test('controls round-trip', () async {
    await api.setControl(const DeviceControl(pwmMotor1: 12, pwmMotor2: 34, valve: 56));
    final c = await api.control();
    expect(c, const DeviceControl(pwmMotor1: 12, pwmMotor2: 34, valve: 56));
    await api.syncTime();
  });

  test('users can be added, edited and deleted', () async {
    final before = (await api.users()).length;
    await api.addUser(const UserModel(id: 0, userName: 'tmp.user', role: 0, password: 'abc123', firstName: 'Tmp', lastName: 'User'));
    var users = await api.users();
    expect(users.length, before + 1);
    final u = users.firstWhere((x) => x.userName == 'tmp.user');
    await api.updateUser(UserModel(id: u.id, userName: 'tmp.user2', role: 0, password: '', firstName: 'T', lastName: 'U'));
    users = await api.users();
    expect(users.any((x) => x.userName == 'tmp.user2'), isTrue);
    await api.deleteUser(u.id);
    expect((await api.users()).length, before);
  });

  test('history comes back in the shape the charts read', () async {
    final now = DateTime.now();
    final r = await api.sensorHistory(GraphInfo(
        date1: now.subtract(const Duration(hours: 6)), date2: now, dateGroup: 2, groupBy: 3, sensorName: 'accelerometer', lemnaId: 2));
    expect(r.map((s) => s.sensorName), ['X', 'Y', 'Z']);
    expect(r.first.points.length, greaterThanOrEqualTo(6));
  });

  test('firmware upload puts the Lemnas into updating', () async {
    expect(await api.isUpdatingFirmware(), isFalse);
    await api.uploadFirmware([1, 2, 3, 4], 'lemna.bin');
    expect(await api.isUpdatingFirmware(), isTrue);
    expect(await api.lemnaIds(), isEmpty);
    mock.simulator.startFirmwareUpdate(duration: Duration.zero);
  });

  test('device IP and LED', () async {
    await api.setDeviceIp('10.0.0.7');
    expect(await api.deviceIp(), '10.0.0.7');
    await api.blinkLemna(1);
    await expectLater(api.blinkLemna(99), throwsA(isA<ApiException>()));
  });

  test('SignalR feed delivers RecieveData frames', () async {
    final hub = LiveHub(SignalRFeed());
    final frames = <LiveFrame>[];
    final sub = hub.frames.listen(frames.add);
    await hub.start(ApiUrls.hubUrl);
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (frames.length < 3 && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(hub.status.value, FeedStatus.live);
    expect(frames.length, greaterThanOrEqualTo(3));
    expect(frames.last.lemnas, isNotEmpty);
    expect(frames.last.lemnas.first.values.keys, containsAll(['LemnaTemp', 'Accx', 'pitch', 'LightRed']));
    await sub.cancel();
    await hub.stop();
  });
}
