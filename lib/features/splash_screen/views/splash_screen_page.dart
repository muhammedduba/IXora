import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/routes/routes.dart';
import '../../../core/shared_widget/image_background_widget.dart';
import '../blocs/splash_screen_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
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
    return BlocProvider(
      create: (context) => SplashScreenBloc()..add(FetchSplashScreenData()),
      child: Builder(
        builder: (context) {
          return BlocListener<SplashScreenBloc, SplashScreenState>(
              bloc: BlocProvider.of<SplashScreenBloc>(context),
              listener: (context, state) async {
                if (state is SplashScreenLoaded) {
                  if ((state.token ??'').isNotEmpty) {
                    final reporting =
/*                        Provider.of<Reporting>(context, listen: false);
                    reporting.setUserName =
                        AppSettings.clientModel?.username ?? "User";
                    BlocProvider.of<PermissionBloc>(context)
                        .add(FetchPermissionsData());*/
                        Navigator.of(context)
                            .pushReplacementNamed(AppRoutes.DASHBOARD_PAGE);
                  } else {
                    Navigator.of(context)
                        .pushReplacementNamed(AppRoutes.SIGN_IN_PAGE);
                  }
                }
              },
              child: Scaffold(
                  body: ImageBackground(
                      child: Center(
                child: SlideInUp(
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    margin: EdgeInsets.only(
                        top: 100,
                        bottom: 30,
                        left: (MediaQuery.of(context).size.width * 0.2),
                        right: (MediaQuery.of(context).size.width * 0.2)),
                    child: Image.asset(
                      'assets/images/ixora_logo.png',
                      color: const Color.fromARGB(255, 255, 255, 255),
                    ), /* Image.asset(
                              "assets/images/eco_build_logo.png",
                              scale: 3,
                            ),*/
                  ),
                ),
              ))));
        },
      ),
    );
  }
}
