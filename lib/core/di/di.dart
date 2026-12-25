import 'package:get_it/get_it.dart';

import '../api/api_client.dart';
import '../api/ixora_api.dart';
import '../live/firmware_watch.dart';
import '../live/live_feed.dart';
import '../live/signalr_feed.dart';
import '../session/session.dart';
import '../session/storage.dart';

final sl = GetIt.instance;

/// Registers app-wide services. Tests pass their own [feed] / [client].
Future<void> setupServices({LiveFeed? feed, ApiClient? client, Storage? storage}) async {
  await sl.reset();
  final session = Session(storage ?? Storage());
  final api = (client ?? ApiClient())..session ??= session;
  sl
    ..registerSingleton<Session>(session)
    ..registerSingleton<ApiClient>(api)
    ..registerSingleton<IxoraApi>(IxoraApi(sl<ApiClient>()))
    ..registerSingleton<LiveHub>(LiveHub(feed ?? SignalRFeed()))
    ..registerSingleton<FirmwareWatch>(FirmwareWatch(sl<IxoraApi>()));
}
