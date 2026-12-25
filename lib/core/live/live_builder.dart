import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../di/di.dart';
import '../models/models.dart';
import 'live_feed.dart';

/// Rebuilds on every live frame with the rolling window and a tick count.
class LiveBuilder extends StatefulWidget {
  const LiveBuilder({super.key, required this.builder});
  final Widget Function(BuildContext context, List<LiveFrame> recent, int tick) builder;

  @override
  State<LiveBuilder> createState() => _LiveBuilderState();
}

class _LiveBuilderState extends State<LiveBuilder> {
  late final LiveHub _hub = sl<LiveHub>();
  StreamSubscription<LiveFrame>? _sub;
  int _tick = 0;

  @override
  void initState() {
    super.initState();
    _tick = _hub.session.length;
    _sub = _hub.frames.listen((_) {
      if (mounted) setState(() => _tick++);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _hub.recent, _tick);
}
