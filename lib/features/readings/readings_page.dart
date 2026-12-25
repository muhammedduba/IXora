import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design/motion.dart';
import '../../core/design/tokens.dart';
import '../../core/di/di.dart';
import '../../core/export/excel_export.dart';
import '../../core/live/live_builder.dart';
import '../../core/live/live_feed.dart';
import '../../core/models/models.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/overlays.dart';
import '../../core/widgets/page.dart';

enum _Board { jungfrau, lemna }

/// Every reading as it arrives, newest on top; rows glide down to make room.
class ReadingsPage extends StatefulWidget {
  const ReadingsPage({super.key});

  @override
  State<ReadingsPage> createState() => _ReadingsPageState();
}

class _ReadingsPageState extends State<ReadingsPage> {
  _Board _board = _Board.jungfrau;
  int? _lemna;
  bool _paused = false;
  List<LiveFrame>? _frozen;

  static const _rowH = 42.0;
  static const _rows = 14;
  final _time = DateFormat('HH:mm:ss');

  List<(String, double, String Function(LiveFrame))> get _jungfrauCols => [
    ('NTC1', 90, (f) => f.ntc1.toStringAsFixed(2)),
    ('NTC2', 90, (f) => f.ntc2.toStringAsFixed(2)),
    ('NTC3', 90, (f) => f.ntc3.toStringAsFixed(2)),
    ('NTC4', 90, (f) => f.ntc4.toStringAsFixed(2)),
    ('Humidity', 100, (f) => f.boardHumidity.toStringAsFixed(2)),
    ('Temperature', 110, (f) => f.boardTemp.toStringAsFixed(2)),
    ('Water', 90, (f) => f.waterSwitch ? 'On' : 'Off'),
    ('IP address', 140, (f) => f.ipAddress ?? ''),
  ];

  static const _lemnaTitles = {
    'LemnaTemp': 'Temp',
    'Pressure': 'Pressure',
    'LemnaHumdity': 'Humidity',
    'Accx': 'Acc x',
    'Accy': 'Acc y',
    'Accz': 'Acc z',
    'Gryx': 'Gyro x',
    'Gryy': 'Gyro y',
    'Gryz': 'Gyro z',
    'pitch': 'Pitch',
    'Yaw': 'Yaw',
    'Roll': 'Roll',
    'LightRed': 'Light R',
    'LightGreen': 'Light G',
    'LightBlue': 'Light B',
  };

