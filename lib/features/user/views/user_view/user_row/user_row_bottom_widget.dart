
import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/ui_helpers/responsive.dart';

class UserRowButtomWidget extends StatefulWidget {
  const UserRowButtomWidget({
    this.isEdit = false,
    required this.addFunction,
  });
  final bool isEdit;
  final Function addFunction;
  @override
  State<UserRowButtomWidget> createState() => _UserRowButtomWidgetState();
}

class _UserRowButtomWidgetState extends State<UserRowButtomWidget> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,

          children: [
            ElevatedButton(
              style: ButtonStyle(backgroundColor: MaterialStateProperty.all<Color>(AppColors.accentColor)),
              child: Text('OK',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: Responsive.isMobile(context) ? 14 : 18)),
              onPressed: () {
                widget.addFunction();
              },
            ),
            const SizedBox(
              width: 5,
            ),
            ElevatedButton(
              style: ButtonStyle(backgroundColor: MaterialStateProperty.all<Color>(AppColors.accentColor)),
              child: Text('Cancel',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: Responsive.isMobile(context) ? 14 : 18)),
              onPressed: () {
                Navigator.pop(context);
              },
            ),

      ],
    );
  }
}
