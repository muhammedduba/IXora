// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lemna_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LemnasModel _$LemnasModelFromJson(Map<String, dynamic> json) => LemnasModel(
      ntc1: (json['ntC1'] as num?)?.toDouble(),
      ntc2: (json['ntC2'] as num?)?.toDouble(),
      ntc3: (json['ntC3'] as num?)?.toDouble(),
      ntc4: (json['ntC4'] as num?)?.toDouble(),
      oBHumidity: (json['obHumdity'] as num?)?.toDouble(),
      oBTemp: (json['obTemp'] as num?)?.toDouble(),
      timeStamp: json['timeStamp'] as String?,
      waterSwitch: json['waterSwitch'] as bool?,
      ipAddress: json['ipAddress'] as String?,
      lemnas: (json['lemnas'] as List<dynamic>?)
          ?.map((e) => LemnaModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      versionNumber: json['versionNumber'] as String?,
    );

Map<String, dynamic> _$LemnasModelToJson(LemnasModel instance) =>
    <String, dynamic>{
      'ntC1': instance.ntc1,
      'ntC2': instance.ntc2,
      'ntC3': instance.ntc3,
      'ntC4': instance.ntc4,
      'obHumdity': instance.oBHumidity,
      'obTemp': instance.oBTemp,
      'waterSwitch': instance.waterSwitch,
      'ipAddress': instance.ipAddress,
      'versionNumber': instance.versionNumber,
      'lemnas': instance.lemnas,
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
      'lemnaData': instance.lemnaData,
      'versionNumber': instance.versionNumber,
    };

LemnaData _$LemnaDataFromJson(Map<String, dynamic> json) => LemnaData(
      sensorName: json['sensorName'] as String?,
      value: (json['value'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$LemnaDataToJson(LemnaData instance) => <String, dynamic>{
      'sensorName': instance.sensorName,
      'value': instance.value,
    };
