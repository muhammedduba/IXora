import 'package:material_ui/material_ui.dart';

import '../core/design/motion.dart';
import '../features/shell/app_shell.dart';
import '../features/sign_in/sign_in_page.dart';
import '../features/splash/splash_page.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const signIn = '/sign-in';
  static const home = '/home';
}

abstract final class AppRouter {
  static Route<dynamic> generate(RouteSettings s) {
    final Widget page = switch (s.name) {
      AppRoutes.signIn => const SignInPage(),
      AppRoutes.home => AppShell(initial: s.arguments is Section ? s.arguments as Section : Section.dashboard),
      _ => const SplashPage(),
    };
    return IxPageRoute(builder: (_) => page, settings: s);
  }
}
