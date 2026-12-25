import 'package:material_ui/material_ui.dart';

import '../core/design/theme.dart';
import 'router.dart';

class IxoraApp extends StatelessWidget {
  const IxoraApp({super.key, this.home});

  /// Lets tests start on a given page.
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ixora',
      debugShowCheckedModeBanner: false,
      theme: IxTheme.dark,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en')],
      home: home,
      initialRoute: home == null ? AppRoutes.splash : null,
      onGenerateRoute: AppRouter.generate,
    );
  }
}
