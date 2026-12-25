import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_client.dart';
import '../../core/api/ixora_api.dart';
import '../../core/live/firmware_watch.dart';

class LemnasState {
  const LemnasState({this.selected, this.blinking = false, this.resetting = false, this.uploading = false, this.blinkedAt});
  final int? selected;
  final bool blinking;
  final bool resetting;
  final bool uploading;
  final DateTime? blinkedAt;

  LemnasState copyWith({int? selected, bool? blinking, bool? resetting, bool? uploading, DateTime? blinkedAt}) => LemnasState(
        selected: selected ?? this.selected,
        blinking: blinking ?? this.blinking,
        resetting: resetting ?? this.resetting,
        uploading: uploading ?? this.uploading,
        blinkedAt: blinkedAt ?? this.blinkedAt,
      );
}

class LemnasCubit extends Cubit<LemnasState> {
  LemnasCubit(this._api, this._firmware, {int? initial}) : super(LemnasState(selected: initial));
  final IxoraApi _api;
  final FirmwareWatch _firmware;

  void select(int id) => emit(state.copyWith(selected: id));

  /// Makes sure a Lemna that is online is selected.
  void keepValid(List<int> online) {
    if (online.isEmpty) return;
    if (state.selected == null || !online.contains(state.selected)) emit(state.copyWith(selected: online.first));
  }

  /// Lights the selected Lemna's LED so it can be found on the bench.
  Future<String?> blink() async {
    final id = state.selected;
    if (id == null) return 'Pick a Lemna first';
    emit(state.copyWith(blinking: true));
    try {
      await _api.blinkLemna(id);
      emit(state.copyWith(blinking: false, blinkedAt: DateTime.now()));
      return null;
    } on ApiException catch (e) {
      emit(state.copyWith(blinking: false));
      return e.message;
    }
  }

  Future<String?> resetAll() async {
    emit(state.copyWith(resetting: true));
    try {
      await _api.resetLemnas();
      emit(state.copyWith(resetting: false));
      return null;
    } on ApiException catch (e) {
      emit(state.copyWith(resetting: false));
      return e.message;
    }
  }

  Future<String?> updateFirmware(List<int> bytes, String name) async {
    emit(state.copyWith(uploading: true));
    try {
      await _api.uploadFirmware(bytes, name);
      emit(state.copyWith(uploading: false));
      _firmware.startedUpdate();
      return null;
    } on ApiException catch (e) {
      emit(state.copyWith(uploading: false));
      return e.message;
    }
  }
}
