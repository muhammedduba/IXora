

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/api/error_types.dart';
import '../../../../core/services/parallel/parallel_model.dart';
import '../../../../core/services/parallel/parallel_service.dart';
import '../../models/user_model/users_model.dart';
import '../../repositories/user_services.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc() : super(UserInitial()) {
    on<FetchUsersData>((event, emit) async {
      emit(UserLoading());
      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: UserServices.getCurrentUserData(),
            name: UserServices.getCurrentUserDataName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(UserLoadError(
            error: errorItem.finalResult.error!, rebuildNUmber: 0));
      } else {
        UsersModel usersModel = UsersModel.fromJson(parallelServiceResult
            .firstWhere((element) =>
                element.name == UserServices.getCurrentUserDataName)
            .finalResult
            .responseData
            ?.data);

        emit(UserLoaded(
            usersModel: usersModel,
            rebuildNUmber: 0));
      }
    });

    on<SetUserData>((event, emit) async {
      emit(UserLoading(rebuildNUmber: 2));
      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: UserServices.setUserData(userModel: event.userModel),
            name: UserServices.setUserDataName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(UserLoadError(
            error: errorItem.finalResult.error!, rebuildNUmber: 2));
      } else {
        emit(UserLoaded(rebuildNUmber: 1));
      }
    });


    on<UpdateUserData>((event, emit) async {
      emit(UserLoading(rebuildNUmber: 2));
      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: UserServices.updateUserData(userModel: event.userModel),
            name: UserServices.updateUserDataName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(UserLoadError(
            error: errorItem.finalResult.error!, rebuildNUmber: 2));
      } else {
        emit(UserLoaded(rebuildNUmber: 1));
      }
    });

    on<DeleteUserData>((event, emit) async {
      emit(UserLoading());
      ParallelService parallelService = ParallelService(services: [
        ParallelModel(
            service: UserServices.deleteDeleteData(userId: event.userId),
            name: UserServices.deleteDeleteDataName),
      ]);
      var parallelServiceResult = await parallelService.getResults();
      if (parallelService.isServicesFailed()) {
        var errorItem = parallelServiceResult
            .firstWhere((element) => element.finalResult.hasError);
        emit(UserLoadError(
            error: errorItem.finalResult.error!, rebuildNUmber: 0));
      } else {
        emit(UserLoaded(rebuildNUmber: 1));
      }
    });

    on<RefreshUserPage>(
      (event, emit) async {
        emit(UserLoading());
        emit(UserLoaded(rebuildNUmber: 1));
      },
    );
  }
}
