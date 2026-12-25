import 'package:flutter/material.dart';
import 'package:ixora_garphs_hexabitz_mk/core/theme/app_colors.dart';
import 'package:lottie/lottie.dart';

import '../../features/dashboard/viewmodel/dashboard_viewmodel.dart';
import '../di/di.dart';

class LedContainer extends StatefulWidget {
  const LedContainer({Key? key}) : super(key: key);

  @override
  State<LedContainer> createState() => _LedContainerState();
}

class _LedContainerState extends State<LedContainer> with TickerProviderStateMixin {
  final DashBoardViewModelTem _viewModelTem = instance<DashBoardViewModelTem>();
  String title = "OFF";
  bool waterSwitch = false;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _viewModelTem.outAreGraphsData.listen((data) {
      if (data.waterSwitch ?? false) {
        title = "ON";
        waterSwitch = true;
      } else {
        title = "OFF";
        waterSwitch = false;
      }
      setState(() {});
    });
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _controller.reset();
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        waterSwitch
            ? SizedBox(
                height: 130,
                width: 140,
                child: Lottie.asset(
                  'assets/json/water_pump_on.json',
                  fit: BoxFit.fill,
                ))
            : SizedBox(
                height: 130,
                width: 140,
                child: Lottie.asset(
                  'assets/json/water_pump_off.json',
                  controller:_controller ,
                  animate: false,
                  fit: BoxFit.fill,
                )),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 60,),
            Text(title,style: TextStyle(fontSize: 25,fontWeight: FontWeight.w900,color: waterSwitch? AppColors.accentColor:null),),
          ],
        )
      ],
    );
  }
}
