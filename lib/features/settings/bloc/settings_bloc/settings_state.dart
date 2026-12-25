part of 'settings_bloc.dart';

abstract class SettingsState {
  final bool rebuild;
  const SettingsState({this.rebuild=true});
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {
  SettingsLoading({bool rebuild=true}): super(rebuild: rebuild);
}

class SettingsLoaded extends SettingsState {
  String? ip;
  SettingsLoaded({ this.ip,bool rebuild=true}):super(rebuild: rebuild);
}

class SettingsLoadError extends SettingsState {
  final BaseError error;

  SettingsLoadError({required this.error,bool rebuild=true}): super(rebuild: rebuild);
}
