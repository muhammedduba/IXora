import 'package:ixora_garphs_hexabitz_mk/features/analysis/models/analysis_model.dart';

import '../../../core/result/result.dart';
import '../../../core/services/api/api_service.dart';
import '../../../core/services/api/api_urls.dart';

class AnalysisServices {

  static String getAnalysisDataName = 'getAnalysisDataName';
  static Future<FinalResult> getAnalysisData() async {
    FinalResult finalResult = await ApiService.sendRequest(
        url: ApiUrls.GET_LEMNAS_DATA,
        method: httpMethods.get);
    return finalResult;
  }

  static String getAnalysisGraphDataName = 'getAnalysisGraphDataName';
  static Future<FinalResult> getAnalysisGraphData(
      {required GraphInfo graphInfo}) async {
    FinalResult finalResult = await ApiService.sendRequest(
        url: ApiUrls.GET_SENSOR_VALUE,
        method: httpMethods.post,
        body: graphInfo.toJson());
    return finalResult;
  }

}
