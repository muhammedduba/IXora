part of 'lemnas_bloc.dart';

abstract class LemnasState {
  final bool rebuild;
  const LemnasState({this.rebuild = true});
}

class LemnasInitial extends LemnasState {}

class LemnasLoading extends LemnasState {
  LemnasLoading({bool rebuild = true}) : super(rebuild: rebuild);
}

class LemnasLoaded extends LemnasState {
  LemnasLoaded({ bool rebuild = true})
      : super(rebuild: rebuild);
}

class LemnasLoadError extends LemnasState {
  final BaseError error;

  LemnasLoadError({required this.error, bool rebuild = true})
      : super(rebuild: rebuild);
}


class ResetAllLemnasLoading extends LemnasState {
  ResetAllLemnasLoading({bool rebuild = true}) : super(rebuild: rebuild);
}

class ResetAllLemnasLoaded extends LemnasState {
  ResetAllLemnasLoaded({ bool rebuild = true})
      : super(rebuild: rebuild);
}

class ResetAllLemnasLoadError extends LemnasState {
  final BaseError error;

  ResetAllLemnasLoadError({required this.error, bool rebuild = true})
      : super(rebuild: rebuild);
}


class UploadFileLoading extends LemnasState {
  UploadFileLoading({bool rebuild = true}) : super(rebuild: rebuild);
}

class  UploadFileLoadedLoaded extends LemnasState {
  UploadFileLoadedLoaded({ bool rebuild = true})
      : super(rebuild: rebuild);
}

class UploadFileLoadError extends LemnasState {
  final BaseError error;

  UploadFileLoadError({required this.error, bool rebuild = true})
      : super(rebuild: rebuild);
}

class UpdatedAllLemnasLoaded extends LemnasState {
  UpdatedAllLemnasLoaded({bool rebuild = true})
      : super(rebuild: rebuild);
}

class UpdatedAllLemnasLoading extends LemnasState {
  UpdatedAllLemnasLoading({bool rebuild = true}) : super(rebuild: rebuild);
}

class NotUpdatedAllLemnasLoaded extends LemnasState {
  NotUpdatedAllLemnasLoaded({bool rebuild = true})
      : super(rebuild: rebuild);
}

class UpdatedAllLemnasLoadError extends LemnasState {
  final BaseError error;

  UpdatedAllLemnasLoadError({required this.error, bool rebuild = true})
      : super(rebuild: rebuild);
}
