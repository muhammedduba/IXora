import 'package:material_ui/material_ui.dart';

/// Colours of the "still water" look: deep night water, frosted panels,
/// a coral accent taken from the ixora flower and leaf green for the Lemnas.
abstract final class Ix {
  // Surfaces
  static const bg = Color(0xFF060A0E);
  static const bgTop = Color(0xFF0A1319);
  static const panel = Color(0xFF0F181F);
  static const panelHi = Color(0xFF15212A);
  static const panelLow = Color(0xFF0B1217);
  static const line = Color(0x14FFFFFF);
  static const lineStrong = Color(0x24FFFFFF);

  // Text
  static const text = Color(0xFFEAF1F3);
  static const text2 = Color(0xFF9DAEB7);
  static const text3 = Color(0xFF61727C);

  // Accents
  static const coral = Color(0xFFFF6E5C);
  static const coralSoft = Color(0xFFFF9A7A);
  static const teal = Color(0xFF40D6C4);
  static const leaf = Color(0xFF93D66F);
  static const amber = Color(0xFFFFC56E);
  static const sky = Color(0xFF63B7FF);
  static const violet = Color(0xFFA493FF);
  static const rose = Color(0xFFFF7BA6);
  static const danger = Color(0xFFFF5D73);

  /// Series colours, in the order charts use them.
  static const series = [coral, teal, amber, sky, violet, leaf, rose];

  /// Red/green/blue for the light sensor, softened to sit in the palette.
  static const lightRed = Color(0xFFFF6F6F);
  static const lightGreen = Color(0xFF7FDB8B);
  static const lightBlue = Color(0xFF6FA8FF);

  static const coralGradient = LinearGradient(
    colors: [coral, coralSoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

abstract final class Radii {
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 28.0;
}

abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

/// Type scale. Plex for words, Plex Mono (tabular) for readings.
abstract final class TextStyles {
  static const _sans = 'Plex';
  static const _mono = 'PlexMono';

  static const display = TextStyle(
      fontFamily: _sans, fontSize: 30, height: 1.15, fontWeight: FontWeight.w600, letterSpacing: -0.6, color: Ix.text);
  static const title = TextStyle(
      fontFamily: _sans, fontSize: 19, height: 1.25, fontWeight: FontWeight.w600, letterSpacing: -0.2, color: Ix.text);
  static const heading = TextStyle(
      fontFamily: _sans, fontSize: 15, height: 1.3, fontWeight: FontWeight.w600, color: Ix.text);
  static const body = TextStyle(fontFamily: _sans, fontSize: 14, height: 1.45, color: Ix.text);
  static const bodySoft = TextStyle(fontFamily: _sans, fontSize: 14, height: 1.45, color: Ix.text2);
  static const small = TextStyle(fontFamily: _sans, fontSize: 12.5, height: 1.4, color: Ix.text2);
  static const label = TextStyle(
      fontFamily: _sans, fontSize: 11.5, height: 1.2, fontWeight: FontWeight.w500, letterSpacing: 0.7, color: Ix.text3);
  static const button = TextStyle(fontFamily: _sans, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1);

  static const number = TextStyle(
      fontFamily: _mono,
      fontSize: 26,
      height: 1.1,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.8,
      color: Ix.text,
      fontFeatures: [FontFeature.tabularFigures()]);
  static const numberSmall = TextStyle(
      fontFamily: _mono,
      fontSize: 13,
      height: 1.2,
      fontWeight: FontWeight.w500,
      color: Ix.text,
      fontFeatures: [FontFeature.tabularFigures()]);
}
