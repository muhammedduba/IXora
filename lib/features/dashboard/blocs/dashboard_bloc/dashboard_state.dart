part of 'dashboard_bloc.dart';

abstract class DashboardState {
  final bool rebuild;
  const DashboardState({this.rebuild=true});
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {
  DashboardLoading({bool rebuild=true}): super(rebuild: rebuild);
}

class DashboardLoaded extends DashboardState {
  DashBoardControl? dashBoardControl;
  DashboardLoaded({ this.dashBoardControl,bool rebuild=true}):super(rebuild: rebuild);
}

class UpdatedAllLemnasLoaded extends DashboardState {
  UpdatedAllLemnasLoaded({bool rebuild = true})
      : super(rebuild: rebuild);
}

class NotUpdatedAllLemnasLoaded extends DashboardState {
  NotUpdatedAllLemnasLoaded({bool rebuild = true})
      : super(rebuild: rebuild);
}

class DashboardLoadError extends DashboardState {
  final BaseError error;

  DashboardLoadError({required this.error,bool rebuild=true}): super(rebuild: rebuild);
}
