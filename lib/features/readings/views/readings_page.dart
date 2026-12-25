import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ixora_garphs_hexabitz_mk/core/shared_widget/data_grid_pager.dart';
import 'package:ixora_garphs_hexabitz_mk/core/shared_widget/error_widget.dart';
import 'package:ixora_garphs_hexabitz_mk/core/shared_widget/grid_data_source.dart';
import 'package:ixora_garphs_hexabitz_mk/core/shared_widget/simple_button.dart';
import 'package:ixora_garphs_hexabitz_mk/features/analysis/models/analysis_model.dart';
import 'package:ixora_garphs_hexabitz_mk/features/readings/models/readings_model.dart';

import 'package:ixora_garphs_hexabitz_mk/features/readings/viewmodel/readings_viewmodel.dart';
import 'package:ixora_garphs_hexabitz_mk/features/readings/views/widgets/readings_dropdown.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../../../core/di/di.dart';
import '../../../core/shared_widget/custom_border.dart';
import '../../../core/shared_widget/loading_screen.dart';
import '../../../core/shared_widget/side_menu.dart';
import '../../../core/theme/app_colors.dart';
import '../blocs/readings_bloc/readings_bloc.dart';

class ReadingsPage extends StatefulWidget {
  const ReadingsPage({Key? key}) : super(key: key);

  @override
  State<ReadingsPage> createState() => _ReadingsPageState();
}

