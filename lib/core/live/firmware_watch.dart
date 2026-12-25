import 'dart:async';

import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/ixora_api.dart';

enum FirmwareState { unknown, idle, updating, error }

/// Knows whether the Lemnas are taking a firmware update, and while they
/// are, asks the server again every few seconds.
class FirmwareWatch {
  FirmwareWatch(this._api, {this.pollEvery = const Duration(seconds: 5)});
  final IxoraApi _api;
  final Duration pollEvery;

  final ValueNotifier<FirmwareState> state = ValueNotifier(FirmwareState.unknown);
  String? error;
  Timer? _timer;

  Future<void> check() async {
    _timer?.cancel();
    try {
      final updating = await _api.isUpdatingFirmware();
      state.value = updating ? FirmwareState.updating : FirmwareState.idle;
      if (updating) _timer = Timer(pollEvery, check);
    } on ApiException catch (e) {
      error = e.message;
      state.value = FirmwareState.error;
    }
  }

  /// Called right after an upload starts an update.
  void startedUpdate() {
    state.value = FirmwareState.updating;
    _timer?.cancel();
    _timer = Timer(pollEvery, check);
  }

  void dispose() => _timer?.cancel();
}
