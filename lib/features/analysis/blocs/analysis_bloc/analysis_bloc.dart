import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/api/error_types.dart';
import '../../../../core/services/parallel/parallel_model.dart';
import '../../../../core/services/parallel/parallel_service.dart';
import '../../models/analysis_model.dart';
import '../../repositories/analysis_services.dart';

part 'analysis_event.dart';

part 'analysis_state.dart';

class AnalysisBloc extends Bloc<AnalysisEvent, AnalysisState> {
  AnalysisBloc() : super(AnalysisInitial()) {
    on<FetchAnalysisData>((event, emit) async {
      emit(AnalysisLoading());

      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: AnalysisServices.getAnalysisData(),
            name: AnalysisServices.getAnalysisDataName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(AnalysisLoadError(error: errorItem.finalResult.error!));
      } else {
/*        print(parallelServiceResult
            .firstWhere((element) =>
                element.name == AnalysisServices.getAnalysisDataName)
            .finalResult
            .responseData
            ?.data);*/
        List<int> lemnasId = (parallelServiceResult
                .firstWhere((element) =>
                    element.name == AnalysisServices.getAnalysisDataName)
                .finalResult
                .responseData
                ?.data)
            .cast<int>();
        emit(AnalysisLoaded(lemnasId: lemnasId));
      }
      //delete this line when using api
      // await Future.delayed(const Duration(seconds: 1));
    });

    on<FetchSensorAnalysisData>((event, emit) async {
      emit(AnalysisLoading(rebuild: false));

      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: AnalysisServices.getAnalysisGraphData(
                graphInfo: event.graphInfo),
            name: AnalysisServices.getAnalysisGraphDataName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(AnalysisLoadError(
            error: errorItem.finalResult.error!, rebuild: false));
      } else {
/*        print(parallelServiceResult
            .firstWhere((element) =>
                element.name == AnalysisServices.getAnalysisDataName)
            .finalResult
            .responseData
            ?.data);*/
        List<AnalysisModel> analysisModel = (parallelServiceResult
                    .firstWhere((element) =>
                        element.name ==
                        AnalysisServices.getAnalysisGraphDataName)
                    .finalResult
                    .responseData
                    ?.data as List<dynamic>?)
                ?.map((e) => AnalysisModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        emit(SensorAnalysisLoaded(analysisModel: analysisModel, rebuild: false));
      }
      //delete this line when using api
      // await Future.delayed(const Duration(seconds: 1));
    });
  }
}
