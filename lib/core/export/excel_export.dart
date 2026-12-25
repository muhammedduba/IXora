
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../models/models.dart';

/// Lemna sensor columns, in the order of the old export.
const lemnaSensorColumns = <(String key, String title)>[
  ('LemnaTemp', 'temprature'),
  ('Pressure', 'pressure'),
  ('LemnaHumdity', 'humdity'),
  ('Accx', 'xAccelerometer'),
  ('Accy', 'yAccelerometer'),
  ('Accz', 'zAccelerometer'),
  ('Gryx', 'xGyrometer'),
  ('Gryy', 'yGyrometer'),
  ('Gryz', 'zGyrometer'),
  ('pitch', 'pitch'),
  ('Yaw', 'yaw'),
  ('Roll', 'roll'),
  ('LightRed', 'lightRed'),
  ('LightBlue', 'lightBlue'),
  ('LightGreen', 'lightGreen'),
];

final _stamp = DateFormat('yyyy-MM-dd HH:mm:ss');

CellValue _cell(Object? v) => switch (v) {
      final double d => DoubleCellValue(d),
      final int i => IntCellValue(i),
      final bool b => BoolCellValue(b),
      _ => TextCellValue('${v ?? ''}'),
    };

/// Board readings received this session → one "Jungfrau" sheet.
Uint8List jungfrauWorkbook(List<LiveFrame> frames) {
  final excel = Excel.createExcel();
  final sheet = excel['Jungfrau'];
  sheet.appendRow([
    for (final h in ['Time Stamp', 'ntc1', 'ntc2', 'ntc3', 'ntc4', 'oBHumidity', 'oBTemp', 'waterSwitch']) TextCellValue(h),
  ]);
  for (final f in frames) {
    sheet.appendRow([
      _cell(_stamp.format(f.receivedAt)),
      _cell(f.ntc1),
      _cell(f.ntc2),
      _cell(f.ntc3),
      _cell(f.ntc4),
      _cell(f.boardHumidity),
      _cell(f.boardTemp),
      _cell(f.waterSwitch),
    ]);
  }
  excel.setDefaultSheet('Jungfrau');
  excel.delete('Sheet1');
  return Uint8List.fromList(excel.encode() ?? const []);
}

/// Lemna readings received this session → one sheet per Lemna.
Uint8List lemnasWorkbook(List<LiveFrame> frames) {
  final excel = Excel.createExcel();
  final ids = <int>{for (final f in frames) for (final l in f.lemnas) l.lemnaId}.toList()..sort();
  for (final id in ids) {
    final sheet = excel['Lemna $id'];
    sheet.appendRow([
      TextCellValue('id'),
      TextCellValue('Time Stamp'),
      for (final c in lemnaSensorColumns) TextCellValue(c.$2),
    ]);
    for (final f in frames) {
      final l = f.lemna(id);
      if (l == null) continue;
      sheet.appendRow([_cell(id), _cell(_stamp.format(f.receivedAt)), for (final c in lemnaSensorColumns) _cell(l.v(c.$1))]);
    }
  }
  if (ids.isNotEmpty) excel.setDefaultSheet('Lemna ${ids.first}');
  excel.delete('Sheet1');
  return Uint8List.fromList(excel.encode() ?? const []);
}

/// Hands the file to the user: a download on the web, the share sheet elsewhere.
Future<void> deliverFile(Uint8List bytes, String fileName) async {
  const mime = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
  final file = XFile.fromData(bytes, name: fileName, mimeType: mime);
  if (kIsWeb) {
    await file.saveTo(fileName);
    return;
  }
  await SharePlus.instance.share(ShareParams(files: [file], fileNameOverrides: [fileName]));
}
