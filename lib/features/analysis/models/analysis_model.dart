import 'package:json_annotation/json_annotation.dart';

part 'analysis_model.g.dart';

@JsonSerializable()
class AnalysisModel {
  @JsonKey(name: "graphName")
  String? graphName;

  @JsonKey(name: "sensorName")
  String? sensorName;

  @JsonKey(name: "details")
  List<GraphBar>? details = [];

  AnalysisModel({this.graphName, this.details});

  //fromJson
  factory AnalysisModel.fromJson(Map<String, dynamic> json) =>
      _$AnalysisModelFromJson(json);

  //toJson
  Map<String, dynamic> toJson() => _$AnalysisModelToJson(this);
}

@JsonSerializable()
class GraphBar {
  @JsonKey(name: "date")
  String? date;

  @JsonKey(name: "value")
  double? value;

  GraphBar({this.date, this.value});

  //fromJson
  factory GraphBar.fromJson(Map<String, dynamic> json) =>
      _$GraphBarFromJson(json);

  //toJson
  Map<String, dynamic> toJson() => _$GraphBarToJson(this);
}

@JsonSerializable()
class GraphInfo {
  @JsonKey(name: "date1")
  String? date1;

  @JsonKey(name: "date2")
  String? date2;

  @JsonKey(name: "dateGroup")
  int? dateGroup;

  @JsonKey(name: "sensorName")
  String? sensorName;

  @JsonKey(name: "lemnaId")
  int? lemnaId;

  @JsonKey(name: "groupBy")
  int? groupBy;

  GraphInfo(
      {this.date1,
      this.date2,
      this.dateGroup,
      this.sensorName,
      this.lemnaId,
      this.groupBy});

  //fromJson
  factory GraphInfo.fromJson(Map<String, dynamic> json) =>
      _$GraphInfoFromJson(json);

  //toJson
  Map<String, dynamic> toJson() => _$GraphInfoToJson(this);
}

enum DropDownType {
  sensorName,
  lemna,
  groupBy,
  dateGroup,
}
