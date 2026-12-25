import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../design/motion.dart';
import '../design/tokens.dart';
import 'basics.dart';

class ChartSeries {
  const ChartSeries(this.name, this.color, this.values);
  final String name;
  final Color color;
  final List<double> values;
}

Path _smoothPath(List<Offset> pts) {
  final path = Path();
  if (pts.isEmpty) return path;
  path.moveTo(pts.first.dx, pts.first.dy);
  for (var i = 0; i < pts.length - 1; i++) {
    final p0 = i == 0 ? pts[i] : pts[i - 1];
    final p1 = pts[i];
    final p2 = pts[i + 1];
    final p3 = i + 2 < pts.length ? pts[i + 2] : p2;
    const k = 1 / 6;
    final c1 = Offset(p1.dx + (p2.dx - p0.dx) * k, p1.dy + (p2.dy - p0.dy) * k);
    final c2 = Offset(p2.dx - (p3.dx - p1.dx) * k, p2.dy - (p3.dy - p1.dy) * k);
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
  }
  return path;
}

String _fmt(double v, [double? span]) {
  final a = v.abs();
  if (span != null) {
    // Enough decimals that neighbouring axis labels differ.
    final step = span / 4;
    final d = step >= 10 ? 0 : (step >= 1 ? 1 : 2);
    return v.toStringAsFixed(a >= 10000 ? 0 : d);
  }
  if (a >= 100) return v.toStringAsFixed(0);
  if (a >= 10) return v.toStringAsFixed(1);
  return v.toStringAsFixed(2);
}

({double min, double max}) _niceRange(Iterable<double> values) {
  var lo = double.infinity, hi = -double.infinity;
  for (final v in values) {
    if (v < lo) lo = v;
    if (v > hi) hi = v;
  }
  if (!lo.isFinite) return (min: 0, max: 1);
  var span = hi - lo;
  if (span < 1e-6) span = math.max(1, hi.abs() * 0.02);
  return (min: lo - span * 0.18, max: hi + span * 0.18);
}

/// Live, flowing line chart. Each time [tick] changes a new point has
/// arrived: the curve slides left by one step and the scale eases to fit.
class LiveChart extends StatefulWidget {
  const LiveChart({
    super.key,
    required this.series,
    required this.tick,
    this.capacity = 40,
    this.height = 150,
    this.fill = true,
    this.showAxis = true,
  });

  final List<ChartSeries> series;
  final int tick;
  final int capacity;
  final double height;
  final bool fill;
  final bool showAxis;

  @override
  State<LiveChart> createState() => _LiveChartState();
}

class _LiveChartState extends State<LiveChart> with TickerProviderStateMixin {
  late final AnimationController _shift =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 950), value: 1);
  late final AnimationController _scale = AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: 1);
  late final AnimationController _appear = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  var _from = (min: 0.0, max: 1.0);
  var _to = (min: 0.0, max: 1.0);

  @override
  void initState() {
    super.initState();
    _to = _from = _niceRange(widget.series.expand((s) => s.values));
    if (Reveal.skip) {
      _appear.value = 1;
    } else {
      _appear.forward();
    }
  }

  @override
  void didUpdateWidget(LiveChart old) {
    super.didUpdateWidget(old);
    if (old.tick != widget.tick) {
      if (!Reveal.skip) _shift.forward(from: 0);
      final current = _currentRange;
      final next = _niceRange(widget.series.expand((s) => s.values.skip(math.max(0, s.values.length - widget.capacity))));
      // Only rescale when the data leaves the band or the band is far too wide.
      final span = current.max - current.min;
      final nextSpan = next.max - next.min;
      if (next.min < current.min || next.max > current.max || nextSpan < span * 0.45) {
        _from = current;
        _to = next;
        if (Reveal.skip) {
          _scale.value = 1;
        } else {
          _scale.forward(from: 0);
        }
      }
    }
  }

  ({double min, double max}) get _currentRange {
    final t = Motion.ease.transform(_scale.value);
    return (min: ui.lerpDouble(_from.min, _to.min, t)!, max: ui.lerpDouble(_from.max, _to.max, t)!);
  }

  @override
  void dispose() {
    _shift.dispose();
    _scale.dispose();
    _appear.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_shift, _scale, _appear]),
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: _LivePainter(
              series: widget.series,
              capacity: widget.capacity,
              shift: Motion.glide.transform(_shift.value),
              range: _currentRange,
              appear: Motion.ease.transform(_appear.value),
              fill: widget.fill,
              showAxis: widget.showAxis,
            ),
          ),
        ),
      ),
    );
  }
}

