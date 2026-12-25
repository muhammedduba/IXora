import 'dart:io';
import 'package:dio/dio.dart';
import '../../result/result.dart';
import 'error_types.dart';

class ErrorHandler {
  static FinalResult handleDioError<T>(DioError error) {
    print("Dio error : " + error.message);

    if (error.type == DioErrorType.other ||
        error.type == DioErrorType.response) {
      if (error is SocketException) {
        return FinalResult(error: BaseError(code: error.response!.statusCode));
      }

      if (error.type == DioErrorType.response) {
        if(error.response==null)
          {
            return FinalResult(
                error: BaseError(
                    code: 503,
                    msg: "Something went wrong!.."));
          }
        if (error.response!.statusCode == 400) {
          return FinalResult(
              error: BaseError(
                  code: error.response!.statusCode,
                  msg: error.response!.data.toString().contains('message')
                      ? error.response!.data["message"]
                      : error.response!.data.toString()));
        } else {
          return FinalResult(
              error: BaseError(
                  code: error.response!.statusCode,
                  msg: (error.response!.data != null &&
                          error.response!.data is Map)
                      ? error.response!.data["message"] ??
                          '"Something went wrong!.."'
                      : "Something went wrong!.."));
        }
      } else if (error.type == DioErrorType.connectTimeout ||
          error.type == DioErrorType.sendTimeout ||
          error.type == DioErrorType.receiveTimeout) {
        return FinalResult(
            error: BaseError(errorType: ErrorType.internetConnectionError));
      } else if (error.type == DioErrorType.cancel) {
        return FinalResult(
            error: BaseError(errorType: ErrorType.internetConnectionError));
      } else {
        return FinalResult(
            error: BaseError(errorType: ErrorType.internetConnectionError));
      }
    }
    return FinalResult(
        error: BaseError(errorType: ErrorType.internetConnectionError));
  }
}
