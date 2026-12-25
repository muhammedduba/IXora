import 'package:get_it/get_it.dart';
import 'package:ixora_garphs_hexabitz_mk/features/dashboard/viewmodel/dashboard_viewmodel.dart';
import 'package:ixora_garphs_hexabitz_mk/features/lemnas/viewmodel/lemna_viewmodel.dart';
import 'package:ixora_garphs_hexabitz_mk/features/readings/viewmodel/readings_viewmodel.dart';

import '../../features/analysis/viewmodel/analysis_viewmodel.dart';
import '../../features/settings/viewmodel/srttings_viewmodel.dart';

final instance = GetIt.instance;

Future<void> initAppModule() async {
  // app module, it is a module where we put all generic dependencies

  //shared prefs instance
  // final sharedPrefs = await SharedPreferences.getInstance();

  //instance.registerSingleton(instance);
  //better
  //instance.registerLazySingleton<SharedPreferences>(() => sharedPrefs);

  //app prefs instance
  //instance.registerLazySingleton<AppPreferences>(() => AppPreferences(instance<SharedPreferences>()));  >>> Same
  //instance.registerLazySingleton<AppPreferences>(() => AppPreferences(instance()));

  // network info
  //instance.registerLazySingleton<NetworkInfo>(() => NetworkInfoImp(InternetConnectionChecker()));

  //dio factory
  //instance.registerLazySingleton<DioFactory>(() => DioFactory(instance()));

  //Dio dio = await instance<DioFactory>().getDio();
  //app service client
  //instance.registerLazySingleton<AppServiceClient>(() => AppServiceClient(dio));

  //remote data source
  // instance.registerLazySingleton<RemoteDataSource>(() => RemoteDataSourceImp(instance<AppServiceClient>()));

  //local data source
  //instance.registerLazySingleton<LocalDataSource>(() => LocalDataSourceImp());

  //repository
  //instance.registerLazySingleton<Repository>(() => RepositoryImpl(instance(), instance(), instance()));
}

initDashboard() async {
/*  if (!GetIt.I.isRegistered<DashBoardViewModelTem>()) {
    instance.registerLazySingleton<DashBoardViewModelTem>(
        () => DashBoardViewModelTem());
  }*/
  if (GetIt.I.isRegistered<DashBoardViewModelTem>()) {
    await instance.unregister<DashBoardViewModelTem>();
  }
  instance.registerLazySingleton<DashBoardViewModelTem>(
      () => DashBoardViewModelTem());
}

initLemna() async {
  if (GetIt.I.isRegistered<LemnaViewModelTem>()) {
    await instance.unregister<LemnaViewModelTem>();
  }
  instance.registerLazySingleton<LemnaViewModelTem>(() => LemnaViewModelTem());
}

initAnalysis() async {
  if (GetIt.I.isRegistered<AnalysisViewModelTem>()) {
    await instance.unregister<AnalysisViewModelTem>();
  }
  instance.registerLazySingleton<AnalysisViewModelTem>(
      () => AnalysisViewModelTem());
}

initReadings() async {
  if (GetIt.I.isRegistered<ReadingsViewModelTem>()) {
    await instance.unregister<ReadingsViewModelTem>();
    //await instance.unregister<ReadingsViewModelTem>();
  }
  instance.registerLazySingleton<ReadingsViewModelTem>(() => ReadingsViewModelTem());
}

initSettings() async {
  if (GetIt.I.isRegistered<SettingsViewModel>()) {
    await instance.unregister<SettingsViewModel>();
    //await instance.unregister<ReadingsViewModelTem>();
  }
  instance.registerLazySingleton<SettingsViewModel>(() => SettingsViewModel());
}
