import '../../../core/result/result.dart';
import '../../../core/services/api/api_service.dart';
import '../../../core/services/api/api_urls.dart';

class SettingsServices {
  static String getSettingsControlName = 'getSettingsControlName';
  static Future<FinalResult> getSettingsControl() async {
    FinalResult finalResult = await ApiService.sendRequest(
      url: ApiUrls.GET_IP,
      method: httpMethods.get,
    );
    return finalResult;
  }

  static String setSettingsControlName = 'setSettingsControlName';
  static Future<FinalResult> setSettingsControl(
      {required String ip}) async {
    FinalResult finalResult = await ApiService.sendRequest(
        url: ApiUrls.SET_IP,
        method: httpMethods.post,
        queryParameters: {"ip":ip}
    );
    return finalResult;
  }

  static String setTimeControlName = 'setTimeControlName';
  static Future<FinalResult> setTimeControl() async {
    FinalResult finalResult = await ApiService.sendRequest(
        url: ApiUrls.SET_TIME,
        method: httpMethods.post,
        queryParameters: {"start":DateTime.now().toIso8601String()}
    );
    return finalResult;
  }
}