class _LivePainter extends CustomPainter {
  _LivePainter({
    required this.series,
    required this.capacity,
    required this.shift,
    required this.range,
    required this.appear,
    required this.fill,
    required this.showAxis,
  });

  final List<ChartSeries> series;
  final int capacity;
  final double shift;
  final ({double min, double max}) range;
  final double appear;
  final bool fill;
  final bool showAxis;

  @override
  void paint(Canvas canvas, Size size) {
    final axisW = showAxis ? 40.0 : 0.0;
    final plot = Rect.fromLTWH(0, 6, size.width - axisW, size.height - 12);
    final span = range.max - range.min;
    double y(double v) => plot.bottom - (v - range.min) / span * plot.height;

    // Grid
    final grid = Paint()
      ..color = Ix.line
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final gy = plot.top + plot.height * i / 3;
      _dash(canvas, Offset(plot.left, gy), Offset(plot.right, gy), grid);
      if (showAxis) {
        final v = range.max - span * i / 3;
        final tp = TextPainter(
          text: TextSpan(text: _fmt(v, span), style: TextStyles.numberSmall.copyWith(fontSize: 10.5, color: Ix.text3)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(plot.right + 8, gy - tp.height / 2));
      }
    }

    final dx = plot.width / (capacity - 1);
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(plot.left, 0, plot.right + 8, size.height));
    // Reveal left-to-right on first appearance.
    canvas.clipRect(Rect.fromLTRB(plot.left, 0, plot.left + (plot.width + 8) * appear, size.height));

    for (var s = series.length - 1; s >= 0; s--) {
      final values = series[s].values;
      if (values.isEmpty) continue;
      final start = math.max(0, values.length - capacity - 1);
      final visible = values.sublist(start);
      final n = visible.length;
      final pts = [
        for (var i = 0; i < n; i++) Offset(plot.right - (n - 1 - i) * dx + (1 - shift) * dx, y(visible[i])),
      ];
      final path = _smoothPath(pts);
      final color = series[s].color;
      if (fill && s == 0 || fill && series.length == 1) {
        final area = Path.from(path)
          ..lineTo(pts.last.dx, plot.bottom)
          ..lineTo(pts.first.dx, plot.bottom)
          ..close();
        canvas.drawPath(
          area,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
            ).createShader(plot),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
      // Glowing head on the newest point.
      final head = pts.last;
      final hx = math.min(head.dx, plot.right);
      final hy = head.dx > plot.right && pts.length > 1
          ? pts[pts.length - 2].dy + (head.dy - pts[pts.length - 2].dy) * ((plot.right - pts[pts.length - 2].dx) / dx)
          : head.dy;
      canvas.drawCircle(Offset(hx, hy), 7, Paint()..color = color.withValues(alpha: 0.18));
      canvas.drawCircle(Offset(hx, hy), 3.6, Paint()..color = color);
      canvas.drawCircle(Offset(hx, hy), 1.6, Paint()..color = Ix.bg);
    }
    canvas.restore();
  }

  void _dash(Canvas canvas, Offset a, Offset b, Paint p) {
    const d = 3.0, g = 5.0;
    var x = a.dx;
    while (x < b.dx) {
      canvas.drawLine(Offset(x, a.dy), Offset(math.min(x + d, b.dx), a.dy), p);
      x += d + g;
    }
  }

  @override
  bool shouldRepaint(_LivePainter old) => true;
}

/// Legend row: colour, name and the current value gliding.
class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.series, this.unit = '', this.decimals = 1});
  final List<ChartSeries> series;
  final String unit;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 16, runSpacing: 8, children: [
      for (final s in series)
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: s.color, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 6),
          Text(s.name, style: TextStyles.small),
          const SizedBox(width: 6),
          if (s.values.isNotEmpty)
            AnimatedNumber(
              value: s.values.last,
              decimals: decimals,
              style: TextStyles.numberSmall,
              suffix: unit.isEmpty ? null : ' $unit',
              suffixStyle: TextStyles.numberSmall.copyWith(color: Ix.text3, fontSize: 11),
            ),
        ]),
    ]);
  }
}

