import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_client.dart';
import '../../core/api/ixora_api.dart';
import '../../core/models/models.dart';

class DashboardState {
  const DashboardState({
    this.loading = true,
    this.saved = const DeviceControl(),
    this.draft = const DeviceControl(),
    this.saving = false,
    this.error,
    this.offline = false,
    this.saveError,
    this.savedAt,
  });

  final bool loading;
  final DeviceControl saved;
  final DeviceControl draft;
  final bool saving;
  final String? error;
  final bool offline;
  final String? saveError;
  final DateTime? savedAt;

  bool get changed => saved != draft;

  DashboardState copyWith({
    bool? loading,
    DeviceControl? saved,
    DeviceControl? draft,
    bool? saving,
    String? error,
    bool? offline,
    String? saveError,
    DateTime? savedAt,
    bool clearErrors = false,
  }) =>
      DashboardState(
        loading: loading ?? this.loading,
        saved: saved ?? this.saved,
        draft: draft ?? this.draft,
        saving: saving ?? this.saving,
        error: clearErrors ? null : error ?? this.error,
        offline: offline ?? this.offline,
        saveError: clearErrors ? null : saveError ?? this.saveError,
        savedAt: savedAt ?? this.savedAt,
      );
}

/// Motor and valve set points. On open it reads them and sends the device
/// the current time, like the old dashboard did.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._api) : super(const DashboardState());
  final IxoraApi _api;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearErrors: true));
    try {
      final results = await Future.wait([_api.control(), _api.syncTime().then((_) => null)]);
      final c = results.first!;
      emit(DashboardState(loading: false, saved: c, draft: c));
    } on ApiException catch (e) {
      emit(state.copyWith(loading: false, error: e.message, offline: e.offline));
    }
  }

  void setMotor1(double v) => emit(state.copyWith(draft: state.draft.copyWith(pwmMotor1: v.round()), clearErrors: true));
  void setMotor2(double v) => emit(state.copyWith(draft: state.draft.copyWith(pwmMotor2: v.round()), clearErrors: true));
  void setValve(double v) => emit(state.copyWith(draft: state.draft.copyWith(valve: v.round()), clearErrors: true));

  Future<bool> save([DeviceControl? control]) async {
    final c = control ?? state.draft;
    emit(state.copyWith(saving: true, clearErrors: true));
    try {
      await _api.setControl(c);
      emit(state.copyWith(saving: false, saved: c, draft: c, savedAt: DateTime.now()));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(saving: false, saveError: e.message));
      return false;
    }
  }

  /// The water switch closes the valve: when water is detected the valve is
  /// set to 0 and sent to the device straight away.
  Future<void> closeValveForWater() async {
    if (state.loading || state.saving) return;
    if (state.saved.valve == 0 && state.draft.valve == 0) return;
    await save(state.draft.copyWith(valve: 0));
  }
}
