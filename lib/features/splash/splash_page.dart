import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/api/api_urls.dart';
import '../../core/design/motion.dart';
import '../../core/design/tokens.dart';
import '../../core/di/di.dart';
import '../../core/live/live_feed.dart';
import '../../core/session/session.dart';
import '../../core/widgets/brand.dart';

/// The mark blooms while the saved session and server address load.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.autoContinue = true, this.frozenBloom});
  final bool autoContinue;
  final double? frozenBloom;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));

  @override
  void initState() {
    super.initState();
    if (widget.frozenBloom != null) {
      _c.value = widget.frozenBloom!;
    } else {
      _c.forward();
    }
    if (widget.autoContinue) _boot();
  }

  Future<void> _boot() async {
    final session = sl<Session>();
    await Future.wait([session.restore(), Future.delayed(const Duration(milliseconds: 2100))]);
    if (!mounted) return;
    if (session.signedIn) {
      sl<LiveHub>().start(ApiUrls.hubUrl);
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PondBackground(
        intensity: 0.8,
        frozenAt: widget.frozenBloom == null ? null : 12,
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final name = Motion.ease.transform(((t - 0.45) / 0.5).clamp(0, 1));
              return Column(mainAxisSize: MainAxisSize.min, children: [
                IxoraMark(size: 92, bloom: t),
                const SizedBox(height: 26),
                Opacity(
                  opacity: name,
                  child: Transform.translate(
                    offset: Offset(0, 12 * (1 - name)),
                    child: Column(children: [
                      Text('ixora', style: TextStyles.display.copyWith(fontSize: 34, letterSpacing: 6, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      Text('HEXABITZ · JUNGFRAU & LEMNA', style: TextStyles.label.copyWith(letterSpacing: 2.4)),
                    ]),
                  ),
                ),
              ]);
            },
          ),
        ),
      ),
    );
  }
}
