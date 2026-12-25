
import 'package:flutter/material.dart';
import 'package:ixora_garphs_hexabitz_mk/core/theme/app_colors.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../../../core/statics/statics.dart';
import '../../../../core/ui_helpers/responsive.dart';
import '../../models/analysis_model.dart';

class AnalysisColumnSpacing extends StatefulWidget {
  /// Creates the column chart with columns width and space change option
  ///
  ///
  final List<AnalysisModel> data;
  final List<String> columnSeriesTitle;
  final String xAxisTitle;
  final String title;
 // final double benchmark;
  const AnalysisColumnSpacing(
      {Key? key,
      required this.data,
      this.xAxisTitle = '',
      this.title = '',
   //   this.benchmark = 0,
      this.columnSeriesTitle = const ['', '', '', '']})
      : super(key: key);

  @override
  State<AnalysisColumnSpacing> createState() => _AnalysisColumnSpacingState();
}

class _AnalysisColumnSpacingState extends State<AnalysisColumnSpacing> {
  late double _columnWidth;
  late double _columnSpacing;
  List<ChartSampleData> chartData = [];
  TooltipBehavior? _tooltipBehavior;
  late ZoomPanBehavior _zoomingPanBehavior;
  late GlobalKey<SfCartesianChartState> _cartesianChartKey;

  Map<String,String> sensorUnit=<String,String>{};
/*  Future<void> addToReport() async {
    final reporting = Provider.of<Reporting>(context, listen: false);
    final List<int> imageBytes = await _readImageData();
    reporting.addChartToCurrentPdf(
        MapEntry(
          widget.title,
          imageBytes,
        ),
        context);
    if (CurrentPlatform.isMobile() || kIsWeb) {
    } else {
      await reporting.generateForCurrentPdf();
    }
  }*/

  @override
  void initState() {
    // widget.controller!.addToReport = addToReport;
    _cartesianChartKey = GlobalKey();
    _zoomingPanBehavior = ZoomPanBehavior(
        enablePanning: true,
        enableDoubleTapZooming: true,
        enablePinching: true,

        /// To enable the selection zooming here.
        enableSelectionZooming: true);
    _columnWidth = 0.8;
    _columnSpacing = 0.1;
    sensorUnit.addAll({
      "LemnaTemp": "c\u{b0}",
      "LemnaHumdity": "%",
      "Pressure": "Pa",
      "accelerometer": "m/s\u{b2}",
      "gyrometer": "deg/s",
      "light": "lux",
      "PYR": "deg",
      "ntc": "c\u{b0}",
      "obHumdity": "%",
      "JobTemp": "c\u{b0}",
      "": "",
    });

    _tooltipBehavior = TooltipBehavior(enable: true,format: "point.x : point.y (${sensorUnit[widget.xAxisTitle]})");


    for (int i = 0; i < widget.data.first.details!.length; i++) {
      List<double> yValues = [];
      for (int j = 0; j < widget.data.length; j++) {
        yValues.add(widget.data[j].details![i].value!);
      }
      chartData.add(ChartSampleData(
          x: widget.data.first.details![i].date, y: yValues));
    }


    super.initState();
  }


