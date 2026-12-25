import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ixora_garphs_hexabitz_mk/features/readings/repositories/readings_services.dart';

import '../../../../core/services/api/error_types.dart';
import '../../../../core/services/parallel/parallel_model.dart';
import '../../../../core/services/parallel/parallel_service.dart';

part 'readings_event.dart';
part 'readings_state.dart';

class ReadingsBloc extends Bloc<ReadingsEvent, ReadingsState> {
  ReadingsBloc() : super(ReadingsInitial()) {
    on<FetchReadingsData>((event, emit) async {
      emit(ReadingsLoading());

      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: ReadingsServices.getReadingsLemnasData(),
            name: ReadingsServices.getReadingsLemnasDataName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(ReadingsLoadError(error: errorItem.finalResult.error!));
      } else {
/*        print(parallelServiceResult
            .firstWhere((element) =>
                element.name == AnalysisServices.getAnalysisDataName)
            .finalResult
            .responseData
            ?.data);*/
        List<int> lemnasId = (parallelServiceResult
                .firstWhere((element) =>
                    element.name == ReadingsServices.getReadingsLemnasDataName)
                .finalResult
                .responseData
                ?.data)
            .cast<int>();
        emit(ReadingsLoaded(lemnasId: lemnasId));
      }
      //delete this line when using api
      // await Future.delayed(const Duration(seconds: 1));
    });
  }
}
