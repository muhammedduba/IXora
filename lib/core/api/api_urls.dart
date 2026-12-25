/// Server address and request paths. The paths are the ones the Ixora .NET
/// server exposes; the address can change at runtime (sign-in sheet,
/// settings, or `assets/text/url.txt`).
abstract final class ApiUrls {
  static String url = 'http://localhost:5000';

  static String get baseUrl => '$url/api/';
  static String get hubUrl => '$url/readsHub';

  /// Normalises what people type: adds http:// and drops a trailing slash.
  static String normalise(String raw) {
    var v = raw.trim();
    if (v.isEmpty) return v;
    if (!v.startsWith('http://') && !v.startsWith('https://')) v = 'http://$v';
    while (v.endsWith('/')) {
      v = v.substring(0, v.length - 1);
    }
    return v;
  }

  // Account
  static const login = 'Account/Login';
  static const getUsers = 'Account/GetUsers';
  static const postUser = 'Account/PostUser';
  static const putUser = 'Account/PutUser';
  static const deleteUser = 'Account/DeleteUser';

  // Lemnas
  static const postLemnaLed = 'Hardware/PostLemnaId';
  static const resetLemnas = 'Hardware/PostReset';
  static const updateFirmware = 'Hardware/PostFirmwareFile';
  static const firmwareStatus = 'Hardware/GetUpdateFirmwareStatus';
  static const getLemnas = 'Hardware/GetLemnas';

  // Analysis
  static const sensorValues = 'Consumption/GetSensorValue';

  // Dashboard
  static const getControl = 'Hardware/GetControl';
  static const postControl = 'Hardware/PostControls';

  // Settings
  static const postTime = 'Hardware/PostTime';
  static const postIp = 'Hardware/PostIP';
  static const getIp = 'Hardware/GetIP';
}
