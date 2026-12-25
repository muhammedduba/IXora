import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/api/error_types.dart';
import '../../../../core/services/parallel/parallel_model.dart';
import '../../../../core/services/parallel/parallel_service.dart';
import '../../repositories/settings_services.dart';



part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(SettingsInitial()) {
    on<FetchSettingsData>((event, emit) async {
      emit(SettingsLoading());
      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: SettingsServices.getSettingsControl(),
            name: SettingsServices.getSettingsControlName),

      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(SettingsLoadError(error: errorItem.finalResult.error!));
      } else {
        String ip= parallelServiceResult
            .firstWhere((element) =>
        element.name == SettingsServices.getSettingsControlName)
            .finalResult
            .responseData
            ?.data;
        emit(SettingsLoaded(ip: ip ));
      }
      //await Future.delayed(const Duration(seconds: 2));
    });

    on<SetSettingsData>((event, emit) async {
      emit(SettingsLoading(rebuild: false));
      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: SettingsServices.setSettingsControl(ip: event.ip),
            name: SettingsServices.setSettingsControlName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(SettingsLoadError(
            error: errorItem.finalResult.error!, rebuild: false));
      } else {
        emit(SettingsLoaded(rebuild: false));
      }
    });
  }
}
