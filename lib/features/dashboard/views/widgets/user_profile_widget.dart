import 'package:flutter/material.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_colors.dart';

class UserProfileWidget extends StatefulWidget {
  const UserProfileWidget({Key? key}) : super(key: key);

  @override
  State<UserProfileWidget> createState() => _UserProfileWidgetState();
}

class _UserProfileWidgetState extends State<UserProfileWidget> {
  Map<int, String> userRoles = {
    0: 'undefined',
    1: 'admin',
    2: 'operator',
    3: 'owner',
    4: 'renter'
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      child: Card(
        color: AppColors.blackRalColor,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                  left: 10, right: 10, top: 20, bottom: 10),
              child: SizedBox(
                height: 100,
                width: 100,
                child: DecoratedBox(
                  decoration:  BoxDecoration(
                    //color: Colors.white,
                    shape: BoxShape.circle,
                    color: AppColors.accentColor,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: SizedBox(
                      child: DecoratedBox(
                        decoration:const  BoxDecoration(
                          //color: Colors.white,
                          shape: BoxShape.circle,
                          color: Colors.white54,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Image.asset(
                            'assets/images/user_avatar.png',
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
             Padding(
              padding:const EdgeInsets.symmetric(vertical: 10),
              child: VerticalDivider(
                color: AppColors.whiteRalColor,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10, top: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 200,
                    child:     SizedBox(
                      child: Text(
                        AppSettings.clientModel!.username!,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          height: 1,
                          color:AppColors.accentColor,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(5),
                    child: Text(
                      'First Name: ${AppSettings.clientModel!.firstName!}',
                      style:  TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        height: 1.5,
                        color: AppColors.whiteRalColor,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(5),
                    child: Text(
                      'Last Name: ${AppSettings.clientModel!.lastName!}',
                      style:  TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        height: 0.5,
                        color: AppColors.whiteRalColor,
                      ),
                    ),
                  ),

                ],
              ),
            ),
            const Expanded(child: SizedBox()),

            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  height: 40,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      //color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 5, left: 0),
                      child: IconButton(
                        splashRadius: 20.0,
                        //alignment: Alignment.centerRight,
                        icon: const Icon(Icons.close),
                        color: Colors.blue[200],
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 25,right: 15),
                  child: ElevatedButton(
                    onPressed: () {
                      StorageService().remove("token");
                      Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRoutes.SPLASH_SCREEN_ROUTE,
                              (Route<dynamic> route) => false);
                    },
                    style: ElevatedButton.styleFrom(
                        side: BorderSide(color: Colors.blue[200]!),
                        elevation: 0,
                        backgroundColor: AppColors.accentColor),
                    child:  Text(
                      'Log Out',
                      style: TextStyle(
                        color: AppColors.whiteRalColor, fontSize: 16,),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
