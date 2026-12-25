
import 'package:json_annotation/json_annotation.dart';

part 'lemna_model.g.dart';

@JsonSerializable()
class LemnasModel {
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

  @JsonKey(name: "waterSwitch")
  bool? waterSwitch;

/*  @JsonKey(name: "caseId")
  double? caseId;*/

  @JsonKey(name: "ipAddress")
  String? ipAddress;

  @JsonKey(name: "versionNumber")
  String? versionNumber;


  @JsonKey(name: "lemnas")
  List<LemnaModel>? lemnas;

  @JsonKey(name: "timeStamp")
  String? timeStamp;

  LemnasModel(
      {this.ntc1,
        this.ntc2,
        this.ntc3,
        this.ntc4,
        this.oBHumidity,
        this.oBTemp,
        this.timeStamp,
        this.waterSwitch,
//        this.caseId,
        this.ipAddress,
        this.lemnas,this.versionNumber});

  //fromJson
  factory LemnasModel.fromJson(Map<String, dynamic> json) =>
      _$LemnasModelFromJson(json);
  //toJson
  Map<String, dynamic> toJson() => _$LemnasModelToJson(this);
}



@JsonSerializable()
class LemnaModel {

  @JsonKey(name: "id")
  int? id;

/*  @JsonKey(name: "caseId")
  int? caseId;*/



  @JsonKey(name: "lemnaId")
  int? lemnaId;

  @JsonKey(name: "lemnaData")
  List<LemnaData>? lemnaData;

  @JsonKey(name: "versionNumber")
  String? versionNumber;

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