  Widget _zoomButton() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 7 * 50),
      padding: EdgeInsets.zero,
      decoration:  BoxDecoration(
        border: Border(
          /*   left: BorderSide(color: Colors.red, width: 3),
                right: BorderSide(color: Colors.red, width: 3),
                top: BorderSide(color: Colors.red, width: 3),*/
          bottom: BorderSide(color: AppColors.appBarColor, width: 3),
        ),
      ),
      height: 30,
      width: 7 * 50,
      child: InkWell(
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: <
              Widget>[
        SizedBox(
          width: 50,
          //  padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
          child: Tooltip(
            message: 'Zoom In',
            child: IconButton(
              padding: EdgeInsets.zero,
              icon:  Icon(Icons.add, color: AppColors.whiteRalColor),
              onPressed: () {
                _zoomingPanBehavior.zoomIn();
              },
            ),
          ),
        ),
        SizedBox(
          width: 50,
          //padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
          child: Tooltip(
            message: 'Zoom Out',
            child: IconButton(
              padding: EdgeInsets.zero,
              icon:  Icon(
                Icons.remove,
                color:AppColors.whiteRalColor,
              ),
              onPressed: () async {
                _zoomingPanBehavior.zoomOut();
              },
            ),
          ),
        ),
        SizedBox(
          width: 50,
          //padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
          child: Tooltip(
            message: 'Pan Up',
            child: IconButton(
              padding: EdgeInsets.zero,
              icon:  Icon(Icons.keyboard_arrow_up,color: AppColors.whiteRalColor),
              onPressed: () {
                _zoomingPanBehavior.panToDirection('top');
              },
            ),
          ),
        ),
        SizedBox(
          width: 50,
          // padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
          child: Tooltip(
            message: 'Pan Down',
            child: IconButton(
              padding: EdgeInsets.zero,
              icon:  Icon(Icons.keyboard_arrow_down, color: AppColors.whiteRalColor),
              onPressed: () {
                _zoomingPanBehavior.panToDirection('bottom');
              },
            ),
          ),
        ),
        SizedBox(
          width: 50,
          //  padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
          child: Tooltip(
            message: 'Pan Left',
            child: IconButton(
              padding: EdgeInsets.zero,
              icon:  Icon(Icons.keyboard_arrow_left, color: AppColors.whiteRalColor),
              onPressed: () {
                _zoomingPanBehavior.panToDirection('left');
              },
            ),
          ),
        ),
        SizedBox(
          width: 50,
          // padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
          child: Tooltip(
            message: 'Pan Right',
            child: IconButton(
              padding: EdgeInsets.zero,
              icon:  Icon(Icons.keyboard_arrow_right,color:AppColors.whiteRalColor),
              onPressed: () {
                _zoomingPanBehavior.panToDirection('right');
              },
            ),
          ),
        ),
        SizedBox(
          width: 50,
          // padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
          child: Tooltip(
            message: 'Reset',
            child: IconButton(
              padding: EdgeInsets.zero,
              icon:  Icon(Icons.refresh, color: AppColors.whiteRalColor),
              onPressed: () {
                _zoomingPanBehavior.reset();
              },
            ),
          ),
        ),
      ])),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start, children: [
        _buildSpacingColumnChart(),
           _zoomButton()
    ]);
  }

  ///Get the cartesian chart widget
  SfCartesianChart _buildSpacingColumnChart() {
    return SfCartesianChart(
      key: _cartesianChartKey,
      title: ChartTitle(
          text: widget.title,
          textStyle: TextStyle(
              color: AppColors.whiteRalColor,
              fontSize: Responsive.isMobile(context)
                  ? 12
                  : 14,
              fontStyle: FontStyle.normal,
              fontWeight: FontWeight.bold)),
      zoomPanBehavior: _zoomingPanBehavior,
      plotAreaBorderWidth: 0,
      // title: ChartTitle(text: 'Meters Consumption in the last 24 hours'),
      primaryXAxis: CategoryAxis(
        majorGridLines: const MajorGridLines(width: 0),
     //   minimum: 0,
        axisLine:  AxisLine(width: 2,color: AppColors.whiteRalColor),
       //   minorTickLines:MinorTickLines(width: 2,color:Colors.red,size: 100 )
        majorTickLines: const MajorTickLines(width: 3),
        edgeLabelPlacement: EdgeLabelPlacement.shift

      ),
      primaryYAxis: NumericAxis(
/*          plotBands: <PlotBand>[
            PlotBand(
                verticalTextPadding: '1%',
                horizontalTextPadding: '1%',
                shouldRenderAboveSeries: true,
                text: 'Benchmark',
                horizontalTextAlignment: TextAnchor.start,
                textAngle: 0,
                // verticalTextAlignment: TextAnchor.start,
                start: widget.benchmark,
                end: widget.benchmark,
                textStyle: const TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
                borderColor: Colors.red,
                borderWidth: 2)
          ],*/
        //  minimum: 0,
          //interval: 4,
          axisLine:  AxisLine(width: 2,color: AppColors.whiteRalColor),
          majorTickLines: const MajorTickLines(size: 0)),
      series: _getDefaultColumn(),

      legend: Legend(
          isVisible: widget.columnSeriesTitle.length == 1 ? false : true,
          position: LegendPosition.auto,
          textStyle: TextStyle(
              color: AppColors.appBarColor, fontWeight: FontWeight.bold)
      ),
      tooltipBehavior: _tooltipBehavior,
    );
  }

  ///Get the column series
  List<ColumnSeries<ChartSampleData, String>> _getDefaultColumn() {
    return <ColumnSeries<ChartSampleData, String>>[
      for (int i = 0; i < widget.data.length; i++)
        ColumnSeries<ChartSampleData, String>(

            /// To apply the column width here.
            width: _columnWidth,

            /// To apply the spacing betweeen to two columns here.
            spacing: _columnSpacing,
            dataSource: chartData,
            color: Statics.materialColors[i % Statics.materialColors.length],
            xValueMapper: (ChartSampleData sales, _) => sales.x as String,
            yValueMapper: (ChartSampleData sales, _) => sales.y?[i] ?? 0,
            name: widget.columnSeriesTitle[i]),
    ];
  }

  @override
  void dispose() {
    chartData.clear();
    super.dispose();
  }
}

///Chart sample data
class ChartSampleData {
  /// Holds the datapoint values like x, y, etc.,
  ChartSampleData(
      {this.x,
      this.y,
      this.xValue,
      this.yValue,
      this.secondSeriesYValue,
      this.thirdSeriesYValue,
      this.pointColor,
      this.size,
      this.text,
      this.open,
      this.close,
      this.low,
      this.high,
      this.volume});

  /// Holds x value of the datapoint
  final dynamic x;

  /// Holds y value of the datapoint
  final List<num>? y;

  /// Holds x value of the datapoint
  final dynamic xValue;

  /// Holds y value of the datapoint
  final num? yValue;

  /// Holds y value of the datapoint(for 2nd series)
  final num? secondSeriesYValue;

  /// Holds y value of the datapoint(for 3nd series)
  final num? thirdSeriesYValue;

  /// Holds point color of the datapoint
  final Color? pointColor;

  /// Holds size of the datapoint
  final num? size;

  /// Holds datalabel/text value mapper of the datapoint
  final String? text;

  /// Holds open value of the datapoint
  final num? open;

  /// Holds close value of the datapoint
  final num? close;

  /// Holds low value of the datapoint
  final num? low;

  /// Holds high value of the datapoint
  final num? high;

  /// Holds open value of the datapoint
  final num? volume;
}
