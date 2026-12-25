

import 'dart:async';

import 'package:ixora_garphs_hexabitz_mk/features/analysis/models/analysis_model.dart';
import 'package:rxdart/rxdart.dart';

class AnalysisViewModelTem with AnalysisViewModelInput,AnalysisViewModelOutput {

  final StreamController _areAllValidStreamController =
  BehaviorSubject<void>();

  final StreamController _graphsDataStreamController  =   BehaviorSubject<AnalysisModel>();

  final StreamController _isJungfrauStreamController  =   BehaviorSubject<bool>();

  final StreamController _dataGroupListStreamController  =   BehaviorSubject<DateTime>();

  final StreamController _firstDateStreamController  =   BehaviorSubject<DateTime>();

  final StreamController _outputSensorListStreamController  =   BehaviorSubject<bool>();

  final StreamController _outputResetDropDawnStreamController  =   BehaviorSubject<DropDownType>();

  final GraphInfo _graphInfo=GraphInfo(date1: '',date2: '',dateGroup: 0,groupBy: 0,lemnaId: 0,sensorName: '');
  bool _isJungfrau=false;
  DateTime firstDate=DateTime.now();



  void dispose() {
    _areAllValidStreamController.close();
    _graphsDataStreamController.close();
    _isJungfrauStreamController.close();
    _firstDateStreamController.close();
    _dataGroupListStreamController.close();
    _outputSensorListStreamController.close();
    _outputResetDropDawnStreamController.close();
  }

  //inputs

  @override
  getData() {
    // TODO: implement getData
    throw UnimplementedError();
  }

  GraphInfo getGraphInfo(){
    return _graphInfo;
  }

  @override
  Sink get inputAllIsInputsValid => _areAllValidStreamController.sink;

  @override
  Sink get receiveGraphsData => _graphsDataStreamController.sink;

  @override
  Sink get isJungfrauSink => _isJungfrauStreamController.sink;

  @override
  Sink get inputDataGroup => _dataGroupListStreamController.sink;

  @override
  Sink get inputStartDate => _firstDateStreamController.sink;

  @override
  Sink get inputSensorName => _outputSensorListStreamController.sink;

  @override
  Sink get resetDropDawn => _outputResetDropDawnStreamController.sink;


  @override
  setSensorName(String sensorName) {
    _graphInfo.sensorName=sensorName;
     validate();
  }

  @override
  setLemnaId(int lemnaId) {
    _graphInfo.lemnaId=lemnaId;
    validate();
  }

  @override
  setJungfrau(bool isJungfrau) {
    if(isJungfrau) {
      _graphInfo.sensorName='ntc';
      _graphInfo.lemnaId=0;
    }else{
      _graphInfo.sensorName='LemnaTemp';
      resetDropDawn.add(DropDownType.lemna);
    }
   _isJungfrau=isJungfrau;
   isJungfrauSink.add(isJungfrau);
   inputSensorName.add(isJungfrau);
   validate();
  }

  @override
  setGroupBy(int groupBy) {
    _graphInfo.groupBy=groupBy;
    validate();
  }

  @override
  setDataGroup(String dataGroup) {
    _graphInfo.dateGroup=_getDateIdGroup(dataGroup);
    validate();
  }

  @override
  setStartDate(DateTime startDate) {
    _graphInfo.date1=startDate.toIso8601String();
    _graphInfo.date2='';
    inputStartDate.add(startDate);
    firstDate=startDate;
    validate();
  }

  @override
  setEndDate(DateTime lastDate) {
    _graphInfo.date2=lastDate.toIso8601String();
    inputDataGroup.add(lastDate);
    List<int> listDateGroup=_getListDateGroup(lastDate).map((e) => _getDateIdGroup(e)).toList();
    if(!listDateGroup.contains(_graphInfo.dateGroup) &&  _graphInfo.dateGroup!=0) {
      _graphInfo.dateGroup=_getDateIdGroup(_getListDateGroup(lastDate).first);
    }
    validate();
  }

  @override
  resetModel() {
    _graphInfo.sensorName='';
    _graphInfo.dateGroup=0;
    _graphInfo.lemnaId=0;
    _graphInfo.groupBy=0;
    validate();
  }





  //output

  @override
  Stream<bool> get outputIsJungfrau => _isJungfrauStreamController.stream.map((isJungfrau) => isJungfrau);

