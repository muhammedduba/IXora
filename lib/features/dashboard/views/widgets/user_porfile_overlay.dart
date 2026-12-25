import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'user_profile_widget.dart';

void showUserProfileOverlay(
  BuildContext ctx,
) {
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
            width: 510,
            height: 132,
            // margin: const EdgeInsets.only(bottom: 0, left: 12, right: 12),
            decoration: BoxDecoration(
              color: AppColors.accentColor,
              border: Border.all(color: Colors.black54),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [UserProfileWidget()],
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
