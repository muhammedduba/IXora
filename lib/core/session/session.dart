import 'dart:convert';

import 'package:flutter/services.dart';

import '../api/api_urls.dart';
import '../models/models.dart';
import 'storage.dart';

/// Who is signed in and which server we talk to.
class Session {
  Session(this._storage);
  final Storage _storage;

  ClientModel? client;
  String get token => client?.token ?? '';
  bool get signedIn => client != null;

  /// Picks the server address, first match wins:
  /// `--dart-define=IXORA_SERVER=…`, the address chosen in the app,
  /// `assets/text/url.txt`, then the default.
  Future<void> restore({AssetBundle? bundle}) async {
    const fromDefine = String.fromEnvironment('IXORA_SERVER');
    var fromFile = '';
    try {
      fromFile = (await (bundle ?? rootBundle).loadString('assets/text/url.txt')).trim();
    } catch (_) {}
    final saved = (await _storage.read('URL'))?.trim() ?? '';
    final pick = [fromDefine, saved, fromFile].firstWhere((v) => v.trim().isNotEmpty, orElse: () => '');
    if (pick.isNotEmpty) ApiUrls.url = ApiUrls.normalise(pick);
    final raw = await _storage.read('clientModel');
    if (raw != null && raw.isNotEmpty) {
      try {
        client = ClientModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        client = null;
      }
    }
  }

  Future<void> setServer(String address) async {
    ApiUrls.url = ApiUrls.normalise(address);
    await _storage.write('URL', ApiUrls.url);
  }

  Future<void> signIn(ClientModel c) async {
    client = c;
    await _storage.write('token', c.token ?? '');
    await _storage.write('clientModel', jsonEncode(c.toJson()));
  }

  Future<void> signOut() async {
    client = null;
    await _storage.remove('token');
    await _storage.remove('clientModel');
  }
}
