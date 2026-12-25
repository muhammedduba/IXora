

import '../../../core/result/result.dart';
import '../../../core/services/api/api_service.dart';
import '../../../core/services/api/api_urls.dart';
import '../models/user_model/users_model.dart';

class UserServices {
  static String getCurrentUserDataName = 'getCurrentUserDataName';
  static Future<FinalResult> getCurrentUserData() async {
    FinalResult finalResult = await ApiService.sendRequest(
      url: ApiUrls.GET_CURENT_USERS_DATA,
      method: httpMethods.get,
    );

    return finalResult;
  }

  static String setUserDataName = 'setUserDataName';
  static Future<FinalResult> setUserData({UserModel? userModel}) async {
    FinalResult finalResult = await ApiService.sendRequest(
        url: ApiUrls.SET_USER_DATA,
        method: httpMethods.post,
        body: userModel?.toJson() ?? {});
    return finalResult;
  }

  static String updateUserDataName = 'updateUserDataName';
  static Future<FinalResult> updateUserData({UserModel? userModel}) async {
    FinalResult finalResult = await ApiService.sendRequest(
        url: ApiUrls.UPDATE_USER_DATA,
        method: httpMethods.put,
        body: userModel?.toJson() ?? {});
    return finalResult;
  }


  static String deleteDeleteDataName = 'deleteDeleteDataName';
  static Future<FinalResult> deleteDeleteData({int? userId}) async {
    FinalResult finalResult = await ApiService.sendRequest(
        url: ApiUrls.DELETE_USER_DATA,
        method: httpMethods.delete,
        queryParameters: {'userId': userId});
    return finalResult;
  }
}
