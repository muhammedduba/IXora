
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter_platform_alert/flutter_platform_alert.dart';
import 'package:ixora_garphs_hexabitz_mk/features/user/views/user_view/user_row/edit_user_overlay.dart';
import 'package:ixora_garphs_hexabitz_mk/features/user/views/user_view/user_row/user_row_overlay.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:syncfusion_flutter_datagrid_export/export.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' hide Column, Row, Border;

import '../../../../core/services/storage_service.dart';
import '../../../../core/shared_widget/data_grid_pager.dart';
import '../../../../core/shared_widget/error_widget.dart';
import '../../../../core/shared_widget/grid_data_source.dart';
import '../../../../core/shared_widget/grid_toolbar.dart';
import '../../../../core/shared_widget/loading_screen.dart';
import '../../../../core/shared_widget/side_menu.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui_helpers/platform.dart';
import '../../../../core/ui_helpers/responsive.dart';
import '../../blocs/user_bloc/user_bloc.dart';
import '../../models/user_model/users_model.dart';

class UserScreen extends StatelessWidget {
  const UserScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        drawer: const SideMenu(),
        appBar: AppBar(
          backgroundColor: AppColors.appBarColor,
          title: Text(
            'User',
            style: Theme.of(context)
                .textTheme
                .headline1!
                .apply(color: AppColors.white),
          ),
          centerTitle: true,
          // backgroundColor: secondaryColor,
        ),
        body: BlocProvider(
          create: (context) => UserBloc()..add(FetchUsersData()),
          child: Builder(
            builder: (context) => BlocBuilder(
              bloc: BlocProvider.of<UserBloc>(context),
              buildWhen: (UserState previos, UserState current) {
                return (current.rebuildNUmber == 1 ||
                    (current).rebuildNUmber == 0);
              },
              builder: (context, state) {
                if (state is UserLoading) {
                  return const LoadingScreen();
                } else if (state is UserLoaded) {
                  if (state.rebuildNUmber == 1) {
                    BlocProvider.of<UserBloc>(context).add(FetchUsersData());
                    return const SizedBox();
                  }
                  return UserView(
                    usersModel: state.usersModel!,
                  );
                } else if (state is UserLoadError) {
                  return SimpleErrorWidget(
                    type: state.error.errorType,
                    body: state.error.msg,
                    canClose: false,
                    tryAgainFunction: () {
                      BlocProvider.of<UserBloc>(context).add(FetchUsersData());
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ));
  }
}

class UserView extends StatefulWidget {
  final UsersModel usersModel;

  const UserView(
      {Key? key,
      required this.usersModel,})
      : super(key: key);

  @override
  State<UserView> createState() => _UserViewState();
}

class _UserViewState extends State<UserView> {
  late final GridDataSource _dataSource;
  final GlobalKey<SfDataGridState> _key = GlobalKey<SfDataGridState>();
  List<UserModel> searchList = [];
  List<bool> visibilityList = [];
  List<bool> tempvisibilityList = [];
  bool isGetData = false;
  int pageIndex = 0;
  int pageCount = 10;
  void editRow(int rowIndex) {
    showEditUserRowOverlay(
        context,
        widget.usersModel.result!.reversed.toList()[rowIndex]);
  }

  void deleteRow(int rowIndex) async {
    if (!CurrentPlatform.isWeb()) {
      await FlutterPlatformAlert.playAlertSound();

      await FlutterPlatformAlert.showCustomAlert(
              windowTitle: 'Warning',
              text: 'Are you sure you want to delete this User',
              positiveButtonTitle: "Delete",
              negativeButtonTitle: "Cancel",
              options: FlutterPlatformAlertOption(
                  additionalWindowTitleOnWindows: 'Delete User',
                  showAsLinksOnWindows: false))
          .then((value) {
        if (value == CustomButton.positiveButton) {
          BlocProvider.of<UserBloc>(context).add(DeleteUserData(
              userId:
                  widget.usersModel.result!.reversed.toList()[rowIndex].id));
        }
      });
    } else {
      AwesomeDialog(
        width: 400,
        context: context,
        animType: AnimType.scale,
        dialogType: DialogType.warning,
        title: 'Delete user',
        desc: 'Are you sure you want to delete this User',
        titleTextStyle:const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        descTextStyle:const TextStyle(fontSize: 18),
        btnOkOnPress: () {
          BlocProvider.of<UserBloc>(context).add(DeleteUserData(
              userId:
                  widget.usersModel.result!.reversed.toList()[rowIndex].id));
        },
        btnCancelOnPress: () {},
      ).show();
    }
  }

  void getPageCount(int count) {
    setState(() {
      pageCount = count;
    });
  }

  void getPageIndex(int index) {
    pageIndex = index;
  }

  void switchAndUpdateSource(List<UserModel> newSourceData) {
    setState(() {
      _dataSource.dynamicGridData = newSourceData;
      _dataSource.buildDataGridRows();
      _dataSource.updateDataGridSource();
    });
  }

  void updateColumnsVisibility(List<bool> newVisibilityList) {
    setState(() {
      visibilityList = newVisibilityList;
      _dataSource.updateDataGridSource();
    });
  }

  void refreshUserPage() {
    BlocProvider.of<UserBloc>(context).add(RefreshUserPage());
  }

  Future<void> getVisibilityData() async {
    await StorageService().read('User_visibility_List').then((value) {
      if (value == null) {
        tempvisibilityList.clear();
        for (var i = 0; i < 10; i++) {
          tempvisibilityList.add(true);
        }
        visibilityList = tempvisibilityList;
      } else {
        List<String> temp = [];
        for (var i = 0; i < value.length; i++) {
          temp.add(value[i].toString());
        }
        visibilityList = temp.map((e) {
          if (e == 'true') {
            return true;
          } else {
            return false;
          }
        }).toList();
      }
      setState(() {
        isGetData = true;
      });
    });
  }

  Future<List<int>> exportDataGridToExcel() async {
    final Workbook workbook = _key.currentState!.exportToExcelWorkbook();
    final List<int> bytes = workbook.saveAsStream();
    workbook.dispose();
    return bytes;
  }

  SfDataGridTheme _buildDataGrid(SfDataGrid grid) {
    return SfDataGridTheme(
        data: SfDataGridThemeData(
            gridLineColor: AppColors.whiteRalColor, gridLineStrokeWidth: 3.0,
            brightness: Brightness.light,
            headerHoverColor: Colors.white.withOpacity(0.3),
            headerColor: AppColors.accentColor),
        child: grid);
  }

  @override
  void initState() {
    getVisibilityData();
    super.initState();
    _dataSource = GridDataSource(
        dynamicGridData: widget.usersModel.result!.reversed.toList(),
        ctx: context,
        pageName: 'User screen',
        editRow: editRow,
        deleteRow: deleteRow,
        resetRow: () {});
    _dataSource.updateDataGridSource();
  }

  @override
  Widget build(BuildContext context) {
    return isGetData
        ? Padding(
            padding:const EdgeInsets.only(
                bottom: 30, top: 10, left: 10, right: 10),
            child: SizedBox(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 3.0),
                  child: SizedBox(
                    child: DecoratedBox(
                      decoration:  BoxDecoration(color: AppColors.blackRalColor),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                           Padding(
                            padding:const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 5),
                            child: Text(
                              'User',
                              style: TextStyle(
                                  color: AppColors.whiteRalColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 20.0),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.0),
                            child: Divider(color: Colors.black26),
                          ),
                          GridToolbar(
                            columnPickerColumns: UserModel.userColumns,
                            newRowFunction: () {
                              showUserRowOverlay(context);
                            },
                            pageName: 'User',
                            getEXL: exportDataGridToExcel,
                            searchData: widget.usersModel.result!,
                            searchResult: searchList,
                            fromGrid: true,
                            refreshGrid: switchAndUpdateSource,
                            refreshGridColumns: updateColumnsVisibility,
                            refreshPageFunction: refreshUserPage,
                          ),
                          Expanded(
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10.0, vertical: 15.0),
                                child: _buildDataGrid(
                                  SfDataGrid(
                                    key: _key,
                                    columnWidthMode:
                                        Responsive.isMobile(context)
                                            ? ColumnWidthMode.auto
                                            : ColumnWidthMode.fill,
                                    gridLinesVisibility:
                                        GridLinesVisibility.both,
                                    headerGridLinesVisibility:
                                        GridLinesVisibility.both,
                                    source: _dataSource,
                                    columns: UserModel.getGridColumns(
                                        visibilityList),
                                    selectionMode: SelectionMode.multiple,
                                    rowsPerPage: pageCount,
                                  ),
                                )),
                          ),
                          DecoratedBox(
                              decoration: BoxDecoration(
                                  color: AppColors.whiteRalColor,
                                  border: const Border(
                                    bottom: BorderSide(color: Colors.black12),
                                    left: BorderSide(color: Colors.black12),
                                    right: BorderSide(color: Colors.black12),
                                  )),
                              child: widget.usersModel.result!.isNotEmpty
                                  ? DataGridPager(
                                      _dataSource,
                                      widget.usersModel.result!.length,
                                      getPageIndex,
                                      getPageCount)
                                  : const SizedBox()),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        : const LoadingScreen();
  }
}
