import 'package:dio/dio.dart';

import '../models/models.dart';
import 'api_client.dart';
import 'api_urls.dart';

/// Every request the app makes to the Ixora server.
class IxoraApi {
  IxoraApi(this.client);
  final ApiClient client;

  // Account
  Future<ClientModel> login(String username, String password) async {
    final j = await client.post<dynamic>(ApiUrls.login, query: {'username': username, 'password': password});
    return ClientModel.fromJson(Map<String, dynamic>.from(j as Map));
  }

  Future<List<UserModel>> users() async {
    final j = await client.get<dynamic>(ApiUrls.getUsers);
    final list = (j is Map ? j['result'] : j) as List? ?? const [];
    return [for (final u in list) UserModel.fromJson(Map<String, dynamic>.from(u as Map))];
  }

  Future<void> addUser(UserModel u) => client.post<dynamic>(ApiUrls.postUser, body: u.toJson());
  Future<void> updateUser(UserModel u) => client.put<dynamic>(ApiUrls.putUser, body: u.toJson());
  Future<void> deleteUser(int id) => client.delete<dynamic>(ApiUrls.deleteUser, query: {'userId': id});

  // Dashboard
  Future<DeviceControl> control() async {
    final j = await client.get<dynamic>(ApiUrls.getControl);
    return DeviceControl.fromJson(Map<String, dynamic>.from(j as Map));
  }

  Future<void> setControl(DeviceControl c) => client.post<dynamic>(ApiUrls.postControl, body: c.toJson());
  Future<void> syncTime([DateTime? now]) =>
      client.post<dynamic>(ApiUrls.postTime, query: {'start': (now ?? DateTime.now()).toIso8601String()});

  /// True while the Lemnas are taking a firmware update.
  Future<bool> isUpdatingFirmware() async {
    final j = await client.get<dynamic>(ApiUrls.firmwareStatus);
    return (j is num ? j.toInt() : int.tryParse('$j') ?? 0) == 1;
  }

  // Lemnas
  Future<List<int>> lemnaIds() async {
    final j = await client.get<dynamic>(ApiUrls.getLemnas);
    return [for (final v in (j as List? ?? const [])) (v as num).toInt()];
  }

  Future<void> blinkLemna(int id) => client.post<dynamic>(ApiUrls.postLemnaLed, query: {'id': id});
  Future<void> resetLemnas() => client.post<dynamic>(ApiUrls.resetLemnas, query: {'reset': true});
  Future<void> uploadFirmware(List<int> bytes, String name) => client.post<dynamic>(ApiUrls.updateFirmware,
      body: FormData.fromMap({'file': MultipartFile.fromBytes(bytes, filename: name.isEmpty ? 'file.bin' : name)}));

  // Analysis
  Future<List<AnalysisSeries>> sensorHistory(GraphInfo info) async {
    final j = await client.post<dynamic>(ApiUrls.sensorValues, body: info.toJson());
    return [for (final s in (j as List? ?? const [])) AnalysisSeries.fromJson(Map<String, dynamic>.from(s as Map))];
  }

  // Settings
  Future<String> deviceIp() async => '${await client.get<dynamic>(ApiUrls.getIp) ?? ''}';
  Future<void> setDeviceIp(String ip) => client.post<dynamic>(ApiUrls.postIp, query: {'ip': ip});
}
