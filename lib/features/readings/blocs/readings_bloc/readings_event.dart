part of 'readings_bloc.dart';

abstract class ReadingsEvent {
  const ReadingsEvent();
}

class FetchReadingsData extends ReadingsEvent {
  FetchReadingsData();
}

class SetReadingsLemnasLed extends ReadingsEvent {
  final int lemnasId;
  SetReadingsLemnasLed({required this.lemnasId});
}
