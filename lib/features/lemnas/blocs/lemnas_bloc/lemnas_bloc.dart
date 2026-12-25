

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/api/error_types.dart';
import '../../../../core/services/parallel/parallel_model.dart';
import '../../../../core/services/parallel/parallel_service.dart';
import '../../repositories/lemnas_services.dart';


part 'lemnas_event.dart';
part 'lemnas_state.dart';

class LemnasBloc extends Bloc<LemnasEvent, LemnasState> {
  LemnasBloc() : super(LemnasInitial()) {
    on<SetLemnasLed>((event, emit) async {
      emit(LemnasLoading());

      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: LemnasServices.setLemnaLed(lemnaId:event.lemnasId ),
            name: LemnasServices.setLemnaLedName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(LemnasLoadError(error: errorItem.finalResult.error!));
      } else {
        emit(LemnasLoaded());
      }
      //delete this line when using api
      // await Future.delayed(const Duration(seconds: 1));
    });
    on<ResetAllLemnas>((event, emit) async {
      emit(ResetAllLemnasLoading());

      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: LemnasServices.resetAllLemnas(resetAll:event.resetAllLemnas ),
            name: LemnasServices.resetAllLemnasName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(ResetAllLemnasLoadError(error: errorItem.finalResult.error!));
      } else {
        emit(ResetAllLemnasLoaded());
      }
      //delete this line when using api
      // await Future.delayed(const Duration(seconds: 1));
    });
    on<SetUpdateFile>((event, emit) async {
      emit(UploadFileLoading());

      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: LemnasServices.updateLemnas(fileBytes: event.fileBytes,name: event.filename ),
            name: LemnasServices.updateLemnasName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(UploadFileLoadError(error: errorItem.finalResult.error!));
      } else {
        emit(UploadFileLoadedLoaded());
      }
      //delete this line when using api
      // await Future.delayed(const Duration(seconds: 1));
    });
    on<CheckIfLemnaUpdatedData>((event, emit) async {
      //emit(UpdatedAllLemnasLoading());

      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: LemnasServices.checkIfLemnasUpdated() ,
            name: LemnasServices.checkIfLemnasUpdatedName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(UpdatedAllLemnasLoadError(error: errorItem.finalResult.error!));
      } else {
        int result=parallelServiceResult
            .firstWhere((element) =>
        element.name == LemnasServices.checkIfLemnasUpdatedName)
            .finalResult
            .responseData
            ?.data as int ;
        if(result==1){
          emit(NotUpdatedAllLemnasLoaded());
        }else{
          emit(UpdatedAllLemnasLoaded());
        }

      }
      //delete this line when using api
      // await Future.delayed(const Duration(seconds: 1));
    });
  }
}
