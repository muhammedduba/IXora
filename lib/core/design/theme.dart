import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

abstract final class IxTheme {
  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: Ix.coral,
      brightness: Brightness.dark,
      primary: Ix.coral,
      secondary: Ix.teal,
      surface: Ix.panel,
      error: Ix.danger,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: 'Plex',
      scaffoldBackgroundColor: Ix.bg,
      canvasColor: Ix.bg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.white.withValues(alpha: 0.03),
      dividerColor: Ix.line,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: Ix.coral,
        selectionColor: Ix.coral.withValues(alpha: 0.3),
        selectionHandleColor: Ix.coral,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: Ix.panelHi,
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(color: Ix.lineStrong),
        ),
        textStyle: TextStyles.small.copyWith(color: Ix.text),
        waitDuration: const Duration(milliseconds: 400),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white.withValues(alpha: 0.12)),
        radius: const Radius.circular(8),
        thickness: WidgetStateProperty.all(6),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: Ix.panelHi,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: Ix.panelHi,
        headerForegroundColor: Ix.text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.xl)),
        dayStyle: TextStyles.body,
        todayBorder: const BorderSide(color: Ix.coral),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: Ix.panelHi,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.xl)),
        dialBackgroundColor: Ix.panel,
        hourMinuteColor: Ix.panel,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
      }),
    );
  }
}
