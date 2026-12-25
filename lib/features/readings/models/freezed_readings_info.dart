import 'package:freezed_annotation/freezed_annotation.dart';
part 'freezed_readings_info.freezed.dart';
//part 'freezed_data_class.g.dart';

@freezed
class ReadingsObject with _$ReadingsObject {
  factory ReadingsObject(int lemnaId) = _LoginObject;
}
