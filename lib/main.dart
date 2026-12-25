import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/di/di.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServices();
  runApp(const IxoraApp());
}
