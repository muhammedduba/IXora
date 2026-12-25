import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ixora_garphs_hexabitz_mk/core/di/di.dart';
import 'package:ixora_garphs_hexabitz_mk/features/lemnas/views/lemna_page.dart';
import 'package:ixora_garphs_hexabitz_mk/features/readings/views/readings_page.dart';
import 'package:ixora_garphs_hexabitz_mk/features/user/views/user_view/users_screen.dart';

import '../../features/account/views/sign_in_page.dart';
import '../../features/analysis/views/analysis_screen.dart';
import '../../features/dashboard/views/dashboard_page.dart';
import '../../features/settings/views/settings_page.dart';
import '../../features/splash_screen/views/splash_screen_page.dart';
import 'routes.dart';

class AppRouter {
  static Route<dynamic> generateRoutes(RouteSettings settings) {
    if (kDebugMode) {
      print('Current Route: ${settings.name!}');
    }
    final Map arguments = (settings.arguments ?? {}) as Map;

    switch (settings.name) {
      case AppRoutes.SPLASH_SCREEN_ROUTE:
        {
          return MaterialPageRoute(builder: (_) => const SplashScreen());
        }

      case AppRoutes.SIGN_IN_PAGE:
        {
          return MaterialPageRoute(builder: (_) => const SignInPage());
        }

      case AppRoutes.DASHBOARD_PAGE:
        {
          initDashboard();
          return MaterialPageRoute(builder: (_) => const DashboardPage());
        }

      case AppRoutes.USERS_PAGE:
        {
          return MaterialPageRoute(builder: (_) => const UserScreen());
        }

      case AppRoutes.lemna_page:
        {
          initLemna();
          return MaterialPageRoute(builder: (_) => const LemnaPage());
        }

      case AppRoutes.ANALYSIS_PAGE:
        {
          initAnalysis();
          return MaterialPageRoute(builder: (_) => const AnalysisPage());
        }

      case AppRoutes.READINGS_PAGE:
        {
          initReadings();
          return MaterialPageRoute(builder: (_) => const ReadingsPage());
        }

      case AppRoutes.SETTINGS_PAGE:
        {
          initSettings();
          return MaterialPageRoute(builder: (_) => const SettingsPage());
        }

      default:
        return MaterialPageRoute(
            builder: (_) => Scaffold(
                  body: Center(
                      child: Text('No route defined for ${settings.name}.')),
                ));
    }
  }
}
