import 'dart:async';

import 'package:signalr_netcore/signalr_client.dart';

import 'live_feed.dart';

/// The real feed: SignalR hub `/readsHub`, method `RecieveData`.
class SignalRFeed implements LiveFeed {
  HubConnection? _hub;
  final _frames = StreamController<Map<String, dynamic>>.broadcast();
  final _status = StreamController<FeedStatus>.broadcast();
  Timer? _retry;
  String? _url;

  @override
  Stream<Map<String, dynamic>> get frames => _frames.stream;

  @override
  Stream<FeedStatus> get status => _status.stream;

  @override
  Future<void> connect(String hubUrl) async {
    _url = hubUrl;
    final hub = HubConnectionBuilder()
        .withUrl(hubUrl, options: HttpConnectionOptions(transport: HttpTransportType.WebSockets, requestTimeout: 8000))
        .withAutomaticReconnect(retryDelays: [0, 1000, 3000, 5000, 10000, 15000])
        .build();
    _hub = hub;
    hub.on('RecieveData', (args) {
      final first = (args == null || args.isEmpty) ? null : args.first;
      if (first is Map) _frames.add(Map<String, dynamic>.from(first));
    });
    hub.onreconnecting(({error}) => _status.add(FeedStatus.reconnecting));
    hub.onreconnected(({connectionId}) => _status.add(FeedStatus.live));
    hub.onclose(({error}) {
      _status.add(FeedStatus.offline);
      _scheduleRetry();
    });
    _status.add(FeedStatus.connecting);
    try {
      await hub.start();
      _status.add(FeedStatus.live);
    } catch (_) {
      _status.add(FeedStatus.offline);
      _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    _retry?.cancel();
    final url = _url;
    if (url == null) return;
    _retry = Timer(const Duration(seconds: 6), () async {
      if (_url == url && _hub?.state != HubConnectionState.Connected) {
        await _hub?.stop();
        await connect(url);
      }
    });
  }

  @override
  Future<void> disconnect() async {
    _url = null;
    _retry?.cancel();
    final hub = _hub;
    _hub = null;
    if (hub != null) {
      try {
        await hub.stop();
      } catch (_) {}
    }
  }
}
