part of 'analysis_bloc.dart';

abstract class AnalysisState {
  final bool rebuild;
  const AnalysisState({this.rebuild = true});
}

class AnalysisInitial extends AnalysisState {}

class AnalysisLoading extends AnalysisState {
  AnalysisLoading({bool rebuild = true}) : super(rebuild: rebuild);
}

class AnalysisLoaded extends AnalysisState {
  List<int> lemnasId;
  AnalysisLoaded({required this.lemnasId, bool rebuild = true})
      : super(rebuild: rebuild);
}

class SensorAnalysisLoaded extends AnalysisState {

  final List<AnalysisModel>? analysisModel;

  SensorAnalysisLoaded({this.analysisModel, bool rebuild = true})
      : super(rebuild: rebuild);
}

class AnalysisLoadError extends AnalysisState {
  final BaseError error;

  AnalysisLoadError({required this.error, bool rebuild = true})
      : super(rebuild: rebuild);
}