/// A live chart inside a panel, with its legend.
class LiveChartPanel extends StatelessWidget {
  const LiveChartPanel({
    super.key,
    required this.title,
    required this.series,
    required this.tick,
    this.unit = '',
    this.icon,
    this.accent,
    this.height = 150,
    this.decimals = 1,
    this.trailing,
    this.panelHeight,
  });

  /// Fixed panel height; the chart then fills what is left.
  final double? panelHeight;
  final String title;
  final List<ChartSeries> series;
  final int tick;
  final String unit;
  final IconData? icon;
  final Color? accent;
  final double height;
  final int decimals;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final waiting = series.every((s) => s.values.isEmpty);
    final fixed = panelHeight != null;
    Widget chart(double h) => LiveChart(series: series, tick: tick, height: h);
    return Panel(
      title: title,
      subtitle: unit.isEmpty ? 'Live' : 'Live · $unit',
      icon: icon,
      accent: accent ?? (series.isEmpty ? Ix.coral : series.first.color),
      trailing: trailing,
      height: panelHeight,
      child: SoftSwitcher(
        child: waiting
            ? SizedBox(
                key: const ValueKey('w'),
                height: fixed ? double.infinity : height + 28,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const LoadingDots(),
                  const SizedBox(height: 10),
                  Text('Waiting for readings…', style: TextStyles.small),
                ]),
              )
            : Column(key: const ValueKey('c'), crossAxisAlignment: CrossAxisAlignment.start, children: [
                ChartLegend(series: series, unit: unit, decimals: decimals),
                const SizedBox(height: Space.md),
                if (fixed)
                  Expanded(child: LayoutBuilder(builder: (context, c) => chart(c.maxHeight)))
                else
                  chart(height),
              ]),
      ),
    );
  }
}

// ----------------------------------------------------------------- history

enum HistoryStyle { line, bars }

/// Chart for history results: draws itself in, follows the pointer with a
/// soft guide and bubble, and zooms/pans along time.
class HistoryChart extends StatefulWidget {
  const HistoryChart({
    super.key,
    required this.labels,
    required this.series,
    this.unit = '',
    this.style = HistoryStyle.line,
    this.height = 320,
  });

  final List<String> labels;
  final List<ChartSeries> series;
  final String unit;
  final HistoryStyle style;
  final double height;

  @override
  State<HistoryChart> createState() => HistoryChartState();
}

class HistoryChartState extends State<HistoryChart> with TickerProviderStateMixin {
  late final AnimationController _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  late final AnimationController _view = AnimationController(vsync: this, duration: Motion.slow, value: 1);
  var _viewFrom = (a: 0.0, b: 1.0);
  var _viewTo = (a: 0.0, b: 1.0);
  int? _hover;
  double _dragAnchor = 0;

  @override
  void initState() {
    super.initState();
    if (Reveal.skip) {
      _draw.value = 1;
    } else {
      _draw.forward();
    }
  }

