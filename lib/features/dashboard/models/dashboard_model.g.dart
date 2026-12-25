// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DashboardModel _$DashboardModelFromJson(Map<String, dynamic> json) =>
    DashboardModel(
      ntc1: (json['ntC1'] as num?)?.toDouble(),
      ntc2: (json['ntC2'] as num?)?.toDouble(),
      ntc3: (json['ntC3'] as num?)?.toDouble(),
      ntc4: (json['ntC4'] as num?)?.toDouble(),
      oBHumidity: (json['obHumdity'] as num?)?.toDouble(),
      oBTemp: (json['obTemp'] as num?)?.toDouble(),
      waterSwitch: json['waterSwitch'] as bool?,
      ipAddress: json['ipAddress'] as String?,
      lemnas: (json['lemnas'] as List<dynamic>?)
          ?.map((e) => LemnaModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      timeStamp: json['timeStamp'] as String?,
      versionNumber: json['versionNumber'] as String?,
    )..id = (json['id'] as num?)?.toDouble();

Map<String, dynamic> _$DashboardModelToJson(DashboardModel instance) =>
    <String, dynamic>{
      'ntC1': instance.ntc1,
      'ntC2': instance.ntc2,
      'ntC3': instance.ntc3,
      'ntC4': instance.ntc4,
      'obHumdity': instance.oBHumidity,
      'obTemp': instance.oBTemp,
      'id': instance.id,
      'waterSwitch': instance.waterSwitch,
      'ipAddress': instance.ipAddress,
      'lemnas': instance.lemnas,
      'versionNumber': instance.versionNumber,
      'timeStamp': instance.timeStamp,
    };

LemnaModel _$LemnaModelFromJson(Map<String, dynamic> json) => LemnaModel(
      id: json['id'] as int?,
      lemnaId: json['lemnaId'] as int?,
      lemnaData: (json['lemnaData'] as List<dynamic>?)
          ?.map((e) => LemnaData.fromJson(e as Map<String, dynamic>))
          .toList(),
      versionNumber: json['versionNumber'] as String?,
    );

Map<String, dynamic> _$LemnaModelToJson(LemnaModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lemnaId': instance.lemnaId,
      'versionNumber': instance.versionNumber,
      'lemnaData': instance.lemnaData,
    };

LemnaData _$LemnaDataFromJson(Map<String, dynamic> json) => LemnaData(
      sensorName: json['sensorName'] as String?,
      value: (json['value'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$LemnaDataToJson(LemnaData instance) => <String, dynamic>{
      'sensorName': instance.sensorName,
      'value': instance.value,
    };

DashBoardControl _$DashBoardControlFromJson(Map<String, dynamic> json) =>
    DashBoardControl(
      pwmMotor1: json['pwmMotor1'] as int?,
      pwmMotor2: json['pwmMotor2'] as int?,
      valve: json['valve'] as int?,
    );

Map<String, dynamic> _$DashBoardControlToJson(DashBoardControl instance) =>
    <String, dynamic>{
      'pwmMotor1': instance.pwmMotor1,
      'pwmMotor2': instance.pwmMotor2,
      'valve': instance.valve,
    };