  @override
  // TODO: implement outputGraph
  Stream<bool> get outputGraph => throw UnimplementedError();

  @override
  Stream<bool> get outputAreAllInputsValid =>_areAllValidStreamController.stream.map((_) =>_areAllInputsValid());

  @override
  Stream<DateTime> get outputFirstDate => _firstDateStreamController.stream.map((firstDate) => firstDate);

  @override
  Stream<List<String>> get outputGroupTypeList => _dataGroupListStreamController.stream.map((endDate) =>_getListDateGroup(endDate));

  @override
  Stream<List<String>> get outputSensorList => _outputSensorListStreamController.stream.map((isJungfrau) => _getListOfSensors(_isJungfrau));

  @override
  Stream<DropDownType> get outputResetDropDawn => _outputResetDropDawnStreamController.stream.map((dropDownReset) => dropDownReset);


  List<String> _getListDateGroup(DateTime endDate){

    if (endDate.difference(firstDate).inMinutes <= 100) {
      return const ['Minutely','Hourly', 'Daily', 'Weekly', 'Monthly', 'Yearly'];
    }

    if (endDate.difference(firstDate).inHours <= 100) {
      return const ['Hourly', 'Daily', 'Weekly', 'Monthly', 'Yearly'];
    }

    if (endDate.difference(firstDate).inDays < 100) {
      return const ['Daily', 'Weekly', 'Monthly', 'Yearly'];
    }

    if (endDate.difference(firstDate).inDays < 700) {
      return const ['Weekly', 'Monthly', 'Yearly'];
    }

    if (endDate.difference(firstDate).inDays < 2940) {
      return const ['Monthly', 'Yearly'];
    }
    return const ['Yearly'];
  }

  List<String> _getListOfSensors(bool isJungfrau){
    if (isJungfrau) {
      return const ['NTC', 'Jungfrau Humidity', 'Jungfrau Temperature'];
    }
    else{
      return const [
        'Lemna Temperature', 'Lemna Humidity'
         ,'Lemna pressure', 'Accelerometer',
         'Gyrometer','Pitch , Yaw & Roll','Light Sensor'
    ];
    }
  }

  bool _areAllInputsValid() {
    return
        _graphInfo.sensorName!.isNotEmpty &&
        _graphInfo.date1!.isNotEmpty &&
        _graphInfo.date2!.isNotEmpty &&
        _graphInfo.dateGroup!=0 &&
        _graphInfo.groupBy!=0 &&
        (_isJungfrau? true:_graphInfo.lemnaId!=0);
  }

  validate() {
    print(_graphInfo.toJson());
    inputAllIsInputsValid.add(null);
  }

  int _getDateIdGroup(String value) {
    if (value == 'Minutely') {
      return 1;
    }
    if (value == 'Hourly') {
      return 2;
    }
    if (value == 'Daily') {
      return 3;
    }
    if (value == 'Weekly') {
      return 4;
    }
    if (value == 'Monthly') {
      return 5;
    }
    if (value == 'Yearly') {
      return 6;
    }
    return 5;
  }
}


abstract class AnalysisViewModelInput {
/*  Sink get inputLemnaId;
  Sink get inputIsJungfrau;
  Sink get inputEndDate;
  Sink get inputGroupBy;*/
  Sink get inputSensorName;
  Sink get inputDataGroup;
  Sink get inputStartDate;
  Sink get inputAllIsInputsValid;
  Sink get receiveGraphsData;
  Sink get isJungfrauSink;
  Sink get resetDropDawn;

  getData();



  setSensorName(String sensorName);
  setLemnaId(int lemnaId);
  setJungfrau(bool isJungfrau);
  setStartDate(DateTime startDate);
  setEndDate(DateTime lastDate);
  setDataGroup(String dataGroup);
  setGroupBy(int groupBy);
  resetModel();
}

abstract class AnalysisViewModelOutput {
  Stream<bool> get outputIsJungfrau;
  Stream<bool> get outputGraph;
  Stream<bool> get outputAreAllInputsValid;
  Stream<DateTime> get outputFirstDate;
  Stream<List<String>> get outputGroupTypeList;
  Stream<List<String>> get outputSensorList;
  Stream<DropDownType> get outputResetDropDawn;
}


