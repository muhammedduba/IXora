import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_urls.dart';
import '../../../core/design/tokens.dart';
import '../../../core/di/di.dart';
import '../../../core/session/session.dart';
import '../../../core/widgets/basics.dart';
import '../../../core/widgets/overlays.dart';

/// Lets people point the app at another Ixora server.
Future<void> showServerSheet(BuildContext context) {
  final ctrl = TextEditingController(text: ApiUrls.url);
  return showIxSheet<void>(
    context,
    builder: (context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Text('Server address', style: TextStyles.title),
      const SizedBox(height: 4),
      Text('Where the Ixora server runs on your network, for example 192.168.1.100.', style: TextStyles.bodySoft),
      const SizedBox(height: 20),
      IxField(controller: ctrl, label: 'Address', icon: Icons.dns_outlined, keyboardType: TextInputType.url, autofocus: true),
      const SizedBox(height: 24),
      Row(children: [
        Expanded(child: IxButton(label: 'Cancel', kind: ButtonKind.ghost, onPressed: () => Navigator.pop(context))),
        const SizedBox(width: 12),
        Expanded(
          child: IxButton(
            label: 'Apply',
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              await sl<Session>().setServer(ctrl.text);
              if (context.mounted) {
                Navigator.pop(context);
                showToast(context, 'Server set to ${ApiUrls.url.replaceFirst(RegExp('^https?://'), '')}');
              }
            },
          ),
        ),
      ]),
    ]),
  );
}
