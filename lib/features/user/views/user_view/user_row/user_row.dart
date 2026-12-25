
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:ixora_garphs_hexabitz_mk/core/theme/app_colors.dart';
import 'package:ixora_garphs_hexabitz_mk/features/user/views/user_view/user_row/user_row_bottom_widget.dart';

import '../../../../../core/shared_widget/row_textfield.dart';
import '../../../../../core/ui_helpers/responsive.dart';
import '../../../blocs/user_bloc/user_bloc.dart';
import '../../../models/user_model/users_model.dart';

class UserRow extends StatefulWidget {
  const UserRow(
      {super.key, required this.hight,
      required this.viewContext,
      this.isEdit = false,
      this.user = const UserModel(
          id: 0,
          userName: '',
          role: 0,
          password: '',
          firstName: '',
          lastName: '',)});
  final double hight;
  final BuildContext viewContext;
  final bool isEdit;
  final UserModel user;
  @override
  State<UserRow> createState() => _UserRowState();
}

class _UserRowState extends State<UserRow> {

  late TextEditingController _userNameController;
  late TextEditingController _userFirstNameController;
  late TextEditingController _userLastNameController;
  late TextEditingController _userPasswordController;
  final _formKey = GlobalKey<FormState>();
  //String pattern = r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$';

  final passwordValidator = MultiValidator([
    RequiredValidator(errorText: 'password is required'),
    MinLengthValidator(6, errorText: 'password must be at least 6 digits long'),
    PatternValidator(r'(?=.*?[0-9])',
        errorText: 'Passwords must have at least one digit (0-9).')
  ]);

  void setUserData() {
    if (_formKey.currentState!.validate()) {
        var userName = _userNameController.text;
        var userFirstName = _userFirstNameController.text;
        var userLastName = _userLastNameController.text;

        var userModel = UserModel(
          id: widget.isEdit ? widget.user.id : 0,
          userName: userName,
          role: 0,
          password: _userPasswordController.text,
          firstName: userFirstName,
          lastName: userLastName,
        );
        if(widget.isEdit){
          BlocProvider.of<UserBloc>(widget.viewContext)
              .add(UpdateUserData(userModel: userModel));
        }else {
        BlocProvider.of<UserBloc>(widget.viewContext)
            .add(SetUserData(userModel: userModel));
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      shape:const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(5))),
      duration:const Duration(milliseconds: 2000),
      content: Text(message),
    ));
  }

  @override
  void initState() {
    super.initState();
    _userNameController = TextEditingController();
    _userFirstNameController = TextEditingController();
    _userLastNameController = TextEditingController();
    _userPasswordController = TextEditingController();
    _userNameController.text = widget.isEdit ? widget.user.userName : '';
    _userFirstNameController.text =
        widget.isEdit ? widget.user.firstName.toString() : '';
    _userLastNameController.text =
        widget.isEdit ? widget.user.lastName.toString() : '';
    _userPasswordController.text =
        widget.isEdit ? widget.user.password.toString() : '';
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(              color: AppColors.blackRalColor,child: LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            Card(
              color: AppColors.blackRalColor,
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.always,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      RowTextField(
                        controller: _userNameController,
                        label: 'User Name:',
                        parentContext: context,
                        validator: (value) {
                          if (value!.isEmpty || value == '') {
                            return 'this field can\'t be empty';
                          }
                          return null;
                        },
                      ),
                      const Divider(),
                      RowTextField(
                        controller: _userFirstNameController,
                        label: 'First Name:',
                        parentContext: context,
                        validator: (value) {
                          if (value!.isEmpty || value == '') {
                            return 'this field can\'t be empty';
                          }
                          return null;
                        },
                      ),
                      const Divider(),
                      RowTextField(
                        controller: _userLastNameController,
                        label: 'Last Name:',
                        parentContext: context,
                        validator: (value) {
                          if (value!.isEmpty || value == '') {
                            return 'this field can\'t be empty';
                          }
                          return null;
                        },
                      ),
                      const Divider(),
                      RowTextField(
                        controller: _userPasswordController,
                        label: 'Password:',
                        parentContext: context,
                        validator: passwordValidator,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              child: BlocListener(
                bloc: BlocProvider.of<UserBloc>(widget.viewContext),
                listener: (context, UserState state) {
                  if (state is UserLoaded && state.rebuildNUmber == 1) {
                    Navigator.pop(context);
                  }
                },
                child: BlocBuilder(
                  bloc: BlocProvider.of<UserBloc>(widget.viewContext),
                  builder: (context, state) {
                    if (state is UserLoading) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    } else if (state is UserLoadError) {
                      return SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 12),
                          child: Flex(
                            direction: Responsive.isMobile(context)
                                ? Axis.vertical
                                : Axis.horizontal,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 200,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Text(
                                    _userNameController.text.isNotEmpty
                                        ? state.error.msg
                                        : '',
                                    style: TextStyle(
                                        color: Colors.red[600],
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              SizedBox(
                                  width: 150,
                                  child: UserRowButtomWidget(
                                      isEdit: widget.isEdit,
                                      addFunction: setUserData,
                                  )),
                            ],
                          ),
                        ),
                      );
                    } else {
                      return SizedBox(
                        child: Padding(
                          padding: const EdgeInsets.only(
                              right: 5, top: 12, bottom: 12),
                          child: UserRowButtomWidget(
                              isEdit: widget.isEdit,
                              addFunction: setUserData,),
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        );
      },
    ));
  }

}