class _ReadingsPageState extends State<ReadingsPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.appBarColor,
        title: Text(
          'Readings',
          style: Theme.of(context)
              .textTheme
              .headline1!
              .apply(color: AppColors.white),
        ),
        centerTitle: true,
      ),
      drawer: const SideMenu(),
      body: BlocProvider(
        create: (context) => ReadingsBloc()..add(FetchReadingsData()),
        child: Builder(
          builder: (context) => BlocBuilder(
            buildWhen: (_, current) => (current as ReadingsState).rebuild,
            bloc: BlocProvider.of<ReadingsBloc>(context),
            builder: (context, state) {
              if (state is ReadingsLoading) {
                return const LoadingScreen();
              } else if (state is ReadingsLoaded) {
                return ReadingsView(
                  lemnasId: state.lemnasId,
                );
              } else if (state is ReadingsLoadError) {
                return SimpleErrorWidget(
                  type: state.error.errorType,
                  body: state.error.msg,
                  canClose: false,
                  tryAgainFunction: () {
                    BlocProvider.of<ReadingsBloc>(context)
                        .add(FetchReadingsData());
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

class ReadingsView extends StatefulWidget {
  ReadingsView({required this.lemnasId, super.key});
  List<int> lemnasId;

  @override
  State<ReadingsView> createState() => _ReadingsViewState();
}

class _ReadingsViewState extends State<ReadingsView> {
  final ReadingsViewModelTem _viewModelTem = instance<ReadingsViewModelTem>();
  Map<String, int> lemnasId = <String, int>{};
  late final GridDataSource _lemnasDataSource;
  late final GridDataSource _jungfrauDataSource;
  int pageIndex = 0;
  int pageCount = 10;
  late int lemnaSourceLength;
  late int jungfrauSourceLength;
  bool showLemnaPagingController = true;
  bool showJungfrauPagingController = true;
  List<LemnaDataModel> lemnaData = [];
  List<JungfrauReadingsModel> jumgfrauData = [];
  final GlobalKey<SfDataGridState> _lemnasKey = GlobalKey<SfDataGridState>();
  final GlobalKey<SfDataGridState> _jungfrauKey = GlobalKey<SfDataGridState>();

  SfDataGridTheme _buildDataGrid(SfDataGrid grid) {
    return SfDataGridTheme(
        data: SfDataGridThemeData(
            brightness: Brightness.light,
            headerHoverColor: Colors.white.withOpacity(0.3),
            headerColor: AppColors.appBarColor),
        child: grid);
  }

  void getPageCount(int count) {
    setState(() {
      pageCount = count;
    });
  }

  void getPageIndex(int index) {
    pageIndex = index;
  }

  int getsourceLenght(List<dynamic> source) {
    return source.length;
  }

  void switchAndUpdateLemnasSource(List<LemnaReadingsModel> newSourceData) {
    setState(() {
      if (newSourceData.isEmpty) {
        showLemnaPagingController = false;
      } else {
        showLemnaPagingController = true;
      }
      _lemnasDataSource.dynamicGridData = newSourceData;
      _lemnasDataSource.buildDataGridRows();
      _lemnasDataSource.updateDataGridSource();
      lemnaSourceLength = getsourceLenght(newSourceData);
    });
  }

  void switchAndUpdateJungfrauSource(
      List<JungfrauReadingsModel> newSourceData) {
    setState(() {
      if (newSourceData.isEmpty) {
        showJungfrauPagingController = false;
      } else {
        showJungfrauPagingController = true;
      }
      _jungfrauDataSource.dynamicGridData = newSourceData;
      _jungfrauDataSource.buildDataGridRows();
      _jungfrauDataSource.updateDataGridSource();
      jungfrauSourceLength = getsourceLenght(newSourceData);
    });
  }

  @override
  void initState() {
    _viewModelTem.start();
    for (int i = 1; i <= widget.lemnasId.length; i++) {
      lemnasId.addAll({"lemna $i": widget.lemnasId[i - 1]});
    }
    if (lemnaData.isEmpty) {
      showLemnaPagingController = false;
    }
    if (jumgfrauData.isEmpty) {
      showJungfrauPagingController = false;
    }
    _lemnasDataSource = GridDataSource(
        dynamicGridData: lemnaData,
        ctx: context,
        pageName: 'Readings',
        editRow: () {},
        deleteRow: () {},
        resetRow: () {});
    _jungfrauDataSource = GridDataSource(
        dynamicGridData: jumgfrauData,
        ctx: context,
        pageName: 'Readings',
        editRow: () {},
        deleteRow: () {},
        resetRow: () {});
    lemnaSourceLength = getsourceLenght(lemnaData);
    super.initState();
    jungfrauSourceLength = getsourceLenght(jumgfrauData);
    super.initState();
  }

  @override
  void dispose() {
    _viewModelTem.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: const EdgeInsets.only(top: 0.0, left: 8, right: 8),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(top: 20.0),
        children: [
          Center(
            child: SizedBox(
              height: 80,
              width: size.width * 0.55,
              child: CustomBorder(
                nodePosition: NodePosition.non,
                title: "Lemnas",
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        StreamBuilder<bool>(
                            stream: _viewModelTem.outputIsJungfrau,
                            builder: (context, snapshot) {
                              bool isJungfrau = false;
                              if (snapshot.data != null) {
                                isJungfrau = snapshot.data ?? false;
                              }
                              return Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0),
                                    child: SizedBox(
                                      width: 200,
                                      child: CheckboxListTile(
                                        dense: true,
                                        title: Transform.translate(
                                            offset: const Offset(-20, 0),
                                            child: Text(
                                              "Jungfrau ?",
                                              style: TextStyle(
                                                  color:
                                                      AppColors.whiteRalColor),
                                            )),
                                        visualDensity: const VisualDensity(
                                            horizontal: -4, vertical: -4),
                                        value: isJungfrau,
                                        contentPadding: EdgeInsets.zero,
                                        onChanged: (newValue) {
                                          _viewModelTem
                                              .setJungfrau(newValue ?? false);
                                          _viewModelTem
                                              .resetDropdown(newValue ?? false);
                                        },
                                        controlAffinity:
                                            ListTileControlAffinity.leading,
                                        //  <-- leading Checkbox
                                        checkboxShape:
                                            const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(1.0)),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: size.width * 0.55 * 0.8,
                                    child: ReadingsDropDown(
                                      // stream: stream,
                                      onSelected: (value) {
                                        _viewModelTem.setLemnaId(
                                            lemnasId[value] ??
                                                lemnasId.values.first);
                                      },
                                      enable: !isJungfrau,
                                      defaultText: 'Select Lemna...',
                                      // label: "Lemna",
                                      items: lemnasId.keys.toList(),
                                      dropDownType: DropDownType.lemna,
                                    ),
                                  ),
                                ],
                              );
                            }),
                        StreamBuilder<bool>(
                            stream: _viewModelTem.outputAreAllInputsValid,
                            builder: (context, snapshot) {
                              return Tooltip(
                                message: "Get the lemna Readings",
                                child: SimpleButton(
                                  title: 'Get',
                                  onPressed: (snapshot.data ?? false)
                                      ? () {
                                          // BlocProvider.of<LemnasBloc>(context)
                                          //     .add(SetLemnasLed(
                                          //         lemnasId: _viewModelTem
                                          //             .getLemnaId()));
                                        }
                                      : null,
                                  child: Container(
                                    height: 50,
                                    width: size.width * 0.55 * 0.1,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.rectangle,
                                      color: Colors.transparent,
                                    ),
                                    child:
                                        const Center(child: Text('Get Data')),
                                  ),
                                ),
                              );
                            }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 30,
          ),
          Center(
            child: SizedBox(
              width: size.width * 0.9,
              height: 600,
              child: Row(
                children: [
                  SizedBox(
                    width: size.width * 0.55,
                    child: CustomBorder(
                      nodePosition: NodePosition.non,
                      title: "Lemnas Data",
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10.0, vertical: 15.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              color: AppColors.darkBlue,
                              height: 520,
                              child: _buildDataGrid(
                                SfDataGrid(
                                  key: _lemnasKey,
                                  source: _lemnasDataSource,
                                  columnWidthMode: ColumnWidthMode.auto,
                                  allowColumnsResizing: true,
                                  gridLinesVisibility: GridLinesVisibility.both,
                                  headerGridLinesVisibility:
                                      GridLinesVisibility.vertical,
                                  isScrollbarAlwaysShown: true,
                                  columns: LemnaReadingsModel.getGridColumns(),
                                  selectionMode: SelectionMode.multiple,
                                  rowsPerPage: pageCount,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 50,
                              child: DecoratedBox(
                                  decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      border: const Border(
                                        bottom:
                                            BorderSide(color: Colors.black12),
                                        left: BorderSide(color: Colors.black12),
                                        right:
                                            BorderSide(color: Colors.black12),
                                      )),
                                  child: showLemnaPagingController
                                      ? DataGridPager(
                                          _lemnasDataSource,
                                          lemnaSourceLength,
                                          getPageIndex,
                                          getPageCount)
                                      : const SizedBox()),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: size.width * 0.35,
                    child: CustomBorder(
                      nodePosition: NodePosition.non,
                      title: "jungfrau Data",
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10.0, vertical: 15.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              color: AppColors.darkBlue,
                              height: 520,
                              child: _buildDataGrid(
                                SfDataGrid(
                                  key: _jungfrauKey,
                                  source: _jungfrauDataSource,
                                  columnWidthMode: ColumnWidthMode.auto,
                                  allowColumnsResizing: true,
                                  gridLinesVisibility: GridLinesVisibility.both,
                                  headerGridLinesVisibility:
                                      GridLinesVisibility.vertical,
                                  isScrollbarAlwaysShown: true,
                                  columns:
                                      JungfrauReadingsModel.getGridColumns(),
                                  selectionMode: SelectionMode.multiple,
                                  rowsPerPage: pageCount,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 50,
                              child: DecoratedBox(
                                  decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      border: const Border(
                                        bottom:
                                            BorderSide(color: Colors.black12),
                                        left: BorderSide(color: Colors.black12),
                                        right:
                                            BorderSide(color: Colors.black12),
                                      )),
                                  child: showJungfrauPagingController
                                      ? DataGridPager(
                                          _jungfrauDataSource,
                                          jungfrauSourceLength,
                                          getPageIndex,
                                          getPageCount)
                                      : const SizedBox()),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
