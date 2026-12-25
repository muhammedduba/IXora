import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:ixora_garphs_hexabitz_mk/core/di/di.dart';
import 'package:ixora_garphs_hexabitz_mk/core/services/api/api_urls.dart';
import 'package:ixora_garphs_hexabitz_mk/core/shared_widget/led_simple.dart';
import 'package:ixora_garphs_hexabitz_mk/features/dashboard/models/dashboard_model.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/settings/app_settings.dart';
import '../../../core/shared_widget/analysis_chart.dart';
import '../../../core/shared_widget/custom_border.dart';
import '../../../core/shared_widget/error_widget.dart';
import '../../../core/shared_widget/loading_screen.dart';
import '../../../core/shared_widget/side_menu.dart';
import '../../../core/shared_widget/simple_button.dart';
import '../../../core/shared_widget/simple_slider.dart';
import '../../../core/theme/app_colors.dart';
import '../blocs/dashboard_bloc/dashboard_bloc.dart';

import '../viewmodel/dashboard_viewmodel.dart';
import 'widgets/user_porfile_overlay.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      print(ApiUrls.BASE_URL_SIGNALR);
    }
    return BlocProvider(
      create: (context) => DashboardBloc()..add(FetchDashboardData()),
      child: Scaffold(
        //drawer: const SideMenu(),
        appBar: AppBar(
          backgroundColor: AppColors.appBarColor,
          title: Text(
            'Dashboard',
            style: Theme.of(context)
                .textTheme
                .headline1!
                .apply(color: AppColors.white),
          ),
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 15),
              child: InkWell(
                borderRadius: const BorderRadius.all(Radius.circular(25)),
                onTap: () {
                  showUserProfileOverlay(context);
                },
                child: Row(
                  children: [
                    const Icon(
                      Icons.account_circle,
                      size: 35,
                    ),
                    const SizedBox(
                      width: 5,
                    ),
                    Text(
                      AppSettings.clientModel!.username.toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        drawer: const SideMenu(),
        body: Builder(
          builder: (context) => BlocBuilder(
            buildWhen: (_, current) => (current as DashboardState).rebuild,
            bloc: BlocProvider.of<DashboardBloc>(context),
            builder: (context, state) {
              if(state is NotUpdatedAllLemnasLoaded){
                Future.delayed(const Duration(seconds: 5)).then((value) =>  BlocProvider.of<DashboardBloc>(
                    context)
                    .add(FetchDashboardData()));
                return const LoadingScreen(fontSize: 20,text: "The lemnas is being updated ,Please wait for a while",);

              }
             else if (state is DashboardLoading) {
                return const LoadingScreen();
              } else if (state is DashboardLoaded) {
                return DashboardView(
                  dashBoardControl: state.dashBoardControl ??
                      DashBoardControl(pwmMotor1: 0, pwmMotor2: 0, valve: 0),
                );
              } else if (state is DashboardLoadError) {
                return SimpleErrorWidget(
                  type: state.error.errorType,
                  body: state.error.msg,
                  canClose: false,
                  tryAgainFunction: () {
                    BlocProvider.of<DashboardBloc>(context)
                        .add(FetchDashboardData());
                  },
                );
              }
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
  }
}

class DashboardView extends StatefulWidget {
  final DashBoardControl dashBoardControl;

  const DashboardView({Key? key, required this.dashBoardControl})
      : super(key: key);

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final DashBoardViewModelTem _viewModelTem = instance<DashBoardViewModelTem>();
  double _pwmMotor1 = 0.0;
  double _pwmMotor2 = 0.0;
  double _valve = 0.0;

  final DateFormat _format = DateFormat(' dd/MM/y - HH:mm:ss');

  @override
  void dispose() {
    _viewModelTem.dispose();
    super.dispose();
  }

  void createExcelFile() async {
    var jungfrauData = _viewModelTem.receivedJungfrauData;
    Excel excel = Excel.createExcel();
    String jungfrauSheet = 'Jungfrau';
    excel.setDefaultSheet(jungfrauSheet);
    excel.insertRowIterables(
        jungfrauSheet,
        [
          'Time Stamp',
          'ntc1',
          'ntc2',
          'ntc3',
          'ntc4',
          'oBHumidity',
          'oBTemp',
          'waterSwitch'
        ],
        0);
    for (int i = 0; i < jungfrauData.length; i++) {
      excel.insertRowIterables(
          jungfrauSheet,
          [
            jungfrauData[i].timeStamp,
            jungfrauData[i].ntc1,
            jungfrauData[i].ntc2,
            jungfrauData[i].ntc3,
            jungfrauData[i].ntc4,
            jungfrauData[i].oBHumidity,
            jungfrauData[i].oBTemp,
            jungfrauData[i].waterSwitch,
          ],
          i + 1);
    }

    excel.delete('Sheet1');
    List<int> fileBytes = excel.save(fileName: 'Jungfrau excel.xlsx') ?? [];
    var xfile = XFile.fromData(Uint8List.fromList(fileBytes));
    await Share.shareXFiles([xfile]);
    // _saveExcelFile(userName, testName, fileBytes, context);
  }

  @override
  void initState() {
    _viewModelTem.start();
    _pwmMotor1 = widget.dashBoardControl.pwmMotor1?.toDouble() ?? 0.0;
    _pwmMotor2 = widget.dashBoardControl.pwmMotor2?.toDouble() ?? 0.0;
    _valve = widget.dashBoardControl.valve?.toDouble() ?? 0.0;
    super.initState();

    _viewModelTem.outValveShouldWork.listen((event) {
      if(event){
        _viewModelTem.setValve(0);
        _valve = 0;
        _setDate();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 0.0, left: 8, right: 8),
      child: ListView(
        //mainAxisAlignment: MainAxisAlignment.start,
        shrinkWrap: true,
        padding: const EdgeInsets.only(top: 20.0),
        children: [
          SizedBox(
            height: 400,
            child: Row(
              children: [
                Expanded(
                  child: CustomBorder(
                    title: "Control",
                    child: Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: BlocBuilder(
                            bloc: BlocProvider.of<DashboardBloc>(context),
                          builder: (context, state) {
                            if (state is DashboardLoadError) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8),
                                child: SimpleErrorWidget(
                                  type: state.error.errorType,
                                  body: state.error.msg,
                                  backgroundColor:
                                  Colors.transparent,
                                  textColor: Colors.redAccent,
                                  canClose: false,
                                  tryAgainFunction: (){
                                    _setDate();
                                  },
                                ),
                              );
                            }
                            return Column(
                              children: [
                                SimpleSlider(
                                    title: 'PWM Motor 1',
                                    intiValue:
                                        widget.dashBoardControl.pwmMotor1 ?? 0,
                                    onChange: (value) {
                                      _viewModelTem.setPWMMotor1(value);
                                      _pwmMotor1 = value;
                                    }),
                                SimpleSlider(
                                    title: 'PWM Motor 2',
                                    intiValue:
                                        widget.dashBoardControl.pwmMotor2 ?? 0,
                                    onChange: (value) {
                                      _viewModelTem.setPWMMotor2(value);
                                      _pwmMotor2 = value;
                                    }),
                                StreamBuilder<bool>(
                                  stream: _viewModelTem.outValveShouldWork,
                                  builder: (context, snapshot) {
                                    bool enable=!(snapshot.data??false);
                                    return SimpleSlider(
                                      enable: enable,
                                        title: 'Valve',
                                        intiValue:enable? widget.dashBoardControl.valve ?? 0:0 ,
                                        onChange: (value) {
                                          _viewModelTem.setValve(value);
                                          _valve = value;
                                        });
                                  }
                                ),
                                const SizedBox(
                                  height: 20,
                                ),
                                SizedBox(
                                  height: 40,
                                  width: 150,
                                  child: BlocBuilder(
                                      bloc: BlocProvider.of<DashboardBloc>(context),
                                      builder: (context, state) {
                                        if (state is DashboardLoading) {
                                          return const LoadingScreen(
                                            withText: false,
                                          );
                                        } /*else if (state is DashboardLoadError) {
                                          return ListView(
                                            shrinkWrap: true,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.symmetric(
                                                    vertical: 8),
                                                child: SimpleErrorWidget(
                                                  type: state.error.errorType,
                                                  body: state.error.msg,
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  textColor: Colors.redAccent,
                                                  canClose: false,
                                                ),
                                              ),
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: _getControlButton())
                                            ],
                                          );
                                        }*/ else {
                                          return _getControlButton();
                                        }
                                      }),
                                ),
                              ],
                            );
                          }
                        )),
                  ),
                ),
                //
                const Expanded(
                  child: CustomBorder(
                    title: "NTC (c\u{b0})",
                    nodePosition: NodePosition.left,
                    child: Padding(
                      padding: EdgeInsets.only(top: 20.0, bottom: 10),
                      child: AnalysisChart(seriesColors: [
                        6,
                        7,
                        10,
                        12
                      ], columnSeriesTitle: [
                        'NTC1',
                        'NTC2',
                        'NTC3',
                        'NTC4'
                      ], graphDataType: [
                        GraphDataType.ntc1,
                        GraphDataType.ntc2,
                        GraphDataType.ntc3,
                        GraphDataType.ntc4
                      ]),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 200,
            child: Row(
              children: const [
                Expanded(
                  child: CustomBorder(
                    title: "Jungfrau Temperature (c\u{b0})",
                    nodePosition: NodePosition.top,
                    child: Padding(
                      padding: EdgeInsets.only(top: 20.0, bottom: 10),
                      child: AnalysisChart(
                          columnSeriesTitle: ['Jungfrau Temperature'],
                          graphDataType: [GraphDataType.jungfrauTemperature]),
                    ),
                  ),
                ),
                Expanded(
                    child: CustomBorder(
                        title: "Water Switch",
                        nodePosition: NodePosition.top,
                        child: Center(child: LedContainer()))),

/*                Expanded(
                  child: CustomBorder(
                    title: "Water switch",
                    nodePosition: NodePosition.top,
                    child: Padding(
                      padding: EdgeInsets.only(top: 20.0, bottom: 10),
                      child: AnalysisChart(seriesColors: [
                        10,
                        12,
                        15,
                      ], columnSeriesTitle: [
                        'Water',
                      ], graphDataType: [
                        GraphDataType.water,
                      ]),
                    ),
                  ),
                ),*/

                Expanded(
                  child: CustomBorder(
                    title: "Jungfrau Humidity (%)",
                    nodePosition: NodePosition.top,
                    child: Padding(
                      padding: EdgeInsets.only(top: 20.0, bottom: 10),
                      child: AnalysisChart(
                          seriesColors: [3],
                          columnSeriesTitle: ['Jungfrau Humidity'],
                          graphDataType: [GraphDataType.jungfrauHumidity]),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 60,
            //width: 200,
            child: Padding(
              padding: EdgeInsets.zero,
              child: SizedBox(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    StreamBuilder<DashboardModel>(
                        stream: _viewModelTem.outAreGraphsData,
                        builder: (context, snapshot) {
                          String versionNumber = "Version Number:";
                          if (snapshot.data != null) {
                       /*     if(snapshot.data!.timeStamp!=null) {
                              print(
                                "Server Time: ${_format.format(DateTime.parse((snapshot.data!.timeStamp!).split('+')[0]))}----Client Time: ${_format.format(DateTime.now())} ");
                            }*/
                            versionNumber =
                                '$versionNumber ${snapshot.data?.versionNumber ?? ""}';
                          //  print(snapshot.data?.timeStamp);
                          }
                          return Text(
                            versionNumber,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          );
                        }),
                    SizedBox(
                      height: 50,
                      width: 50,
                      child: Tooltip(
                        message: 'Save Excel File',
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.excelGreen,
                              padding: EdgeInsets.zero),
                          onPressed: () {
                            createExcelFile();
                          },
                          child: const Icon(FontAwesomeIcons.fileExcel),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
/*          SizedBox(
            height: 200,
            child: Row(
              children: const [
                 Expanded(
                  child: CustomBorder(
                    nodePosition: NodePosition.top,
                    title: "Lemna Temperature (c\u{b0})",
                    child: Padding(
                      padding: EdgeInsets.only(top: 20.0, bottom: 10),
                      child: AnalysisChart(
                          seriesColors: [4],
                          columnSeriesTitle: ['Temperature'],
                          graphDataType: [GraphDataType.lemnaTemperature]),
                    ),
                  ),
                ),
                Expanded(
                  child: CustomBorder(
                    title: "Lemna Pressure (Pa)",
                    nodePosition: NodePosition.top,
                    child: Padding(
                      padding: EdgeInsets.only(top: 20.0, bottom: 10),
                      child: AnalysisChart(
                          seriesColors: [2],
                          columnSeriesTitle: ['Lemna Pressure'],
                          graphDataType: [GraphDataType.lemnaPressure]),
                    ),
                  ),
                ),
                Expanded(
                  child: CustomBorder(
                    title: "Lemna Humidity (%)",
                    nodePosition: NodePosition.top,
                    child: Padding(
                      padding: EdgeInsets.only(top: 20.0, bottom: 10),
                      child: AnalysisChart(
                          seriesColors: [1],
                          columnSeriesTitle: ['Humidity'],
                          graphDataType: [GraphDataType.lemnaHumidity]),
                    ),
                  ),
                ),

              ],
            ),
          ),
          SizedBox(
            height: 200,
            child: Row(
              children: const [
                Expanded(
                  child: CustomBorder(
                    title: "Accelerometer (m/s\u{b2})",
                    nodePosition: NodePosition.top,
                    child: Padding(
                      padding: EdgeInsets.only(top: 20.0, bottom: 10),
                      child: AnalysisChart(seriesColors: [
                        0,
                        1,
                        2
                      ], columnSeriesTitle: [
                        'x',
                        'y',
                        'z'
                      ], graphDataType: [
                        GraphDataType.accelerometerX,
                        GraphDataType.accelerometerY,
                        GraphDataType.accelerometerZ
                      ]),
                    ),
                  ),
                ),
                Expanded(
                  child: CustomBorder(
                    title: "Gyrometer",
                    nodePosition: NodePosition.top,
                    child: Padding(
                      padding: EdgeInsets.only(top: 20.0, bottom: 10),
                      child: AnalysisChart(seriesColors: [
                        3,
                        4,
                        5
                      ], columnSeriesTitle: [
                        'x',
                        'y',
                        'z'
                      ], graphDataType: [
                        GraphDataType.gyrometerX,
                        GraphDataType.gyrometerY,
                        GraphDataType.gyrometerZ
                      ]),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 200,
            child: Row(
              children: const [
                Expanded(
                  child: CustomBorder(
                    title: "Pitch , Yaw & Roll",
                    nodePosition: NodePosition.top,
                    child: Padding(
                      padding: EdgeInsets.only(top: 20.0, bottom: 10),
                      child: AnalysisChart(seriesColors: [
                        10,
                        12,
                        15,
                      ], columnSeriesTitle: [
                        'Pitch',
                        'Yaw',
                        'Roll'
                      ], graphDataType: [
                        GraphDataType.pitch,
                        GraphDataType.yaw,
                        GraphDataType.roll
                      ]),
                    ),
                  ),
                ),
                Expanded(
                  child: CustomBorder(
                    title: "Light Sensor",
                    nodePosition: NodePosition.top,
                    child: Padding(
                      padding: EdgeInsets.only(top: 20.0, bottom: 10),
                      child: AnalysisChart(seriesColors: [
                        6,
                        14,
                        8
                      ], columnSeriesTitle: [
                        'red',
                        'blue',
                        'green'
                      ], graphDataType: [
                        GraphDataType.lightSensorRed,
                        GraphDataType.lightSensorBlue,
                        GraphDataType.lightSensorGreen
                      ]),
                    ),
                  ),
                ),

              ],
            ),
          )*/
        ],
      ),
    );
  }

  Widget _getControlButton() {
    return StreamBuilder<bool>(
        stream: _viewModelTem.outAreAllInputsValid,
        builder: (context, snapshot) {
          return SimpleButton(
            onPressed: (snapshot.data ?? false)
                ? () {
              _setDate();
                  }
                : null,
            backgroundColor: AppColors.accentColor,
            title: "Save",
          );
        });
  }

  _setDate(){
    _viewModelTem.save();
    BlocProvider.of<DashboardBloc>(context).add(
        SetDashboardData(
            dashBoardControl: DashBoardControl(
                pwmMotor1: _pwmMotor1.toInt(),
                pwmMotor2: _pwmMotor2.toInt(),
                valve: _valve.toInt())));
  }
}
