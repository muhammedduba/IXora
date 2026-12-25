import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:ixora_garphs_hexabitz_mk/core/routes/routes.dart';
import 'package:ixora_garphs_hexabitz_mk/core/shared_widget/simple_button.dart';
import 'package:ixora_garphs_hexabitz_mk/features/lemnas/models/lemna_model.dart';
import 'package:ixora_garphs_hexabitz_mk/features/lemnas/viewmodel/lemna_viewmodel.dart';
import 'package:ixora_garphs_hexabitz_mk/features/readings/models/readings_model.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/di/di.dart';
import '../../../core/shared_widget/analysis_chart.dart';
import '../../../core/shared_widget/custom_border.dart';
import '../../../core/shared_widget/loading_screen.dart';
import '../../../core/shared_widget/side_menu.dart';
import '../../../core/shared_widget/simple_drop_down.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utilities/utilities.dart';
import '../blocs/lemnas_bloc/lemnas_bloc.dart';
import 'package:excel/excel.dart';
import 'package:flutter_dialogs/flutter_dialogs.dart';

class LemnaPage extends StatefulWidget {
  const LemnaPage({Key? key}) : super(key: key);

  @override
  State<LemnaPage> createState() => _LemnaPageState();
}

class _LemnaPageState extends State<LemnaPage> {
  final LemnaViewModelTem _viewModelTem = instance<LemnaViewModelTem>();

  final DateFormat _format = DateFormat(' dd/MM/y - kk:mm:ss');

  @override
  void initState() {
    _viewModelTem.start();
    super.initState();
  }

  @override
  void dispose() {
    _viewModelTem.dispose();
    super.dispose();
  }

  Map<int?, List<LemnaDataModel>> _processData(
      List<LemnaDataModel> readings, int lemnasCount) {
    // deferent methode to create the map
    // Map<int?, List<LemnaDataModel>> receivedLemnasData = readings.fold(
    //     <int, List<LemnaDataModel>>{},
    //     (Map<int?, List<LemnaDataModel>> map, item) =>
    //         map..update(item.id, (_) => [], ifAbsent: () => []));

    // for (var i = 0; i < readings.length; i++) {
    //   if (i == 0) {
    //     receivedLemnasData.addEntries(
    //         <int?, List<LemnaDataModel>>{readings[i].id: []}.entries);
    //   } else {
    //     if (!receivedLemnasData.keys.toList().contains(readings[i].id)) {
    //       receivedLemnasData.addEntries(
    //           <int?, List<LemnaDataModel>>{readings[i].id: []}.entries);
    //     }
    //   }
    //   if (receivedLemnasData.keys.toList().length >= lemnasCount) {
    //     break;
    //   }
    // }
    Map<int?, List<LemnaDataModel>> receivedLemnasData = {};
    receivedLemnasData = {
      for (var item in readings.map((e) => e.id).toList()) item: []
    };
/*    for (var i = 0; i < readings.length; i++) {
      if (i == 0) {
        receivedLemnasData.addEntries(
            <int?, List<LemnaDataModel>>{readings[i].id: []}.entries);
      } else {
        if (!receivedLemnasData.keys.toList().contains(readings[i].id)) {
          receivedLemnasData.addEntries(
              <int?, List<LemnaDataModel>>{readings[i].id: []}.entries);
        }
      }
      if (receivedLemnasData.keys.toList().length >= lemnasCount) {
        break;
      }
    }*/
    for (var j = 0; j < readings.length; j++) {
      var lm = readings[j];
      var key =
          receivedLemnasData.keys.firstWhere((element) => element == lm.id);
      receivedLemnasData[key]!.add(lm);
    }
    return receivedLemnasData;
  }

