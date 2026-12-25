// Renders the redesigned screens with data from the mock server, into
// test/shots/goldens/*.png. Run: flutter test --update-goldens test/shots
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ixora_garphs_hexabitz_mk/app/app.dart';
import 'package:ixora_garphs_hexabitz_mk/core/api/ixora_api.dart';
import 'package:ixora_garphs_hexabitz_mk/core/di/di.dart';
import 'package:ixora_garphs_hexabitz_mk/core/live/firmware_watch.dart';
import 'package:ixora_garphs_hexabitz_mk/core/live/live_feed.dart';
import 'package:ixora_garphs_hexabitz_mk/core/widgets/charts.dart';
import 'package:ixora_garphs_hexabitz_mk/features/analysis/analysis_cubit.dart';
import 'package:ixora_garphs_hexabitz_mk/features/analysis/analysis_page.dart';
import 'package:ixora_garphs_hexabitz_mk/features/shell/app_shell.dart';
import 'package:ixora_garphs_hexabitz_mk/features/sign_in/sign_in_page.dart';
import 'package:ixora_garphs_hexabitz_mk/features/splash/splash_page.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

const desktop = Size(1440, 900);
const phone = Size(390, 844);

late Harness h;
// A moment when the water switch is off and the curves look lively.
final end = DateTime(2026, 12, 25, 21, 14, 30);

Future<void> settle(WidgetTester t, [int rounds = 8]) async {
  for (var i = 0; i < rounds; i++) {
    await t.pump(const Duration(milliseconds: 250));
  }
}

Future<void> shot(WidgetTester t, String name, Widget home, {Size size = desktop, double dpr = 1.5, Future<void> Function()? after}) async {
  t.view.physicalSize = size * dpr;
  t.view.devicePixelRatio = dpr;
  addTearDown(t.view.reset);
  await t.pumpWidget(IxoraApp(home: home));
  await settle(t);
  if (after != null) {
    await after();
    await settle(t);
  }
  await expectLater(find.byType(IxoraApp), matchesGoldenFile('goldens/$name.png'));
  // Let toasts and polls finish so no timer is left behind.
  sl<FirmwareWatch>().dispose();
  await t.pump(const Duration(seconds: 4));
  await t.pumpWidget(const SizedBox());
}

