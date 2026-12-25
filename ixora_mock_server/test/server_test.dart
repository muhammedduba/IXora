import 'dart:convert';

import 'package:ixora_mock_server/ixora_mock_server.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  final mock = IxoraMockServer();
  Future<Response> call(String method, String path, [Object? body]) =>
      Future.value(mock.handler(Request(method, Uri.parse('http://localhost/$path'),
          body: body == null ? null : jsonEncode(body), headers: {'content-type': 'application/json'})));

  test('negotiate offers WebSockets', () async {
    final r = await call('POST', 'readsHub/negotiate?negotiateVersion=1');
    final j = jsonDecode(await r.readAsString());
    expect(j['availableTransports'][0]['transport'], 'WebSockets');
  });

  test('frame has the server field names', () {
    final f = mock.simulator.frame();
    expect(f.keys, containsAll(['ntC1', 'ntC4', 'obHumdity', 'obTemp', 'waterSwitch', 'lemnas', 'versionNumber']));
  });

  test('CORS preflight answers', () async {
    final r = await mock.handler(Request('OPTIONS', Uri.parse('http://localhost/api/Account/Login'), headers: {'origin': 'http://x'}));
    expect(r.statusCode, 200);
    expect(r.headers['access-control-allow-origin'], 'http://x');
  });

  test('history validates the range', () async {
    final r = await call('POST', 'api/Consumption/GetSensorValue', {'date1': '2026-01-02', 'date2': '2026-01-01', 'sensorName': 'ntc'});
    expect(r.statusCode, 400);
  });
}