  @override
  Widget build(BuildContext context) {
    return LiveBuilder(
      builder: (context, recent, tick) {
        final hub = sl<LiveHub>();
        final source = _paused ? (_frozen ?? hub.session) : hub.session;
        final latest = recent.isEmpty ? null : recent.last;
        final ids = [for (final l in latest?.lemnas ?? const <LemnaFrame>[]) l.lemnaId];
        final lemna = _lemna != null && ids.contains(_lemna) ? _lemna : (ids.isEmpty ? null : ids.first);

        final frames = <LiveFrame>[];
        for (var i = source.length - 1; i >= 0 && frames.length < _rows + 1; i--) {
          final f = source[i];
          if (_board == _Board.lemna && (lemna == null || f.lemna(lemna) == null)) continue;
          frames.add(f);
        }
        final cols = <(String, double, String Function(LiveFrame))>[
          ('Time', 96, (f) => _time.format(f.receivedAt)),
          if (_board == _Board.jungfrau)
            ..._jungfrauCols
          else
            for (final e in _lemnaTitles.entries) (e.value, 86.0, (LiveFrame f) => _fmt(f.lemna(lemna!)?.v(e.key) ?? 0)),
        ];
        final width = cols.fold<double>(24, (w, c) => w + c.$2);

        return PageScroll(
          children: [
            PageHeader(
              title: 'Readings',
              subtitle: '${hub.session.length} readings this session',
              actions: [
                IxButton(
                  label: _paused ? 'Resume' : 'Pause',
                  icon: _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  kind: ButtonKind.soft,
                  onPressed: () => setState(() {
                    _paused = !_paused;
                    _frozen = _paused ? List.of(hub.session) : null;
                  }),
                ),
                IxButton(
                  label: 'Export',
                  icon: Icons.file_download_outlined,
                  kind: ButtonKind.soft,
                  onPressed: () async {
                    if (hub.session.isEmpty) {
                      showToast(context, 'No readings yet to export', error: true);
                      return;
                    }
                    final bytes = _board == _Board.jungfrau ? jungfrauWorkbook(hub.session) : lemnasWorkbook(hub.session);
                    await deliverFile(bytes, _board == _Board.jungfrau ? 'Jungfrau excel.xlsx' : 'Lemnas excel.xlsx');
                  },
                ),
              ],
            ),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 280,
                        child: Segmented<_Board>(
                          options: _Board.values,
                          value: _board,
                          labels: (b) => b == _Board.jungfrau ? 'Jungfrau board' : 'Lemna',
                          onChanged: (b) => setState(() => _board = b),
                        ),
                      ),
                      if (_board == _Board.lemna && ids.isNotEmpty)
                        ChoicePills<int>(
                          options: ids,
                          value: lemna,
                          accent: Ix.leaf,
                          labels: (id) => 'Lemna $id',
                          onChanged: (id) => setState(() => _lemna = id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, box) {
                      final k = box.maxWidth > width ? box.maxWidth / width : 1.0;
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: width * k,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Row(cells: [for (final c in cols) (c.$1, c.$2 * k)], header: true),
                              ClipRect(
                                child: SizedBox(
                                  height: _rowH * _rows,
                                  child: frames.isEmpty
                                      ? Center(
                                          child: Text(
                                            _board == _Board.lemna ? 'No Lemna readings yet.' : 'Waiting for readings…',
                                            style: TextStyles.bodySoft,
                                          ),
                                        )
                                      : TweenAnimationBuilder<double>(
                                          key: ValueKey(_paused ? -1 : tick),
                                          tween: Tween(begin: _paused || Reveal.skip ? 1 : 0, end: 1),
                                          duration: const Duration(milliseconds: 700),
                                          curve: Motion.ease,
                                          builder: (context, t, _) => OverflowBox(
                                            alignment: Alignment.topCenter,
                                            maxHeight: _rowH * (_rows + 1),
                                            child: Transform.translate(
                                              offset: Offset(0, -_rowH * (1 - t)),
                                              child: Column(
                                                children: [
                                                  for (var i = 0; i < frames.length; i++)
                                                    Opacity(
                                                      opacity: i == 0 ? t : (i >= _rows ? 1 - t : 1),
                                                      child: _Row(
                                                        cells: [for (final c in cols) (c.$3(frames[i]), c.$2 * k)],
                                                        highlight: i == 0 && !_paused,
                                                        water: _board == _Board.jungfrau && frames[i].waterSwitch,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static String _fmt(double v) => v.abs() >= 1000 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
}

class _Row extends StatelessWidget {
  const _Row({required this.cells, this.header = false, this.highlight = false, this.water = false});
  final List<(String, double)> cells;
  final bool header;
  final bool highlight;
  final bool water;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: header ? Ix.panelLow : (highlight ? Ix.coral.withValues(alpha: 0.06) : null),
        borderRadius: header ? BorderRadius.circular(12) : null,
        border: header ? null : const Border(bottom: BorderSide(color: Ix.line)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            SizedBox(
              width: cells[i].$2,
              child: Text(
                cells[i].$1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: header
                    ? TextStyles.label.copyWith(fontSize: 11)
                    : (i == 0
                          ? TextStyles.numberSmall.copyWith(color: Ix.text2)
                          : TextStyles.numberSmall.copyWith(color: water && cells[i].$1 == 'On' ? Ix.teal : Ix.text)),
              ),
            ),
        ],
      ),
    );
  }
}
