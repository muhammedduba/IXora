import '../../../core/result/result.dart';
import '../../../core/services/api/api_service.dart';
import '../../../core/services/api/api_urls.dart';

class ReadingsServices {
  static String getReadingsLemnasDataName = 'getReadingsLemnasDataName';
  static Future<FinalResult> getReadingsLemnasData() async {
    FinalResult finalResult = await ApiService.sendRequest(
        url: ApiUrls.GET_LEMNAS_DATA, method: httpMethods.get);
    return finalResult;
  }
}
