// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analysis_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalysisModel _$AnalysisModelFromJson(Map<String, dynamic> json) =>
    AnalysisModel(
      graphName: json['graphName'] as String?,
      details: (json['details'] as List<dynamic>?)
          ?.map((e) => GraphBar.fromJson(e as Map<String, dynamic>))
          .toList(),
    )..sensorName = json['sensorName'] as String?;

Map<String, dynamic> _$AnalysisModelToJson(AnalysisModel instance) =>
    <String, dynamic>{
      'graphName': instance.graphName,
      'sensorName': instance.sensorName,
      'details': instance.details,
    };

GraphBar _$GraphBarFromJson(Map<String, dynamic> json) => GraphBar(
      date: json['date'] as String?,
      value: (json['value'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$GraphBarToJson(GraphBar instance) => <String, dynamic>{
      'date': instance.date,
      'value': instance.value,
    };

GraphInfo _$GraphInfoFromJson(Map<String, dynamic> json) => GraphInfo(
      date1: json['date1'] as String?,
      date2: json['date2'] as String?,
      dateGroup: json['dateGroup'] as int?,
      sensorName: json['sensorName'] as String?,
      lemnaId: json['lemnaId'] as int?,
      groupBy: json['groupBy'] as int?,
    );

Map<String, dynamic> _$GraphInfoToJson(GraphInfo instance) => <String, dynamic>{
      'date1': instance.date1,
      'date2': instance.date2,
      'dateGroup': instance.dateGroup,
      'sensorName': instance.sensorName,
      'lemnaId': instance.lemnaId,
      'groupBy': instance.groupBy,
    };
