import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ixora_garphs_hexabitz_mk/core/api/api_urls.dart';
import 'package:ixora_garphs_hexabitz_mk/core/session/session.dart';

import 'support/harness.dart';

class _Bundle extends CachingAssetBundle {
  _Bundle(this.text);
  final String text;
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(utf8.encode(text));
}

void main() {
  test('the address chosen in the app wins over url.txt', () async {
    final storage = MemoryStorage()..data['URL'] = 'http://10.1.1.5';
    await Session(storage).restore(bundle: _Bundle('http://192.168.1.100'));
    expect(ApiUrls.url, 'http://10.1.1.5');
  });

  test('url.txt is used when nothing was chosen', () async {
    await Session(MemoryStorage()).restore(bundle: _Bundle('192.168.1.100'));
    expect(ApiUrls.url, 'http://192.168.1.100');
    expect(ApiUrls.hubUrl, 'http://192.168.1.100/readsHub');
  });
}
