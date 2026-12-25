import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../../../../core/ui_helpers/entryRow.dart';


class UsersModel {
  List<UserModel>? result = [];
  UsersModel({this.result});
  UsersModel.fromJson(Map<String, dynamic> json) {
    if (json['result'] != null) {
      json['result'].forEach((v) {
        result!.add(UserModel.fromJson(v));
      });
    }
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (result != null) {
      data['result'] = result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class UserModel {
  const UserModel({
    required this.id,
    required this.userName,
    required this.role,
    required this.password,
    required this.firstName,
    required this.lastName,
  });

  final int id;
  final String userName;
  final int role;
  final String password;
  final String firstName;
  final String lastName;

/*  static final List<UserModel> userDummyData = [
    UserModel(1, 'userName1', 2, 'password', 'firstName', 'lastName', 1,
        'buildingName', null, null),
    UserModel(2, 'userName2', 1, 'password', 'firstName', 'lastName', null,
        null, 1, 'apartment name')
  ];*/
  static final List<String> userColumns = [
    //'Id',
    'User Name',
   //  'Password',
    'First Name',
    'Last name',
    //'Role Name',
    // 'Building Id',
    //'Building Name',
    //   'Building Id',
    //'Apartment Name'
  ];
  static final List<RowEntry> rowEntry = [
    RowEntry(columnName: 'User Name', isDropdown: false),
   // RowEntry(columnName: 'Password', isDropdown: false),
    RowEntry(columnName: 'First Name', isDropdown: false),
    RowEntry(columnName: 'Last Name', isDropdown: false),
    RowEntry(columnName: 'Role Name', isDropdown: false),
  ];
  DataGridRow getDataRow() {
    return DataGridRow(
      cells: [
        DataGridCell(columnName: 'buttonColumn', value: id),
        DataGridCell(columnName: 'User Name', value: userName),
       // DataGridCell(columnName: 'Password', value: password),
        DataGridCell(columnName: 'First Name', value: firstName),
        DataGridCell(columnName: 'Last Name', value: lastName),
       // DataGridCell(columnName: 'Role Name', value: roleName),
        // DataGridCell(columnName: 'Building Id', value: buildingId),
       // DataGridCell(columnName: 'Building Name', value: buildingName),
        // DataGridCell(columnName: 'Apartment Id', value: apartmentId),
        //DataGridCell(columnName: 'Apartment Name', value: apartmentName),
      ],
    );
  }

  static List<GridColumn> getGridColumns(List<bool> visibility) {
    return [
      GridColumn(
          columnName: 'buttonColumn',
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('Options',
                  style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16)))),
      GridColumn(
          columnName: 'User Name',
          width: visibility[0] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('User Name',
                  style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16)))),

/*      GridColumn(
          columnName: 'Password',
          width: visibility[1] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('Password',
                  style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16)))),*/
      GridColumn(
          columnName: 'First Name',
          width: visibility[1] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('First Name',
                  style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16)))),
      GridColumn(
          columnName: 'Last Name',
          width: visibility[2] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('Last Name',
                  style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18)))),
/*      GridColumn(
          columnName: 'Role Name',
          width: visibility[3] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('Role',
                  style: TextStyle(fontWeight: FontWeight.bold)))),*/
/*      GridColumn(
          columnName: 'Building Id',
          width: visibility[6] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('Building Id',
                  style: TextStyle(fontWeight: FontWeight.bold)))),*/
/*      GridColumn(
          columnName: 'Building Name',
          width: visibility[4] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('Building Name',
                  style: TextStyle(fontWeight: FontWeight.bold)))),*/
/*      GridColumn(
          columnName: 'Apartment Id',
          width: visibility[8] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('Apartment Id',
                  style: TextStyle(fontWeight: FontWeight.bold)))),*/
/*      GridColumn(
          columnName: 'Apartment Name',
          width: visibility[5] ? double.nan : 0.0,
          label: Container(
              padding: const EdgeInsets.all(8.0),
              alignment: Alignment.center,
              child: const Text('Apartment Name',
                  style: TextStyle(fontWeight: FontWeight.bold)))),*/
    ];
  }

  bool checkObjectMatch(String searchWord) {
    if (userName.toLowerCase().contains(searchWord.toLowerCase()) ||
        firstName.toLowerCase().contains(searchWord.toLowerCase()) ||
        lastName.toLowerCase().contains(searchWord.toLowerCase()) ) {
      return true;
    }
    return false;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userName': userName,
     // 'role': role,
     // 'roleName': roleName,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      //'buildingId': buildingId,
    //  'buildingName': buildingName,
     // 'apartmentId': apartmentId,
     // 'apartmentName': apartmentName,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> map) {
    return UserModel(
      id: map['id']?.toInt() ?? 0,
      userName: map['username'] ?? '',
      role: map['role']?.toInt() ?? 0,
    //  roleName: map['roleName'] ?? '',
      password: map['password'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
    );
  }
}
