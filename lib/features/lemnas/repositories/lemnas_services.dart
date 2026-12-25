

import 'package:dio/dio.dart';
import '../../../core/result/result.dart';
import '../../../core/services/api/api_service.dart';
import '../../../core/services/api/api_urls.dart';
import 'package:http_parser/http_parser.dart';

class LemnasServices {
  static String setLemnaLedName = 'setLemnaLedName';

  static Future<FinalResult> setLemnaLed({required int lemnaId}) async {
    FinalResult finalResult = await ApiService.sendRequest(
      url: ApiUrls.SET_LEMNASID_LED,
      method: httpMethods.post,
      queryParameters: {"id": lemnaId},
      /*pathParameters: {"id":lemnaId},
       havePathParameter: true */
    );

    return finalResult;
  }

  static String updateLemnasName = 'updateLemnasName';

  static Future<FinalResult> updateLemnas(
      {required List<int> fileBytes, required String name}) async {
    FormData formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(fileBytes,filename: 'file.bin'),

    });
    FinalResult finalResult = await ApiService.sendRequest(
      url: ApiUrls.UPDATE_ALL_LEMNAS,
      method: httpMethods.post,
      body: formData,
      /*pathParameters: {"id":lemnaId},
       havePathParameter: true */
    );

    return finalResult;
  }

  static String resetAllLemnasName = 'resetAllLemnasName';
  static Future<FinalResult> resetAllLemnas({required bool resetAll}) async {
    FinalResult finalResult = await ApiService.sendRequest(
      url: ApiUrls.RESET_ALL_LEMNAS,
      method: httpMethods.post,
      queryParameters: {"reset": resetAll},
      /*pathParameters: {"id":lemnaId},
       havePathParameter: true */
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
