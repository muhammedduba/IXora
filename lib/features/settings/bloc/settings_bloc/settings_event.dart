part of 'settings_bloc.dart';

abstract class SettingsEvent {
  const SettingsEvent();
}

class FetchSettingsData extends SettingsEvent {
  FetchSettingsData();
}

class SetSettingsData extends SettingsEvent {
  String ip;
  SetSettingsData({required this.ip});
}
