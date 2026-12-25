import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/api/error_types.dart';
import '../../../../core/services/parallel/parallel_model.dart';
import '../../../../core/services/parallel/parallel_service.dart';

import '../../models/dashboard_model.dart';
import '../../repositories/admin_dashboard_services.dart';

part 'dashboard_event.dart';

part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(DashboardInitial()) {
    on<FetchDashboardData>((event, emit) async {

      ParallelService parallelServiceForCheckUpdateLemnas = ParallelService(services: [
        ParallelModel(
            service: DashboardServices.checkIfLemnasUpdated(),
            name: DashboardServices.checkIfLemnasUpdatedName),
      ]);
      var parallelServiceResultForCheckUpdateLemnas = await parallelServiceForCheckUpdateLemnas.getResults();
      if (parallelServiceForCheckUpdateLemnas.isServicesFailed()) {
        var errorItem = parallelServiceResultForCheckUpdateLemnas
            .firstWhere((element) => element.finalResult.hasError);
        emit(DashboardLoadError(error: errorItem.finalResult.error!));
      }
      else{
        int result=parallelServiceResultForCheckUpdateLemnas
            .firstWhere((element) =>
        element.name == DashboardServices.checkIfLemnasUpdatedName)
            .finalResult
            .responseData
            ?.data as int ;
        if(result==1){
          emit(NotUpdatedAllLemnasLoaded());
        }else{
         // emit(UpdatedAllLemnasLoaded());
          emit(DashboardLoading());
          ParallelService parallelService = ParallelService(services: [
            ParallelModel(
                service: DashboardServices.getDashboardControl(),
                name: DashboardServices.getDashboardControlName),
            ParallelModel(
                service: DashboardServices.setTimeControl(),
                name: DashboardServices.setTimeControlName)
          ]);
          var parallelServiceResult = await parallelService.getResults();
          if (parallelService.isServicesFailed()) {
            var errorItem = parallelServiceResult
                .firstWhere((element) => element.finalResult.hasError);
            emit(DashboardLoadError(error: errorItem.finalResult.error!));
          } else {
            DashBoardControl dashBoardControl= DashBoardControl.fromJson(parallelServiceResult
                .firstWhere((element) =>
            element.name == DashboardServices.getDashboardControlName)
                .finalResult
                .responseData
                ?.data);
            emit(DashboardLoaded(dashBoardControl:dashBoardControl ));
          }
        }
      }


      //await Future.delayed(const Duration(seconds: 2));
    });

    on<SetDashboardData>((event, emit) async {
      emit(DashboardLoading(rebuild: false));
      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: DashboardServices.setDashboardControl(dashBoardControl: event.dashBoardControl),
            name: DashboardServices.setDashboardControlName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(DashboardLoadError(
            error: errorItem.finalResult.error!, rebuild: false));
      } else {
        emit(DashboardLoaded(rebuild: false));
      }
    });


  }
}

// emit(DashboardLoaded(
// adminDashboard: AdminDashboard(
// alertMessagesCount: 1,
// electricityConsumptionSum: 50,
// electricityDailyBenchmark: 10,
// electricityMeterCount: 4,
// gasConsumptionSum: 100,
// gasDailyBenchmark: 20,
// gasMetersCount: 7,
// waterConsumptionSum: 150,
// waterDailyBenchmark: 30,
// waterMeterCount: 10)));
