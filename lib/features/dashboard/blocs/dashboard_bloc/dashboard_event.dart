part of 'dashboard_bloc.dart';

abstract class DashboardEvent {
  const DashboardEvent();
}

class FetchDashboardData extends DashboardEvent {
  FetchDashboardData();
}

class SetDashboardData extends DashboardEvent {
  DashBoardControl dashBoardControl;
  SetDashboardData({required this.dashBoardControl});
}
