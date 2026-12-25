

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ixora_garphs_hexabitz_mk/features/analysis/blocs/analysis_bloc/analysis_bloc.dart';
import 'package:ixora_garphs_hexabitz_mk/features/analysis/viewmodel/analysis_viewmodel.dart';
import 'package:ixora_garphs_hexabitz_mk/features/analysis/views/widgets/analysis_column_chart.dart';
import 'package:ixora_garphs_hexabitz_mk/features/analysis/views/widgets/analysis_drop_down.dart';

import '../../../core/di/di.dart';
import '../../../core/shared_widget/error_widget.dart';
import '../../../core/shared_widget/loading_screen.dart';
import '../../../core/shared_widget/side_menu.dart';
import '../../../core/shared_widget/simple_button.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui_helpers/responsive.dart';
import '../../dashboard/views/widgets/simple_data_time_picker.dart';
import '../models/analysis_model.dart';

class AnalysisPage extends StatelessWidget {
  const AnalysisPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const SideMenu(),
      appBar: AppBar(
        backgroundColor: AppColors.appBarColor,
        title: Text(
          'Analysis',
          style: Theme.of(context)
              .textTheme
              .headline1!
              .apply(color: AppColors.white),
        ),
        centerTitle: true,
      ),
      body: BlocProvider(
        create: (context) => AnalysisBloc()..add(FetchAnalysisData()),
        child: Builder(
          builder: (context) => BlocBuilder(
            buildWhen: (_, current) => (current as AnalysisState).rebuild,
            bloc: BlocProvider.of<AnalysisBloc>(context),
            builder: (context, state) {
              if (state is AnalysisLoading) {
                return const LoadingScreen();
              } else if (state is AnalysisLoaded) {
                return AnalysisView(
                  lemnasId: state.lemnasId,
                );
              } else if (state is AnalysisLoadError) {
                return SimpleErrorWidget(
                  type: state.error.errorType,
                  body: state.error.msg,
                  canClose: false,
                  tryAgainFunction: () {
                    BlocProvider.of<AnalysisBloc>(context)
                        .add(FetchAnalysisData());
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
}

class AnalysisView extends StatefulWidget {
  final List<int> lemnasId;

  const AnalysisView({Key? key, required this.lemnasId}) : super(key: key);

  @override
  State<AnalysisView> createState() => _AnalysisViewState();
}

class _AnalysisViewState extends State<AnalysisView> {
  final AnalysisViewModelTem _viewModelTem = instance<AnalysisViewModelTem>();


  bool enableEndDateTime = false;
  bool enableDateGroup = false;
  DateTime startDateTime = DateTime.now();
  DateTime endDateTime = DateTime.now();
  TextEditingController endDateTimeTextEditingController =
      TextEditingController();
  TextEditingController startDateTimeTextEditingController =
      TextEditingController();



  Map<String, int> lemnasId = <String, int>{};
  Map<String, int> dataGroup = <String, int>{};
  Map<String, int> groupBy = <String, int>{};
  Map<String, String> sensorName = <String, String>{};
  List<String> sensorsList = [];
  List<String> dateGroupList = [];




  @override
  void initState() {
    for (int i = 1; i <= widget.lemnasId.length; i++) {
      lemnasId.addAll({"lemna ${ widget.lemnasId[i - 1]}": widget.lemnasId[i - 1]});
    }
    dataGroup.addAll(
        {"Minute": 1, "Hour": 2, "Day": 3, "Week": 4, "Month": 5, "Year": 6});

    groupBy.addAll({"Min": 1, "Max": 2, "Avg": 3});

    sensorName.addAll({
      "NTC": "ntc",
      "Jungfrau Humidity": "obHumdity",
      "Jungfrau Temperature": "obTemp",
      "Lemna Temperature": "LemnaTemp",
      "Lemna Humidity": "LemnaHumdity",
      "Lemna pressure": "Pressure",
      "Accelerometer": "accelerometer",
      "Gyrometer": "gyrometer",
      "Pitch , Yaw & Roll": "PYR",
      "Light Sensor": "light"
    });

/*    sensorName.addAll({
      "NTC1": "ntC1", "NTC2": "ntC2", "NTC3":"ntC3", "NTC4":"ntC4", "Jungfrau Humidity":"obHumdity"
      , "Jungfrau Temperature":"obTemp",
      "Lemna Temperature":"LemnaTemp", "Lemna Humid":"LemnaHumdity", "Lemna pressure":"Pressure"
      ,"Accelerometer X":"Accx",
      "Accelerometer Y":"Accy", "Accelerometer Z":"Accz","Gyrometer X":"Gryx", "Gyrometer Y":"Gryy",
      "Gyrometer Z":"Gryz","Pitch":"pitch", "Yaw":"Yaw",
      "Roll":"Roll","Light Sensor (Red)":"LightRed", "Light Sensor (Blue)":"LightBlue", "Light Sensor (Green)":"LightGreen",
    });*/
    sensorsList = sensorName.keys.toList();
    dateGroupList = dataGroup.keys.toList();
    super.initState();
  }

  List<Widget> _getGraphControl() {
    return [
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StreamBuilder<List<String>>(
                stream: _viewModelTem.outputSensorList,
                builder: (context, snapshot) {
                  sensorsList = sensorName.keys.toList();
                  sensorsList.removeRange(0, 3);
                  if (snapshot.data != null) {
                    sensorsList.clear();
                    sensorsList.addAll( snapshot.data ?? sensorName.keys.toList());
                  }

                  return AnalysisDropDown(
                    onSelected: (value) {
                      _viewModelTem.setSensorName(sensorName[value] ?? "Yaw");
                    },
                    defaultText: 'Select Sensor...',
                    label: "Sensor Name",
                    items: sensorsList,
                    dropDownType: DropDownType.sensorName,
                  );
                }),
            StreamBuilder<bool>(
                stream: _viewModelTem.outputIsJungfrau,
                builder: (context, snapshot) {
                  bool isJungfrau = false;
                  if (snapshot.data != null) {
                    isJungfrau = snapshot.data ?? false;
                  }
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: CheckboxListTile(
                          dense: true,

                          title: Transform.translate(
                              offset: const Offset(-20, 0),
                              child: Text(
                                "Jungfrau ?",
                                style:
                                    TextStyle(color: AppColors.whiteRalColor),
                              )),
                          visualDensity:
                              const VisualDensity(horizontal: -4, vertical: -4),
                          value: isJungfrau,
                          contentPadding: EdgeInsets.zero,
                          onChanged: (newValue) {
                            _viewModelTem.setJungfrau(newValue ?? false);
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                          //  <-- leading Checkbox
                          checkboxShape: const RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(1.0)),
                          ),
                        ),
                      ),
                      AnalysisDropDown(
                        // stream: stream,
                        onSelected: (value) {
                          _viewModelTem.setLemnaId(
                              lemnasId[value] ?? lemnasId.values.first);
                        },
                        enable: !isJungfrau,
                        defaultText: 'Select Lemna...',
                        // label: "Lemna",
                        items: lemnasId.keys.toList(),
                        dropDownType: DropDownType.lemna,
                      ),
                    ],
                  );
                }),
            AnalysisDropDown(
              // stream: stream,
              onSelected: (value) {
                // print(value);
                _viewModelTem
                    .setGroupBy(groupBy[value] ?? groupBy.values.first);
              },
              defaultText: 'Select the group...',
              label: "Group By",
              items: groupBy.keys.toList(),
              dropDownType: DropDownType.groupBy,
            ),
            //AppSettings.userType == 1 ?

            /*: (!Responsive.isMobile(context))
                            ? getCharButtons()
                            : const SizedBox()*/
          ],
        ),
      ),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SimpleDataTimePicker(
              textEditingController: startDateTimeTextEditingController,
              onSelected: (value) {
                if (value != null) {
                 // startDate = value.toIso8601String();
                  startDateTime = value;
                  enableEndDateTime = true;
                  endDateTime = value.add(const Duration(days: 1));
                  endDateTimeTextEditingController.clear();
                  _viewModelTem.setStartDate(value);
                }

                setState(() {});
              },
              defaultText: 'Select Start Date-Time...',
              label: "Start Date-Time",
              startDatetime: DateTime(2022),
              endDatetime: DateTime(2050),

              //isCentered: false,
              // defaultText: "Choose category",
            ),
            SimpleDataTimePicker(
              onSelected: (value) {
                // print(value);
                if (value != null) {
                 // endDate = value.toIso8601String();
                  endDateTime = value;
                  enableDateGroup = true;
                  _viewModelTem.setEndDate(value);
                }
                setState(() {});
              },
              defaultText: 'Select End Date-Time...',
              label: "End Date-Time",
              startDatetime: startDateTime,
              endDatetime: DateTime(2050),
              initialDate: startDateTime,
              enable: enableEndDateTime,
              textEditingController: endDateTimeTextEditingController,
              //isCentered: false,
              // defaultText: "Choose category",
            ),
            const SizedBox(
              height: 0,
            ),
            StreamBuilder<List<String>>(
                stream: _viewModelTem.outputGroupTypeList,
                builder: (context, snapshot) {
                  List<String> dateGroupItems = [];
                  if (snapshot.data != null) {
                    dateGroupItems.addAll(snapshot.data?.toList() ?? []);
                  }
               //   print(snapshot.data);
                  return Builder(builder: (context) {
                    return AnalysisDropDown(
                      // stream: stream,
                      enable: dateGroupItems.isNotEmpty,
                      onSelected: (value) {
                        // print(value);
                        // dateIDGroup = getDateIdGroup(value);
                        // setState(() {});
                        _viewModelTem.setDataGroup(value);
                      },
                      defaultText: 'Select date type...',
                      label: "Date Group",
                      //isCentered: false,
                      // defaultText: "Choose category",
                      items: dateGroupItems.toList(),
                      dropDownType: DropDownType.groupBy,
                    );
                  });
                }),

            /*(AppSettings.userType == 1 ||
                            Responsive.isMobile(context))
                        ? Flexible(
                            fit: FlexFit.tight,
                            flex: 1,
                            child: getCharButtons(),
                          )
                        : const SizedBox(),*/
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    //final Size _size = MediaQuery.of(context).size;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Responsive.isMobile(context)
              ? SizedBox(
               height: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                    children: _getGraphControl(),
                  ),
              )
              : Row(
                  children: _getGraphControl(),
                ),
          const SizedBox(height: 8,),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: BlocBuilder(
                      bloc: BlocProvider.of<AnalysisBloc>(context),
                      builder: (context, state) {
                        if (state is AnalysisLoading) {
                          return const SizedBox(
                            height: 50,
                            width: 100,
                            child: LoadingScreen(
                              withText: false,
                            ),
                          );
                        } else if (state is AnalysisLoadError) {
                          return ListView(
                            shrinkWrap: true,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: SimpleErrorWidget(
                                  type: state.error.errorType,
                                  body: state.error.msg,
                                  backgroundColor: Colors.transparent,
                                  textColor: Colors.redAccent,
                                  canClose: false,
                                ),
                              ),
                              Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: getCharButtons())
                            ],
                          );
                        } else {
                          return getCharButtons();
                        }
                      }),
          ),
          SizedBox(
              height: 400,
            width: MediaQuery.of(context).size.width,
            child: BlocBuilder(
                bloc: BlocProvider.of<AnalysisBloc>(context),
                builder: (context, state) {
                  if (state is AnalysisLoading) {
                    return const LoadingScreen();
                  } else if (state is AnalysisLoadError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: SimpleErrorWidget(
                        type: state.error.errorType,
                        body: state.error.msg,
                        backgroundColor: Colors.transparent,
                        textColor: Colors.redAccent,
                        canClose: false,
                      ),
                    );
                  } else if (state is SensorAnalysisLoaded) {
                    List<String> columnSeriesTitle = [];

                    for (AnalysisModel element
                    in state.analysisModel??[]) {
                        columnSeriesTitle
                            .add(element.sensorName??'');


                    }
                    return SizedBox(
                      height: 400,
                      child: AnalysisColumnSpacing(
                        title: state.analysisModel?.first.graphName ?? "",
                        data: state.analysisModel ?? [],
                        columnSeriesTitle: columnSeriesTitle.toList(),
                        xAxisTitle: _viewModelTem.getGraphInfo().sensorName?? "ntc",
                      ),
                    );
                  } else {
                    return const SizedBox();
                  }
                }),
          ),
/*          Responsive(
            mobile: ConsumptionScreenGridView(
              crossAxisCount: _size.width < 650 ? 1 : 2,
              childAspectRatio: _size.width < 650 ? 4 : 3,
            ),
            tablet: ConsumptionScreenGridView(),
            desktop: ConsumptionScreenGridView(
              childAspectRatio: _size.width < 1400 ? 4 : 3,
            ),
          ),*/
        ],
      ),
    );
  }

  @override
  void dispose() {
    _viewModelTem.dispose();

    super.dispose();
  }

  Widget getCharButtons() {
    return StreamBuilder<bool>(
        stream: _viewModelTem.outputAreAllInputsValid,
        builder: (context, snapshot) {
          return SimpleButton(
            onPressed: (snapshot.data ?? false)
                ? () {
                    BlocProvider.of<AnalysisBloc>(context).add(
                        FetchSensorAnalysisData(
                            graphInfo: _viewModelTem.getGraphInfo()));
                  }
                : null,
            backgroundColor: AppColors.accentColor,
            title: "   View Data   ",
          );
        });
  }

}