void main() {
  setUpAll(loadFonts);

  setUp(() async {
    h = await Harness.create(clock: () => end);
    h.signInAsAdmin();
    h.fillLive(end: end);
    sl<LiveHub>().status.value = FeedStatus.live;
  });

  // ----- desktop
  testWidgets('01 splash', (t) => shot(t, '01_splash', const SplashPage(autoContinue: false, frozenBloom: 1)));
  testWidgets('02 sign in', (t) => shot(t, '02_sign_in', const SignInPage(frozen: true)));
  testWidgets('03 sign in error', (t) async {
    await shot(t, '03_sign_in_error', const SignInPage(frozen: true), after: () async {
      await t.enterText(find.byType(TextFormField).at(0), 'admin');
      await t.enterText(find.byType(TextFormField).at(1), 'wrong-pass');
      await t.tap(find.text('Sign in').last);
      await settle(t, 6);
    });
  });
  testWidgets('04 dashboard', (t) => shot(t, '04_dashboard', const AppShell()));
  testWidgets('05 lemnas', (t) => shot(t, '05_lemnas', const AppShell(initial: Section.lemnas)));
  testWidgets('06 analysis ntc', (t) async {
    final cubit = AnalysisCubit(sl<IxoraApi>(), now: end);
    await shot(t, '06_analysis', AnalysisPageHost(cubit: cubit), after: () async {
      cubit.run();
      await settle(t, 8);
      // Hover on a point to show the bubble.
      final chart = find.byType(HistoryChart);
      final gesture = await t.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: t.getTopLeft(chart) + const Offset(520, 120));
      await gesture.moveTo(t.getTopLeft(chart) + const Offset(560, 120));
      await t.pump();
    });
  });
  testWidgets('07 analysis lemna bars', (t) async {
    final cubit = AnalysisCubit(sl<IxoraApi>(), now: end);
    await shot(t, '07_analysis_lemna_bars', AnalysisPageHost(cubit: cubit), after: () async {
      await settle(t, 2);
      cubit
        ..setSource(Source.lemna)
        ..setLemna(2)
        ..setSensor(Sensor.light)
        ..setRange(QuickRange.week, now: end)
        ..setInterval(TimeStep.day)
        ..setAggregate(Aggregate.max);
      cubit.run();
      await settle(t, 8);
      await t.tap(find.text('Bars'));
      await settle(t, 6);
    });
  });
  testWidgets('08 readings', (t) => shot(t, '08_readings', const AppShell(initial: Section.readings)));
  testWidgets('09 users', (t) => shot(t, '09_users', const AppShell(initial: Section.users)));
  testWidgets('10 user editor', (t) async {
    await shot(t, '10_user_editor', const AppShell(initial: Section.users), after: () async {
      await t.tap(find.text('New user'));
      await settle(t, 4);
      await t.enterText(find.byType(TextFormField).at(0), 'nour.k');
      await t.enterText(find.byType(TextFormField).at(3), 'abc');
      await t.tap(find.text('Add user'));
      await settle(t, 4);
    });
  });
  testWidgets('11 settings', (t) => shot(t, '11_settings', const AppShell(initial: Section.settings)));
  testWidgets('12 firmware updating', (t) async {
    h.sim.startFirmwareUpdate(duration: const Duration(days: 1));
    await shot(t, '12_firmware_updating', const AppShell(initial: Section.lemnas));
  });
  testWidgets('13 water detected', (t) async {
    // 40 s into the 50 s cycle the water switch is on.
    final wet = DateTime(2026, 12, 25, 21, 14, 30);
    var w = wet;
    while (!h.sim.waterSwitch(w)) {
      w = w.add(const Duration(seconds: 1));
    }
    h.fillLive(end: w.add(const Duration(seconds: 4)));
    await shot(t, '13_water_detected', const AppShell());
  });
  testWidgets('14 reset confirm', (t) async {
    await shot(t, '14_reset_confirm', const AppShell(initial: Section.lemnas), after: () async {
      await t.tap(find.text('Reset all'));
      await settle(t, 4);
    });
  });

  // ----- phone
  testWidgets('20 phone sign in', (t) => shot(t, '20_phone_sign_in', const SignInPage(frozen: true), size: phone, dpr: 3));
  testWidgets('21 phone dashboard', (t) => shot(t, '21_phone_dashboard', const AppShell(), size: phone, dpr: 3));
  testWidgets('22 phone dashboard full', (t) => shot(t, '22_phone_dashboard_full', const AppShell(), size: const Size(390, 1980), dpr: 2));
  testWidgets('23 phone lemnas full', (t) => shot(t, '23_phone_lemnas_full', const AppShell(initial: Section.lemnas), size: const Size(390, 2300), dpr: 2));
  testWidgets('24 phone analysis full', (t) async {
    final cubit = AnalysisCubit(sl<IxoraApi>(), now: end);
    await shot(t, '24_phone_analysis_full', AnalysisPageHost(cubit: cubit), size: const Size(390, 1900), dpr: 2, after: () async {
      cubit.run();
      await settle(t, 8);
    });
  });
  testWidgets('25 phone more sheet', (t) async {
    await shot(t, '25_phone_more', const AppShell(initial: Section.users), size: phone, dpr: 3, after: () async {
      await t.tap(find.text('More'));
      await settle(t, 4);
    });
  });
}

/// The shell on the Analysis section, but with a cubit the test controls.
class AnalysisPageHost extends StatelessWidget {
  const AnalysisPageHost({super.key, required this.cubit});
  final AnalysisCubit cubit;

  @override
  Widget build(BuildContext context) {
    AnalysisPage.testCubit = cubit;
    return const AppShell(initial: Section.analysis);
  }
}

