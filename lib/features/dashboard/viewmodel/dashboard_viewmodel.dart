import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:ixora_garphs_hexabitz_mk/core/public/interface.dart';
import 'package:ixora_garphs_hexabitz_mk/features/dashboard/models/dashboard_model.dart';
import 'package:ixora_garphs_hexabitz_mk/features/readings/models/readings_model.dart';

import 'package:rxdart/rxdart.dart';
import 'package:signalr_netcore/signalr_client.dart';

import '../../../core/services/api/api_urls.dart';

class DashBoardViewModelTem extends ViewModel
    with DashBoardViewModelInputs, DashBoardViewModelOutputs {
  final StreamController _areAllValidStreamController = BehaviorSubject<void>();

  final StreamController _graphsDataStreamController =
      BehaviorSubject<DashboardModel>();

  final StreamController _valveStreamController =
  BehaviorSubject<bool>();

  double _pwmMotor1Tem = 0.0;
  double _pwmMotor2Tem = 0.0;
  double _valveTem = 0.0;

  double _pwmMotor1 = 0.0;
  double _pwmMotor2 = 0.0;
  double _valve = 0.0;

  DateFormat dateFormat =  DateFormat('yyyy-MM-dd hh:mm:ss');

  final serverUrl = ApiUrls.BASE_URL_SIGNALR;
  // Creates the connection by using the HubConnectionBuilder.
  late HubConnection _hubConnection;
  List<JungfrauDataModel> receivedJungfrauData = [];

  void dispose() {
    _areAllValidStreamController.close();
    _graphsDataStreamController.close();
    _valveStreamController.close();
    _hubConnection.stop();
  }

  void start() {
    _initSignalR();
  }

  void _processData(DashboardModel readings) {
    receivedJungfrauData.add(JungfrauDataModel(
      timeStamp:  dateFormat.format(DateTime.now()),
      ntc1: readings.ntc1 ?? 0.0,
      ntc2: readings.ntc2 ?? 0.0,
      ntc3: readings.ntc3 ?? 0.0,
      ntc4: readings.ntc4 ?? 0.0,
      oBHumidity: readings.oBHumidity ?? 0.0,
      oBTemp: readings.oBTemp ?? 0.0,
      waterSwitch: readings.waterSwitch ?? false,
    ));
  }

  _initSignalR() async {
    _hubConnection = HubConnectionBuilder()
        .withUrl(
          serverUrl,
     //     transportType: HttpTransportType.ServerSentEvents,
        )
        .build();
// When the connection is closed, print out a message to the console.
    _hubConnection.onclose(({error}) {
      if (kDebugMode) {
        print("Connection Closed");
      }
    });
    _hubConnection.on("RecieveData", _handleData);

    await _hubConnection.start();
  }

  _handleData(List<Object?>? arg) {
    if (arg != null && arg[0] != null && arg[0] is Map) {
      DashboardModel dashboardModel =
          DashboardModel.fromJson(arg[0] as Map<String, dynamic>);
/*      print(arg[0]);
      print("ntc1:${dashboardModel.lemnas?[0].lemnaData![0].value ?? ""}");*/
      receiveGraphsData.add(dashboardModel);
      inputWaterSwitchData.add(dashboardModel.waterSwitch??false);
      _processData(dashboardModel);
    }
  }

  //inputs
  @override
  Sink get inputAreAllInputsValid => _areAllValidStreamController.sink;

  @override
  Sink get receiveGraphsData => _graphsDataStreamController.sink;

  @override
  Sink get inputWaterSwitchData => _valveStreamController.sink;


  @override
  setPWMMotor1(double pwmMotor) {
    _pwmMotor1Tem = pwmMotor;
    inputAreAllInputsValid.add(null);
  }

  @override
  setPWMMotor2(double pwmMotor) {
    _pwmMotor2Tem = pwmMotor;
    inputAreAllInputsValid.add(null);
  }

  @override
  setValve(double valve) {
    _valveTem = valve;
    inputAreAllInputsValid.add(null);
  }

  @override
  save() {
    _pwmMotor1 = _pwmMotor1Tem;
    _pwmMotor2 = _pwmMotor2Tem;
    _valve = _valveTem;
    inputAreAllInputsValid.add(null);
  }

  //outputs

  @override
  Stream<bool> get outAreAllInputsValid =>
      _areAllValidStreamController.stream.map((_) => _areAllInputValid());

  @override
  Stream<DashboardModel> get outAreGraphsData =>
      _graphsDataStreamController.stream.map((data) => data);

  @override
  Stream<bool> get outValveShouldWork =>_valveStreamController.stream.map((isWork) => isWork);

  bool _areAllInputValid() {
    if (_pwmMotor1 != _pwmMotor1Tem ||
        _pwmMotor2 != _pwmMotor2Tem ||
        _valve != _valveTem) {
      return true;
    } else {
      return false;
    }
  }




}

abstract class DashBoardViewModelInputs {
  setPWMMotor1(double pwmMotor);
  setPWMMotor2(double pwmMotor);
  setValve(double valve);

  save();

  Sink get inputAreAllInputsValid;

  Sink get receiveGraphsData;

  Sink get inputWaterSwitchData;
}

abstract class DashBoardViewModelOutputs {
  Stream<bool> get outAreAllInputsValid;

  Stream<DashboardModel> get outAreGraphsData;


  Stream<bool> get outValveShouldWork;

}

class ControlObject {}
