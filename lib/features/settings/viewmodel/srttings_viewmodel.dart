import 'dart:async';

import 'package:rxdart/rxdart.dart';

class SettingsViewModel with SettingsViewModelInputs, SettingsViewModelOutputs {
  final StreamController _areAllValidStreamController = BehaviorSubject<void>();

  final StreamController _redirectStreamController = BehaviorSubject<bool>();

  String _ip = "";
  String _ipTem = "";
  bool _ipError=false;

  void dispose() {
    _areAllValidStreamController.close();
    _redirectStreamController.close();
  }

  //input
  @override
  Sink get inputAreAllInputsValid => _areAllValidStreamController.sink;

  @override
  Sink get inputIsChangedIpValid => _redirectStreamController.sink;

  @override
  save() {
    _ip=_ipTem;
    _intiForRedirect();
    inputAreAllInputsValid.add(null);
  }

  @override
  setIp(String ip) {
    _ipTem=ip;
    inputAreAllInputsValid.add(null);
  }

  @override
  setMyIp(String ip) {
    _ip=ip;
    inputAreAllInputsValid.add(null);
  }

  @override
  setIPError(bool isError) {
    _ipError=isError;
  }

  //output
  @override
  Stream<bool> get outAreAllInputsValid =>
      _areAllValidStreamController.stream.map((_) => _areAllInputValid());

  @override
  Stream<bool> get outRedirect => _redirectStreamController.stream.map((redirect) => redirect);

  //Functions
  bool _areAllInputValid() {
    final RegExp ipRegex = RegExp(
        r"^(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$");
    if (_ipTem !=_ip &&ipRegex.hasMatch(_ipTem)) {
      return true;
    } else {
      return false;
    }
  }

  _intiForRedirect() async {
    await Future.delayed(const Duration(seconds: 1));
    inputIsChangedIpValid.add(_ipError);
  }



}

abstract class SettingsViewModelInputs {
  setIp(String ip);

  setIPError(bool isError);

  setMyIp(String ip);

  save();

  Sink get inputAreAllInputsValid;

  Sink get inputIsChangedIpValid;
}

abstract class SettingsViewModelOutputs {
  Stream<bool> get outAreAllInputsValid;

  Stream<bool> get outRedirect;
}
