import 'dart:async';
import 'package:ixora_garphs_hexabitz_mk/core/public/interface.dart';
import 'package:ixora_garphs_hexabitz_mk/features/lemnas/models/lemna_model.dart';
import 'package:ixora_garphs_hexabitz_mk/features/readings/models/freezed_readings_info.dart';
import 'package:rxdart/rxdart.dart';

class ReadingsViewModelTem extends ViewModel
    with ReadingsViewModelInputs, ReadingsViewModelOutputs {
  final StreamController _areAllValidStreamController = BehaviorSubject();

  final StreamController _isJungfrauSteramController = BehaviorSubject<bool>();
  final StreamController _gridDataStreamController =
      BehaviorSubject<LemnasModel>();
  final StreamController _resetDropdownStreamController2 =
      BehaviorSubject<bool>();

  bool _isJungfrau = false;
  ReadingsObject readingsObject = ReadingsObject(0);

  //final serverUrl = ApiUrls.BASE_URL_SIGNALR;

  // Creates the connection by using the HubConnectionBuilder.

  void dispose() {
    _areAllValidStreamController.close();
    _gridDataStreamController.close();
    _resetDropdownStreamController2.close();
    _isJungfrauSteramController.close();
  }

  void start() {
    _resetDropdownStreamController2.stream.listen((event) {
      print("fucccccccccccccccccccccccccccccccccccccccccck");
      print(event);
    });
  }

  validate() {
    inputAreAllInputsValid.add(null);
  }

  setLemnaId(int id) {
    readingsObject = readingsObject.copyWith(lemnaId: id);
    validate();
  }

  bool _areAllInputsValid() {
    return (_isJungfrau ? true : readingsObject.lemnaId != 0);
  }

  void setJungfrau(bool isJungfrau) {
    print('<<<<<<<<<<<<<<<< Damn22 >>>>>>>>>>>>>>>>>>>>');
    _isJungfrau = isJungfrau;
    inputIsJungfrau.add(isJungfrau);
    validate();
  }

  void resetDropdown(bool reset)  {
    print('<<<<<<<<<<<<<<<< Damn333 >>>>>>>>>>>>>>>>>>>>');
    inputResetDropdown.add(reset);

  }

  bool isDropdownReseted() {
    print('<<<<<<<<<<<<<<<< Damn >>>>>>>>>>>>>>>>>>>>');
    return _isJungfrau;
  }

  //inputs
  @override
  Sink get inputAreAllInputsValid => _areAllValidStreamController.sink;
  @override
  Sink get inputData => _gridDataStreamController.sink;
  @override
  Sink get inputIsJungfrau => _isJungfrauSteramController.sink;
  @override
  Sink get inputResetDropdown => _resetDropdownStreamController2.sink;

  //outputs
  @override
  Stream<LemnasModel> get outData =>
      _gridDataStreamController.stream.map((data) => data);
  @override
  Stream<bool> get outputIsJungfrau =>
      _isJungfrauSteramController.stream.map((event) => _isJungfrau);
  @override
  Stream<bool> get outputAreAllInputsValid =>
      _areAllValidStreamController.stream.map((event) => _areAllInputsValid());
  @override
  Stream<bool> get outputResetDropdown => _resetDropdownStreamController2.stream
      .map((event) => isDropdownReseted());
}

abstract class ReadingsViewModelInputs {
  Sink get inputAreAllInputsValid;
  Sink get inputIsJungfrau;
  Sink get inputResetDropdown;
  Sink get inputData;
}

abstract class ReadingsViewModelOutputs {
  Stream<bool> get outputAreAllInputsValid;
  Stream<bool> get outputIsJungfrau;
  Stream<bool> get outputResetDropdown;
  Stream<LemnasModel> get outData;
}
