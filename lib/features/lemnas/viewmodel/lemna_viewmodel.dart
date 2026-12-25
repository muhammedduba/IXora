import 'dart:async';
import 'package:ixora_garphs_hexabitz_mk/core/public/interface.dart';
import 'package:ixora_garphs_hexabitz_mk/features/lemnas/models/lemna_model.dart';
import 'package:ixora_garphs_hexabitz_mk/features/readings/models/readings_model.dart';
import 'package:rxdart/rxdart.dart';
import 'package:signalr_netcore/signalr_client.dart';

import '../../../core/services/api/api_urls.dart';

class LemnaViewModelTem extends ViewModel
    with LemnaViewModelInputs, LemnaViewModelOutputs {
  final StreamController _areAllValidStreamController = BehaviorSubject<int>();

  final StreamController _graphsDataStreamController =
      BehaviorSubject<LemnasModel>();

  int lemnaId = -1;
  int lemnasCount = 0;
  List<LemnaDataModel> receivedLemnasData = [];

  final serverUrl = ApiUrls.BASE_URL_SIGNALR;

  // Creates the connection by using the HubConnectionBuilder.
  late HubConnection _hubConnection;

  void dispose() {
    _areAllValidStreamController.close();
    _graphsDataStreamController.close();
    _hubConnection.stop();
  }

  void start() {
    _initSignalR();
  }

  void _prossesData(LemnasModel readings) {
    lemnasCount = readings.lemnas!.length;
    for (var i = 0; i < readings.lemnas!.length; i++) {
      receivedLemnasData.add(LemnaDataModel.fromData(readings.lemnas![i]));
    }
  }

  _initSignalR() async {
    _hubConnection = HubConnectionBuilder()
        .withUrl(
          serverUrl,
    //      transportType: HttpTransportType.ServerSentEvents,
        )
        .build();
// When the connection is closed, print out a message to the console.
    _hubConnection.onclose(({error}) {
      print("Connection Closed");
    });
    _hubConnection.on("RecieveData", _handleData);

    await _hubConnection.start();
  }

  _handleData(List<Object?>? arg) {
    if (arg != null && arg[0] != null && arg[0] is Map) {
      LemnasModel lemnasModel =
          LemnasModel.fromJson(arg[0] as Map<String, dynamic>);
      if(lemnasModel.lemnas!=null) {
        lemnasModel.lemnas!.singleWhere((it) => it.lemnaId == lemnaId,
          orElse: (){
          if((lemnasModel.lemnas!.isEmpty))
          {
            lemnaId = -1;
          }
          else
            {
              setLemna(lemnasModel.lemnas!.last.lemnaId!);
            }

            return  LemnaModel() ;
          });
      }
      receiveGraphsData.add(lemnasModel);
      _prossesData(lemnasModel);
    }
  }

  //inputs
  @override
  Sink get inputAreAllInputsValid => _areAllValidStreamController.sink;

  @override
  Sink get receiveGraphsData => _graphsDataStreamController.sink;

  @override
  setLemna(int lemnaNumber) {
    lemnaId = lemnaNumber;
    inputAreAllInputsValid.add(lemnaNumber);
  }

  //outputs

  @override
  Stream<int> get outAreAllInputsValid =>
      _areAllValidStreamController.stream.map((lemnaNumber) => lemnaNumber);

  @override
  Stream<LemnasModel> get outData =>
      _graphsDataStreamController.stream.map((data) => data);

  @override
  int getLemnaId() {
    return lemnaId;
  }
}

abstract class LemnaViewModelInputs {
  setLemna(int lemnaNumber);

  Sink get inputAreAllInputsValid;

  Sink get receiveGraphsData;
}

abstract class LemnaViewModelOutputs {
  int getLemnaId();

  Stream<int> get outAreAllInputsValid;

  Stream<LemnasModel> get outData;
}
