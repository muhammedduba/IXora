part of 'readings_bloc.dart';

abstract class ReadingsState {
  final bool rebuild;
  const ReadingsState({this.rebuild = true});
}

class ReadingsInitial extends ReadingsState {}

class ReadingsLoading extends ReadingsState {
  ReadingsLoading({bool rebuild = true}) : super(rebuild: rebuild);
}

class ReadingsLoaded extends ReadingsState {
  List<int> lemnasId;
  ReadingsLoaded({required this.lemnasId, bool rebuild = true})
      : super(rebuild: rebuild);
}

class ReadingsLoadError extends ReadingsState {
  final BaseError error;

  ReadingsLoadError({required this.error, bool rebuild = true})
      : super(rebuild: rebuild);
}