  @override
  void didUpdateWidget(HistoryChart oldWidget) {
    final old = oldWidget;
    super.didUpdateWidget(old);
    if (old.series != widget.series || old.style != widget.style) {
      if (!Reveal.skip) _draw.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _draw.dispose();
    _view.dispose();
    super.dispose();
  }

  ({double a, double b}) get _window {
    final t = Motion.ease.transform(_view.value);
    return (a: ui.lerpDouble(_viewFrom.a, _viewTo.a, t)!, b: ui.lerpDouble(_viewFrom.b, _viewTo.b, t)!);
  }

  void _setWindow(double a, double b, {bool animate = true}) {
    final w = (b - a).clamp(0.08, 1.0);
    var na = a, nb = a + w;
    if (na < 0) {
      na = 0;
      nb = w;
    }
    if (nb > 1) {
      nb = 1;
      na = 1 - w;
    }
    _viewFrom = _window;
    _viewTo = (a: na, b: nb);
    if (animate) {
      _view.forward(from: 0);
    } else {
      _view.value = 1;
      _viewFrom = _viewTo;
      setState(() {});
    }
  }

  void zoomIn() {
    final w = _viewTo.b - _viewTo.a;
    final c = (_viewTo.a + _viewTo.b) / 2;
    _setWindow(c - w * 0.3, c + w * 0.3);
  }

  void zoomOut() {
    final w = _viewTo.b - _viewTo.a;
    final c = (_viewTo.a + _viewTo.b) / 2;
    _setWindow(c - w * 0.85, c + w * 0.85);
  }

  void reset() => _setWindow(0, 1);
  bool get zoomed => _viewTo.b - _viewTo.a < 0.999;

  int _indexAt(double x, Rect plot) {
    final n = widget.labels.length;
    if (n == 0) return 0;
    final w = _window;
    final f = w.a + (x - plot.left) / plot.width * (w.b - w.a);
    return (f * (n - 1)).round().clamp(0, n - 1);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(builder: (context, c) {
        final plot = Rect.fromLTWH(44, 10, c.maxWidth - 52, c.maxHeight - 40);
        return MouseRegion(
          onHover: (e) => setState(() => _hover = _indexAt(e.localPosition.dx, plot)),
          onExit: (_) => setState(() => _hover = null),
          child: GestureDetector(
            onTapDown: (d) => setState(() => _hover = _indexAt(d.localPosition.dx, plot)),
            onHorizontalDragStart: (d) {
              _dragAnchor = d.localPosition.dx;
              if (!zoomed) setState(() => _hover = _indexAt(d.localPosition.dx, plot));
            },
            onHorizontalDragUpdate: (d) {
              if (zoomed) {
                final w = _viewTo.b - _viewTo.a;
                final delta = -(d.localPosition.dx - _dragAnchor) / plot.width * w;
                _dragAnchor = d.localPosition.dx;
                _setWindow(_viewTo.a + delta, _viewTo.b + delta, animate: false);
              } else {
                setState(() => _hover = _indexAt(d.localPosition.dx, plot));
              }
            },
            child: AnimatedBuilder(
              animation: Listenable.merge([_draw, _view]),
              builder: (context, _) => CustomPaint(
                size: Size.infinite,
                painter: _HistoryPainter(
                  labels: widget.labels,
                  series: widget.series,
                  window: _window,
                  draw: _draw.value,
                  hover: _hover,
                  style: widget.style,
                  unit: widget.unit,
                  plot: plot,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _HistoryPainter extends CustomPainter {
  _HistoryPainter({
    required this.labels,
    required this.series,
    required this.window,
    required this.draw,
    required this.hover,
    required this.style,
    required this.unit,
    required this.plot,
  });

  final List<String> labels;
  final List<ChartSeries> series;
  final ({double a, double b}) window;
  final double draw;
  final int? hover;
  final HistoryStyle style;
  final String unit;
  final Rect plot;

  @override
  void paint(Canvas canvas, Size size) {
    final n = labels.length;
    if (n == 0) return;
    final r = _niceRange(series.expand((s) => s.values));
    final lo = style == HistoryStyle.bars ? math.min(0.0, r.min) : r.min;
    final span = r.max - lo;
    double y(double v) => plot.bottom - (v - lo) / span * plot.height;
    final wspan = window.b - window.a;
    final bars = style == HistoryStyle.bars;
    // Bars sit in the middle of their slot so the first and last aren't cut.
    double frac(int i) => bars ? (i + 0.5) / n : (n == 1 ? 0.5 : i / (n - 1));
    double x(int i) => plot.left + (frac(i) - window.a) / wspan * plot.width;

    final grid = Paint()
      ..color = Ix.line
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final gy = plot.top + plot.height * i / 4;
      canvas.drawLine(Offset(plot.left, gy), Offset(plot.right, gy), grid);
      final tp = TextPainter(
        text: TextSpan(text: _fmt(r.max - (r.max - lo) * i / 4, r.max - lo), style: TextStyles.numberSmall.copyWith(fontSize: 10.5, color: Ix.text3)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(plot.left - tp.width - 8, gy - tp.height / 2));
    }

    // X labels: a handful, evenly spaced across what is visible.
    final first = (window.a * (n - 1)).floor().clamp(0, n - 1);
    final last = (window.b * (n - 1)).ceil().clamp(0, n - 1);
    final visibleCount = last - first + 1;
    final step = math.max(1, (visibleCount / math.max(2, plot.width / 95)).ceil());
    for (var i = first; i <= last; i += step) {
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: TextStyles.small.copyWith(fontSize: 10.5, color: Ix.text3)),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 90);
      final px = x(i) - tp.width / 2;
      if (px < plot.left - 30 || px > plot.right) continue;
      tp.paint(canvas, Offset(px.clamp(plot.left - 20, size.width - tp.width), plot.bottom + 10));
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(plot.left - 2, 0, plot.right + 2, size.height));
    final t = Motion.ease.transform(draw);
    if (style == HistoryStyle.line) {
      canvas.clipRect(Rect.fromLTRB(plot.left - 2, 0, plot.left + (plot.width + 4) * t, size.height));
      for (var s = series.length - 1; s >= 0; s--) {
        final v = series[s].values;
        final pts = [for (var i = 0; i < v.length; i++) Offset(x(i), y(v[i]))];
        final path = _smoothPath(pts);
        final color = series[s].color;
        if (series.length <= 2) {
          final area = Path.from(path)
            ..lineTo(pts.last.dx, plot.bottom)
            ..lineTo(pts.first.dx, plot.bottom)
            ..close();
          canvas.drawPath(
            area,
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color.withValues(alpha: 0.20), color.withValues(alpha: 0)],
              ).createShader(plot),
          );
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeJoin = StrokeJoin.round
            ..color = color,
        );
        if (v.length <= 40) {
          for (final p in pts) {
            canvas.drawCircle(p, 2.6, Paint()..color = color);
          }
        }
      }
    } else {
      final slot = plot.width / (n * wspan);
      final group = slot * 0.72;
      final bw = group / series.length;
      for (var s = 0; s < series.length; s++) {
        final v = series[s].values;
        for (var i = 0; i < v.length; i++) {
          final delay = (i / math.max(1, v.length)) * 0.45;
          final bt = Motion.ease.transform(((draw - delay) / 0.55).clamp(0.0, 1.0));
          final left = x(i) - group / 2 + s * bw;
          final top = y(lo + (v[i] - lo) * bt);
          final rect = RRect.fromRectAndCorners(
            Rect.fromLTRB(left + 1, top, left + bw - 1, y(math.max(lo, 0))),
            topLeft: Radius.circular(math.min(5, bw / 2)),
            topRight: Radius.circular(math.min(5, bw / 2)),
          );
          final c = series[s].color;
          canvas.drawRRect(
            rect,
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [c, c.withValues(alpha: 0.35)],
              ).createShader(rect.outerRect),
          );
        }
      }
    }
    canvas.restore();

    // Hover guide and bubble.
    final h = hover;
    if (h != null && h < n && draw > 0.6) {
      final hx = x(h);
      if (hx >= plot.left - 1 && hx <= plot.right + 1) {
        canvas.drawLine(Offset(hx, plot.top), Offset(hx, plot.bottom), Paint()..color = Ix.lineStrong);
        for (final s in series) {
          if (h < s.values.length && style == HistoryStyle.line) {
            final p = Offset(hx, y(s.values[h]));
            canvas.drawCircle(p, 7, Paint()..color = s.color.withValues(alpha: 0.2));
            canvas.drawCircle(p, 4, Paint()..color = s.color);
          }
        }
        final spans = <InlineSpan>[
          TextSpan(text: '${labels[h]}\n', style: TextStyles.small.copyWith(color: Ix.text2, height: 1.6)),
          for (final s in series)
            if (h < s.values.length)
              TextSpan(children: [
                TextSpan(text: '• ', style: TextStyle(color: s.color, fontSize: 16, height: 1)),
                TextSpan(text: '${s.name}  ', style: TextStyles.small.copyWith(color: Ix.text2, height: 1.6)),
                TextSpan(text: '${_fmt(s.values[h])}${unit.isEmpty ? '' : ' $unit'}\n', style: TextStyles.numberSmall),
              ]),
        ];
        final tp = TextPainter(text: TextSpan(children: spans), textDirection: TextDirection.ltr)..layout(maxWidth: 220);
        const pad = 10.0;
        final bw = tp.width + pad * 2;
        final bh = tp.height + pad * 2 - 8;
        var bx = hx + 14;
        if (bx + bw > size.width) bx = hx - 14 - bw;
        final bubble = RRect.fromRectAndRadius(Rect.fromLTWH(bx, plot.top + 6, bw, bh), const Radius.circular(12));
        canvas.drawRRect(bubble.shift(const Offset(0, 6)), Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
        canvas.drawRRect(bubble, Paint()..color = Ix.panelHi);
        canvas.drawRRect(bubble, Paint()..style = PaintingStyle.stroke..color = Ix.lineStrong);
        tp.paint(canvas, Offset(bx + pad, plot.top + 6 + pad - 2));
      }
    }
  }

  @override
  bool shouldRepaint(_HistoryPainter old) => true;
}
