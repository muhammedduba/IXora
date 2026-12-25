import '../../../core/result/result.dart';
import '../../../core/services/api/api_service.dart';
import '../../../core/services/api/api_urls.dart';
import '../models/dashboard_model.dart';

class DashboardServices {
  static String getDashboardControlName = 'getDashboardControlName';
  static Future<FinalResult> getDashboardControl() async {
    FinalResult finalResult = await ApiService.sendRequest(
      url: ApiUrls.GET_DASHBOARD_CONTROL,
      method: httpMethods.get,
    );
    return finalResult;
  }

  static String setDashboardControlName = 'setDashboardControlName';
  static Future<FinalResult> setDashboardControl(
      {required DashBoardControl dashBoardControl}) async {
    FinalResult finalResult = await ApiService.sendRequest(
      url: ApiUrls.SET_DASHBOARD_CONTROL,
      method: httpMethods.post,
      body: dashBoardControl.toJson()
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

  static String checkIfLemnasUpdatedName = 'checkIfLemnasUpdatedName';
  static Future<FinalResult> checkIfLemnasUpdated() async {
    FinalResult finalResult = await ApiService.sendRequest(
      url: ApiUrls.IS_UPDATED_ALL_LEMNAS,
      method: httpMethods.get,
      /*pathParameters: {"id":lemnaId},
       havePathParameter: true */
    );
    return finalResult;
  }
}
