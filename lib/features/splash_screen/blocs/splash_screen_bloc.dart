import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/api/api_urls.dart';
import '../../../core/services/api/error_types.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/settings/app_settings.dart';
import '../../account/models/client_model.dart';

part 'splash_screen_event.dart';
part 'splash_screen_state.dart';

class SplashScreenBloc extends Bloc<SplashScreenEvent, SplashScreenState> {
  SplashScreenBloc() : super(SplashScreenInitial()) {
    on<FetchSplashScreenData>((event, emit) async {
      emit(SplashScreenLoading());
      //delete this line when using api
      await Future.delayed(const Duration(seconds: 3));
/*      ApiUrls.BASE_URL =
          await StorageService().read("URL") ?? "https://localhost:5001/api/";*/
      String urlFromFile= await readFile();
      if(urlFromFile.trim().isEmpty)
      {
        //ApiUrls.URL = ?? ApiUrls.URL;
        String urlFromStorageService= await StorageService().read("URL")??"" ;
        ApiUrls.URL =urlFromStorageService.trim().isEmpty? ApiUrls.URL:urlFromStorageService;
      }else{
        ApiUrls.URL =urlFromFile;
      }
      //ApiUrls.URL = await StorageService().read("URL") ?? ApiUrls.URL;
      ApiUrls.BASE_URL = '${ApiUrls.URL}/api/';
      ApiUrls.BASE_URL_SIGNALR = '${ApiUrls.URL}/readsHub';
      String token = await StorageService().read("token") ?? "";
      AppSettings.token = "token";
      if (token.isNotEmpty) {
        String clientString = await StorageService().read("clientModel") ?? "";
        AppSettings.clientModel =
            ClientModel.fromJson(json.decode(clientString));
        AppSettings.userType = AppSettings.clientModel?.userRole ?? 0;
        AppSettings.userId = AppSettings.clientModel?.userId ?? 0;
      }

      emit(SplashScreenLoaded(token: token));
    });
  }

  Future<String> readFile() async {
    String url= await rootBundle.loadString('assets/text/url.txt');
    print("<<<<<<<<<<<<<<<<<<<<<<<<<<<$url>>>>>>>>>>>>>>>>>>>>>>>>>>>");
    return  url;
  }
}