  void createExcelFile() async {
    var data = _viewModelTem.receivedLemnasData;
    var count = _viewModelTem.lemnasCount;
    var lemnasData = _processData(data, count);
    Excel excel = Excel.createExcel();
    List<String> sheetes = [];
    List<int?> keys = lemnasData.keys.toList();
    List<List<LemnaDataModel>> values = lemnasData.values.toList();
    for (var i = 0; i < lemnasData.length; i++) {
      sheetes.add('Lemna ${keys[i]}');
    }
    for (var i = 0; i < sheetes.length; i++) {
      for (var j = 0; j < values[i].length; j++) {
        if (j == 0) {
          excel.insertRowIterables(
              sheetes[i],
              [
                'id',
                'Time Stamp',
                'temprature',
                'pressure',
                'humdity',
                'xAccelerometer',
                'yAccelerometer',
                'zAccelerometer',
                'xGyrometer',
                'yGyrometer',
                'zGyrometer',
                'pitch',
                'yaw',
                'roll',
                'lightRed',
                'lightBlue',
                'lightGreen',
              ],
              0);
        } else {
          excel.insertRowIterables(
              sheetes[i],
              [
                values[i][j].id,
                values[i][j].timeStamp,
                values[i][j].temprature,
                values[i][j].pressure,
                values[i][j].humdity,
                values[i][j].xAccelerometer,
                values[i][j].yAccelerometer,
                values[i][j].zAccelerometer,
                values[i][j].xGyrometer,
                values[i][j].yGyrometer,
                values[i][j].zGyrometer,
                values[i][j].pitch,
                values[i][j].yaw,
                values[i][j].roll,
                values[i][j].lightRed,
                values[i][j].lightBlue,
                values[i][j].lightGreen,
              ],
              j + 1);
        }
      }
    }
    excel.delete('Sheet1');
    List<int> fileBytes = excel.save(fileName: 'Lemnas excel.xlsx') ?? [];
    XFile xfile = XFile.fromData(Uint8List.fromList(fileBytes));
    await Share.shareXFiles([xfile]);
    // _saveExcelFile(userName, testName, fileBytes, context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LemnasBloc()..add(CheckIfLemnaUpdatedData()),
      child: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.appBarColor,
            title: Text(
              'Lemna',
              style: Theme.of(context)
                  .textTheme
                  .headline1!
                  .apply(color: AppColors.white),
            ),
            centerTitle: true,
          ),
          drawer: const SideMenu(),
          body: BlocBuilder(
            bloc: BlocProvider.of<LemnasBloc>(context),
            builder:(context, state) {
              if(state is NotUpdatedAllLemnasLoaded)
                {
                  Future.delayed(const Duration(seconds: 5)).then((value) =>  BlocProvider.of<LemnasBloc>(
                      context)
                      .add(CheckIfLemnaUpdatedData()));
                  return const LoadingScreen(fontSize: 20,text: "The lemnas is being updated ,Please wait for a while",);
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 0.0, left: 8, right: 8),
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(top: 20.0),
                    children: [
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 50,
                              width: 300,
                              child: CustomBorder(
                                nodePosition: NodePosition.non,
                                title: "Lemna",
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        const Expanded(
                                          flex: 20,
                                          child: SimpleDropDown(
                                            defaultText: 'Select Lemna...',
                                          ),
                                        ),
                                        BlocBuilder(
                                            bloc:
                                                BlocProvider.of<LemnasBloc>(context),
                                            builder: (ctx, state) {
                                              if (state is LemnasLoading) {
                                                return const Expanded(
                                                  flex: 5,
                                                  child: LoadingScreen(
                                                    withText: false,
                                                    dotsHeigh: 20,
                                                    dotsWidth: 50,
                                                  ),
                                                );
                                              } else if (state is LemnasLoadError) {
                                                WidgetsBinding.instance
                                                    .addPostFrameCallback((_) {
                                                  setMessage(context,
                                                      message:
                                                          "Failed to turn on the lemna LED",
                                                      isError: true);
                                                });
                                              } else if (state is LemnasLoaded) {
                                                WidgetsBinding.instance
                                                    .addPostFrameCallback((_) {
                                                  setMessage(context,
                                                      message:
                                                          "Lemna LED turn on Successfully",
                                                      isError: false);
                                                });
                                              }
                                              return Tooltip(
                                                message: "Light the lemna led",
                                                child: ElevatedButton(
                                                  style: ElevatedButton.styleFrom(
                                                    shape: CircleBorder(
                                                      side: BorderSide(
                                                          width: 2.0,
                                                          color: AppColors
                                                              .whiteRalColor),
                                                    ),
                                                    padding: const EdgeInsets.all(10),
                                                    backgroundColor:
                                                        AppColors.accentColor,
                                                  ),
                                                  onPressed: () {
                                                    BlocProvider.of<LemnasBloc>(
                                                            context)
                                                        .add(SetLemnasLed(
                                                            lemnasId: _viewModelTem
                                                                .getLemnaId()));
                                                  },
                                                  child: Container(
                                                    height: 20,
                                                    width: 20,
                                                    decoration: const BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color: Colors.transparent),
                                                  ),
                                                ),
                                              );
                                            }),
                                        //  const VerticalDivider(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 50,
                              width: 300,
                              child: CustomBorder(
                                  title: 'info',
                                  nodePosition: NodePosition.left,
                                  child: Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        SizedBox(
                                          child: StreamBuilder<LemnasModel>(
                                              stream: _viewModelTem.outData,
                                              builder: (context, snapshot) {
                                                String versionNumber =/**/
                                                    "Firmware version:";
                                                if (snapshot.data != null) {
                                               /*   if(snapshot.data!.timeStamp!=null) {
                                                    print(
                                                      "Server Time: ${_format.format(DateTime.parse((snapshot.data!.timeStamp!).split('+')[0]))}----Client Time: ${_format.format(DateTime.now())} ");
                                                  }*/
                                                  LemnaModel? lemna;
                                                  if(_viewModelTem.getLemnaId()!=-1) {
                                                    lemna  = snapshot
                                                      .data?.lemnas
                                                      ?.firstWhere((lemna) =>
                                                          lemna.lemnaId ==
                                                          _viewModelTem.getLemnaId());
                                                  }
                                                  versionNumber =
                                                      '$versionNumber ${lemna?.versionNumber ?? ''}';
                                                }
                                                return Text(
                                                  versionNumber,
                                                  style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.bold),
                                                );
                                              }),
                                        ),
/*                                  const Spacer(),
                                        SizedBox(
                                          height: 40,
                                          width: 30,
                                          child: Tooltip(
                                            message: 'Update firmware',
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                  AppColors.excelGreen,
                                                  padding: EdgeInsets.zero),
                                              onPressed: () {
                                                createExcelFile();
                                              },
                                              child: const Icon(
                                                  FontAwesomeIcons.fileArrowUp),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5,),*/
                                        SizedBox(
                                          height: 40,
                                          width: 30,
                                          child: Tooltip(
                                            message: 'Save Excel File',
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      AppColors.excelGreen,
                                                  padding: EdgeInsets.zero),
                                              onPressed: () {
                                                createExcelFile();
                                              },
                                              child: const Icon(
                                                  FontAwesomeIcons.fileExcel),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 30,
                      ),
                      SizedBox(
                        height: 200,
                        child: Row(
                          children: const [
                            Expanded(
                              child: CustomBorder(
                                nodePosition: NodePosition.non,
                                title: "Lemna Temperature (c\u{b0})",
                                child: Padding(
                                  padding: EdgeInsets.only(top: 20.0, bottom: 10),
                                  child: AnalysisChart(
                                      seriesColors: [4],
                                      columnSeriesTitle: ['Temperature'],
                                      isForLemna: true,
                                      graphDataType: [
                                        GraphDataType.lemnaTemperature
                                      ]),
                                ),
                              ),
                            ),
                            Expanded(
                              child: CustomBorder(
                                title: "Lemna Pressure (Pa)",
                                nodePosition: NodePosition.non,
                                child: Padding(
                                  padding: EdgeInsets.only(top: 20.0, bottom: 10),
                                  child: AnalysisChart(
                                      seriesColors: [2],
                                      columnSeriesTitle: ['Lemna Pressure'],
                                      isForLemna: true,
                                      graphDataType: [GraphDataType.lemnaPressure]),
                                ),
                              ),
                            ),
                            Expanded(
                              child: CustomBorder(
                                title: "Lemna Humidity (%)",
                                nodePosition: NodePosition.non,
                                child: Padding(
                                  padding: EdgeInsets.only(top: 20.0, bottom: 10),
                                  child: AnalysisChart(
                                      seriesColors: [1],
                                      columnSeriesTitle: ['Humidity'],
                                      isForLemna: true,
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
                                  child: AnalysisChart(
                                    seriesColors: [0, 1, 2],
                                    columnSeriesTitle: ['x', 'y', 'z'],
                                    graphDataType: [
                                      GraphDataType.accelerometerX,
                                      GraphDataType.accelerometerY,
                                      GraphDataType.accelerometerZ
                                    ],
                                    isForLemna: true,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: CustomBorder(
                                title: "Gyrometer (deg/s)",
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
                                  ], isForLemna: true),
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
                                title: "Pitch , Yaw & Roll (deg)",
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
                                  ], isForLemna: true),
                                ),
                              ),
                            ),
                            Expanded(
                              child: CustomBorder(
                                title: "Light Sensor (lux)",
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
                                  ], isForLemna: true),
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
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                BlocBuilder(
                                    bloc: BlocProvider.of<LemnasBloc>(context),
                                    builder: (ctx, state) {
                                      if (state is UploadFileLoading){
                                        return const SizedBox(
                                          width: 200,
                                          child: LoadingScreen(
                                            withText: false,
                                            dotsHeigh: 20,
                                            dotsWidth: 50,
                                          ),
                                        );
                                      } else if (state is UploadFileLoadError) {
                                        WidgetsBinding.instance
                                            .addPostFrameCallback((_) {
                                          setMessage(context,
                                              message: "Failed to update All lemnas",
                                              isError: true);
                                        });
                                      } else if (state is UploadFileLoadedLoaded) {
                                        WidgetsBinding.instance
                                            .addPostFrameCallback((_) {
                                          setMessage(context,
                                              message: "Updating Lemna",
                                              isError: false);
                                          BlocProvider.of<LemnasBloc>(
                                              context)
                                              .add(CheckIfLemnaUpdatedData());
                                        //  Navigator.of(context).pushReplacementNamed(AppRoutes.DASHBOARD_PAGE);
                                        });
                                      }
                                      return Tooltip(
                                        message: 'Update Lemnas',
                                        child: SimpleButton(
                                          onPressed: () {
                                            _update(context);
                                          },
                                          backgroundColor: AppColors.accentColor,
                                          justBorder: true,
                                          title: '',
                                          height: 40,
                                          child: const Text(
                                            'Update All Lemnas',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 16),
                                          ),
                                        ),
                                      );
                                    }),
                                BlocBuilder(
                                    bloc: BlocProvider.of<LemnasBloc>(context),
                                    builder: (ctx, state) {
                                      if (state is ResetAllLemnasLoading) {
                                        return const SizedBox(
                                          width: 200,
                                          child: LoadingScreen(
                                            withText: false,
                                            dotsHeigh: 20,
                                            dotsWidth: 50,
                                          ),
                                        );
                                      } else if (state is ResetAllLemnasLoadError) {
                                        WidgetsBinding.instance
                                            .addPostFrameCallback((_) {
                                          setMessage(context,
                                              message: "Failed to Reset All lemnas",
                                              isError: true);
                                        });
                                      } else if (state is ResetAllLemnasLoaded) {
                                        WidgetsBinding.instance
                                            .addPostFrameCallback((_) {
                                          setMessage(context,
                                              message: "Lemnas reset Successfully",
                                              isError: false);
                                          Navigator.of(context).pushReplacementNamed(AppRoutes.DASHBOARD_PAGE);
                                        });
                                      }
                                      return Tooltip(
                                        message: 'Reset Lemnas',
                                        child: SimpleButton(
                                          onPressed: () {
                                            showPlatformDialog(
                                              context: context,
                                              builder: (ctx) => BasicDialogAlert(
                                                title:
                                                    const Text("Reset All Lemnas?"),
                                                content: const Text(
                                                    "Action cannot be undone."),
                                                actions: <Widget>[
                                                  BasicDialogAction(
                                                    title: const Text("Cancel"),
                                                    onPressed: () {
                                                      Navigator.pop(ctx);
                                                    },
                                                  ),
                                                  BasicDialogAction(
                                                    title: const Text("Reset"),
                                                    onPressed: () {
                                                      BlocProvider.of<LemnasBloc>(
                                                              context)
                                                          .add(ResetAllLemnas(
                                                              resetAllLemnas: true));
                                                      Navigator.pop(ctx);
                                                    },
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                          backgroundColor: AppColors.accentColor,
                                          justBorder: true,
                                          title: '',
                                          height: 40,
                                          child: const Text(
                                            'Reset All Lemnas',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 16),
                                          ),
                                        ),
                                      );
                                    }),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
            ),
        );
      }),
    );
  }
   _update(BuildContext context) async {
    FilePickerResult? selectedDirectory = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        allowedExtensions: ['bin'],
        type: FileType.custom);

    if (selectedDirectory == null) {
      // User canceled the picker
      return;
    }
    final XFile response =   XFile.fromData( selectedDirectory.files[0].bytes!);
    response.path;
  if(mounted) {
  showPlatformDialog(
      context: context,
      builder: (ctx) => BasicDialogAlert(
        title:
        const Text("Do you want to update All Lemnas?"),
        content: const Text(
            "Action cannot be undone."),
        actions: <Widget>[
          BasicDialogAction(
            title: const Text("Cancel"),
            onPressed: () {
              Navigator.pop(ctx);
            },
          ),
          BasicDialogAction(
            title: const Text("Update"),
            onPressed: ()  {
              _updateFile(response,context);
                Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
}
    return selectedDirectory.files[0];
  }

  Future<void> _updateFile(XFile response, BuildContext context) async {
/*    final dio = Dio();
    List<int> c= await response.readAsBytes();
    dio.options.contentType = "multipart/form-data";
    final multiPartFile = MultipartFile.fromBytes(
      c,
      filename: "c.bin",
    );
    FormData formData = FormData.fromMap({
      "file": multiPartFile,
    });
    final responsse = await dio.post(
      "http://localhost:5000/api/Hardware/PostFirmwareFile",
      data: formData,
    );*/
    BlocProvider.of<LemnasBloc>(
        context)
        .add(SetUpdateFile(
        filename: response.name,
        fileBytes: await response.readAsBytes()));
  }
}
