
import 'package:flutter/material.dart';
import 'package:ixora_garphs_hexabitz_mk/core/theme/app_colors.dart';
import 'package:ixora_garphs_hexabitz_mk/features/user/views/user_view/user_row/user_row.dart';

import '../../../models/user_model/users_model.dart';

void showEditUserRowOverlay(BuildContext ctx,UserModel user) {
  showGeneralDialog(
    barrierLabel: "Label",
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.5),
    transitionDuration: const Duration(milliseconds: 400),
    context: ctx,
    pageBuilder: (context, anim1, anim2) {
      return Material(
        color: Colors.transparent,
        child: Align(
          alignment: Alignment.center,
          child: Container(
            width: 500,
            margin: const EdgeInsets.only(bottom: 0, left: 12, right: 12),
            decoration: BoxDecoration(
              color: AppColors.blackRalColor,
              border: Border.all(color: Colors.black54, width: 2.0),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 40,
                  child: DecoratedBox(
                    decoration:  BoxDecoration(
                      color: AppColors.accentColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 5, left: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                           Text(
                            'Edit User',
                            style: TextStyle(
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold,
                                color: AppColors.whiteRalColor),
                          ),
                          IconButton(
                            splashRadius: 20.0,
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                UserRow(
                  hight: 300,
                  viewContext: ctx,
                  isEdit: true,
                  user: user,
                ),
              ],
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, anim1, anim2, child) {
      return SlideTransition(
        position: Tween(begin: const Offset(0, -1), end: const Offset(0, 0))
            .animate(anim1),
        child: child,
      );
    },
  );
}
