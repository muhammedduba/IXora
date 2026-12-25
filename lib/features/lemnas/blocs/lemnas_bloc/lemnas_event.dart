part of 'lemnas_bloc.dart';

abstract class LemnasEvent {
  const LemnasEvent();
}

class FetchLemnasData extends LemnasEvent {
  FetchLemnasData();
}

class SetLemnasLed extends LemnasEvent {
  final int lemnasId;
  SetLemnasLed({required this.lemnasId});
}

class SetUpdateFile extends LemnasEvent {
  final List<int> fileBytes;
  final String filename;
  SetUpdateFile({required this.fileBytes,required this.filename});
}

class ResetAllLemnas extends LemnasEvent {
  final bool resetAllLemnas;
  ResetAllLemnas({required this.resetAllLemnas});
}

class CheckIfLemnaUpdatedData extends LemnasEvent {
  CheckIfLemnaUpdatedData();
}
