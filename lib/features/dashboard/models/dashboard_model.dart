import 'package:json_annotation/json_annotation.dart';

part 'dashboard_model.g.dart';

@JsonSerializable()
class DashboardModel {
  @JsonKey(name: "ntC1")
  double? ntc1;

  @JsonKey(name: "ntC2")
  double? ntc2;

  @JsonKey(name: "ntC3")
  double? ntc3;

  @JsonKey(name: "ntC4")
  double? ntc4;

  @JsonKey(name: "obHumdity")
  double? oBHumidity;

  @JsonKey(name: "obTemp")
  double? oBTemp;

  @JsonKey(name: "id")
  double? id;

  @JsonKey(name: "waterSwitch")
  bool? waterSwitch;

  @JsonKey(name: "ipAddress")
  String? ipAddress;

  @JsonKey(name: "lemnas")
  List<LemnaModel>? lemnas;

  @JsonKey(name: "versionNumber")
  String? versionNumber;

  @JsonKey(name: "timeStamp")
  String? timeStamp;


  DashboardModel(
      {this.ntc1,
        this.ntc2,
        this.ntc3,
        this.ntc4,
        this.oBHumidity,
        this.oBTemp,
        this.waterSwitch,
        this.ipAddress,
        this.lemnas,
        this.timeStamp,
        this.versionNumber});

  //fromJson
  factory DashboardModel.fromJson(Map<String, dynamic> json) =>
      _$DashboardModelFromJson(json);
  //toJson
  Map<String, dynamic> toJson() => _$DashboardModelToJson(this);
}

/*@JsonSerializable()
class CaseData {
  @JsonKey(name: "sensorName")
  String? sensorName;

  @JsonKey(name: "value")
  double? value;

  CaseData({this.sensorName, this.value});

  //fromJson
  factory CaseData.fromJson(Map<String, dynamic> json) =>
      _$CaseDataFromJson(json);
  //toJson
  Map<String, dynamic> toJson() => _$CaseDataToJson(this);
}*/

@JsonSerializable()
class LemnaModel {

  @JsonKey(name: "id")
  int? id;

/*  @JsonKey(name: "caseId")
  int? caseId;*/



  @JsonKey(name: "lemnaId")
  int? lemnaId;

  @JsonKey(name: "versionNumber")
  String? versionNumber;

  @JsonKey(name: "lemnaData")
  List<LemnaData>? lemnaData;

  LemnaModel({this.id,this.lemnaId,this.lemnaData,this.versionNumber});

  //fromJson
  factory LemnaModel.fromJson(Map<String, dynamic> json) =>
      _$LemnaModelFromJson(json);
  //toJson
  Map<String, dynamic> toJson() => _$LemnaModelToJson(this);
}

@JsonSerializable()
class LemnaData {
  @JsonKey(name: "sensorName")
  String? sensorName;

  @JsonKey(name: "value")
  double? value;


  LemnaData({this.sensorName, this.value});

  //fromJson
  factory LemnaData.fromJson(Map<String, dynamic> json) =>
      _$LemnaDataFromJson(json);
  //toJson
  Map<String, dynamic> toJson() => _$LemnaDataToJson(this);
}

@JsonSerializable()
class DashBoardControl{
  @JsonKey(name: "pwmMotor1")
  int? pwmMotor1;

  @JsonKey(name: "pwmMotor2")
  int? pwmMotor2;

  @JsonKey(name: "valve")
  int? valve;

  DashBoardControl({this.pwmMotor1,this.pwmMotor2,this.valve});

  //fromJson
  factory DashBoardControl.fromJson(Map<String, dynamic> json) => _$DashBoardControlFromJson(json);
  //toJson
  Map<String, dynamic> toJson() => _$DashBoardControlToJson(this);
}
