import 'package:dio/dio.dart';
import '../../result/response_data.dart';
import '../../result/result.dart';
import '../../settings/app_settings.dart';
import 'api_urls.dart';
import 'error_handler.dart';

class ApiService {
  static Future<FinalResult> sendRequest({
    String? url,
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? pathParameters,
    httpMethods? method,
    bool isPublic = false,
    bool havePathParameter = false,
    bool? externalService,
    bool? stringResponse,
  }) async {
    print(
        "<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< REQUEST URL >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>");

    if (havePathParameter) {
      url = "${url!}?";
      (pathParameters ?? {})
          .forEach((key, value) => url = "${url!}$key=${value.toString()}");
    }
    print("${ApiUrls.BASE_URL}$url");
    print(
        "<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< REQUEST PARAMETERS >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>");
    print(queryParameters ?? {});
    print(
        "<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< REQUEST BODY >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>");
    print(body ?? {});

    externalService ??= false;

    var options = BaseOptions(
        baseUrl: externalService ? "" : ApiUrls.BASE_URL,
        connectTimeout: 40000,
        receiveTimeout: 40000,
        contentType: Headers.jsonContentType);

    var dio = Dio(options);
    late Map<String, String> header;
    if (!isPublic) header = {'Authorization': "Bearer ${AppSettings.token}"};
    print('Headers : $header');
    print(
        "<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< REQUEST HEADERS >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>");

    late Response response;

    try {
      switch (method) {
        case httpMethods.get:
          {
            response = await dio.get(
              url!,
              queryParameters: queryParameters,
              options: Options(
                headers: header,
              ),
            );
            break;
          }

        case httpMethods.post:
          {
            response = await dio.post(url!,
                queryParameters: queryParameters,
                options: Options(headers: header),
                data: body,);
            break;
          }
        case httpMethods.put:
          {
            response = await dio.put(url!,
                queryParameters: queryParameters,
                options: Options(headers: header),
                data: body);
            break;
          }
        case httpMethods.delete:
          {
            response = await dio.delete(url!,
                queryParameters: queryParameters,
                options: Options(headers: header),
                data: body);
            break;
          }
        default:
          {
            break;
          }
      }
    } on DioError catch (e) {
      print(
          "------------------------ API Exception --------------------------------------");

      return ErrorHandler.handleDioError(e);
    }

    var decodedJson = response.data;
    if (decodedJson is Map<String, dynamic>) {
      return FinalResult(responseData: ResponseData.fromJson(decodedJson));
    } else {
      return FinalResult(responseData: ResponseData.setData(decodedJson));
    }
  }
}

enum httpMethods { get, post, put, delete }
