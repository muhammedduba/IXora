import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ixora_garphs_hexabitz_mk/features/dashboard/models/dashboard_model.dart'
    show DashboardModel;
import 'package:ixora_garphs_hexabitz_mk/features/lemnas/models/lemna_model.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class JungfrauDataModel {
  final String timeStamp;
  final double ntc1;
  final double ntc2;
  final double ntc3;
  final double ntc4;
  final bool waterSwitch;
  final double oBHumidity;
  final double oBTemp;

  JungfrauDataModel({
    required this.timeStamp,
    required this.ntc1,
    required this.ntc2,
    required this.ntc3,
    required this.ntc4,
    required this.oBHumidity,
    required this.oBTemp,
    required this.waterSwitch,
  });
}

class JungfrauReadingsModel {
  final DashboardModel _dashboardModel;
  JungfrauReadingsModel(this._dashboardModel);

  LemnaModel lemnaModel = LemnaModel();
  DataGridRow getDataRow() {
    return DataGridRow(
      cells: [
        DataGridCell(columnName: 'Ip_Adress', value: _dashboardModel.ipAddress),
        DataGridCell(columnName: 'ntC1', value: _dashboardModel.ntc1),
        DataGridCell(columnName: 'ntC2', value: _dashboardModel.ntc2),
        DataGridCell(columnName: 'ntC3', value: _dashboardModel.ntc3),
        DataGridCell(columnName: 'ntC4', value: _dashboardModel.ntc4),
        DataGridCell(columnName: 'humdity', value: _dashboardModel.oBHumidity),
        DataGridCell(columnName: 'temp', value: _dashboardModel.oBTemp),
      ],
    );
  }

  static List<GridColumn> getGridColumns() {
    return [
      GridColumn(
          columnName: 'Ip_Adress',
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('Ip Adress',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'ntC1',
          //width: visibility[0] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('ntC1',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'ntC2',
          //width: visibility[1] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('ntC2',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'ntC3',
          //width: visibility[2] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('ntC3',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'ntC4',
          //width: visibility[3] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('ntC4',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'humditye',
          //width: visibility[4] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('Humdity',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'temp',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('Temprature',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
    ];
  }
}

class LemnaDataModel {
  final int id;
  final String timeStamp;
  final double temprature;
  final double pressure;
  final double humdity;
  final double xAccelerometer;
  final double yAccelerometer;
  final double zAccelerometer;
  final double xGyrometer;
  final double yGyrometer;
  final double zGyrometer;
  final double pitch;
  final double yaw;
  final double roll;
  final double lightRed;
  final double lightBlue;
  final double lightGreen;

  LemnaDataModel({
    required this.id,
    required this.timeStamp,
    required this.temprature,
    required this.pressure,
    required this.humdity,
    required this.xAccelerometer,
    required this.yAccelerometer,
    required this.zAccelerometer,
    required this.xGyrometer,
    required this.yGyrometer,
    required this.zGyrometer,
    required this.pitch,
    required this.yaw,
    required this.roll,
    required this.lightRed,
    required this.lightBlue,
    required this.lightGreen,
  });
  factory LemnaDataModel.fromData(LemnaModel data) {
    DateFormat dateFormat =  DateFormat('yyyy-MM-dd hh:mm:ss');
    int lemnaId = data.lemnaId ?? 0;
    String timeStamp =  dateFormat.format(DateTime.now());
    double temprature = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'LemnaTemp')
            .value ??
        0.0;
    double pressure = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'Pressure')
            .value ??
        0.0;
    double humdity = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'LemnaHumdity')
            .value ??
        0.0;
    double xAccelerometer = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'Accx')
            .value ??
        0.0;
    double yAccelerometer = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'Accy')
            .value ??
        0.0;
    double zAccelerometer = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'Accz')
            .value ??
        0.0;
    double xGyrometer = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'Gryx')
            .value ??
        0.0;
    double yGyrometer = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'Gryy')
            .value ??
        0.0;
    double zGyrometer = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'Gryz')
            .value ??
        0.0;
    double pitch = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'pitch')
            .value ??
        0.0;
    double yaw = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'Yaw')
            .value ??
        0.0;
    double roll = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'Roll')
            .value ??
        0.0;
    double lightRed = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'LightRed')
            .value ??
        0.0;
    double lightBlue = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'LightBlue')
            .value ??
        0.0;
    double lightGreen = data.lemnaData!
            .firstWhere((element) => element.sensorName == 'LightGreen')
            .value ??
        0.0;

    return LemnaDataModel(
        id: lemnaId,
        timeStamp: timeStamp,
        temprature: temprature,
        pressure: pressure,
        humdity: humdity,
        xAccelerometer: xAccelerometer,
        yAccelerometer: yAccelerometer,
        zAccelerometer: zAccelerometer,
        xGyrometer: xGyrometer,
        yGyrometer: yGyrometer,
        zGyrometer: zGyrometer,
        pitch: pitch,
        yaw: yaw,
        roll: roll,
        lightRed: lightRed,
        lightBlue: lightBlue,
        lightGreen: lightGreen);
  }
}

class LemnaReadingsModel {
  final LemnaDataModel _lemnaDataModel;
  LemnaReadingsModel(this._lemnaDataModel);

  DataGridRow getDataRow() {
    return DataGridRow(
      cells: [
        DataGridCell(
            columnName: 'time_stamp', value: _lemnaDataModel.timeStamp),
        DataGridCell(columnName: 'humdity', value: _lemnaDataModel.humdity),
        DataGridCell(columnName: 'pressure', value: _lemnaDataModel.pressure),
        DataGridCell(columnName: 'temp', value: _lemnaDataModel.temprature),
        DataGridCell(columnName: 'xAcc', value: _lemnaDataModel.xAccelerometer),
        DataGridCell(columnName: 'yAcc', value: _lemnaDataModel.yAccelerometer),
        DataGridCell(columnName: 'zAcc', value: _lemnaDataModel.zAccelerometer),
        DataGridCell(columnName: 'xGyro', value: _lemnaDataModel.xGyrometer),
        DataGridCell(columnName: 'yGyro', value: _lemnaDataModel.yGyrometer),
        DataGridCell(columnName: 'zGyro', value: _lemnaDataModel.zGyrometer),
        DataGridCell(columnName: 'pitch', value: _lemnaDataModel.pitch),
        DataGridCell(columnName: 'yaw', value: _lemnaDataModel.yaw),
        DataGridCell(columnName: 'roll', value: _lemnaDataModel.roll),
        DataGridCell(columnName: 'lightR', value: _lemnaDataModel.lightRed),
        DataGridCell(columnName: 'lightG', value: _lemnaDataModel.lightGreen),
        DataGridCell(columnName: 'lightB', value: _lemnaDataModel.lightBlue),
      ],
    );
  }

  static List<GridColumn> getGridColumns() {
    return [
      GridColumn(
          columnName: 'time_stamp',
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('Time Stamp',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'humdity',
          //width: visibility[0] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('Humdity',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'pressure',
          //width: visibility[1] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('Pressure',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'humditye',
          //width: visibility[4] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('Humdity',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'temp',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('Temprature',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'xAcc',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('xAcc',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'yAcc',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('yAcc',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'zAcc',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('zAcc',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'xGyro',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('xGyro',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'yGyro',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('yGyro',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'pitch',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('Pitch',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'yaw',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('Yaw',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'roll',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('Roll',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'lightR',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('light R',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'lightG',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('light G',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
      GridColumn(
          columnName: 'lightB',
          //width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(5.0),
              alignment: Alignment.center,
              child: const Text('light B',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)))),
    ];
  }
}
