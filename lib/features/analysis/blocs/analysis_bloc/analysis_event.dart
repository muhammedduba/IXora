part of 'analysis_bloc.dart';

abstract class AnalysisEvent {
  const AnalysisEvent();
}

class FetchAnalysisData extends AnalysisEvent {
  FetchAnalysisData();
}

class FetchSensorAnalysisData extends AnalysisEvent {
  final GraphInfo graphInfo;
  FetchSensorAnalysisData({required this.graphInfo});
}
