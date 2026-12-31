import 'package:material_ui/material_ui.dart';

const themeIds = ['blue', 'green', 'sand', 'ember', 'graphite'];

const _signal = Color(0xFFFFB800);
const _sky = Color(0xFF2F7FD1);

/// Track colour in light and dark, and the pace colour that contrasts with it.
const _hues = {
  'blue': (Color(0xFF1D4ED8), Color(0xFF7DA4FF), _signal, Color(0xFFB87500)),
  'green': (Color(0xFF0F7A4F), Color(0xFF58CC9A), _signal, Color(0xFFB87500)),
  'sand': (Color(0xFF8A5A14), Color(0xFFE2B765), Color(0xFF4C9BEB), _sky),
  'ember': (Color(0xFFC2410C), Color(0xFFFF9466), Color(0xFF4C9BEB), _sky),
  'graphite': (Color(0xFF334155), Color(0xFFB4C1D4), _signal, Color(0xFFB87500)),
};

Color themeSwatch(String id) => (_hues[id] ?? _hues['blue']!).$1;

class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.track,
    required this.lane,
    required this.pace,
    required this.accent,
    required this.done,
    required this.ink,
    required this.muted,
    required this.surface,
    required this.line,
  });

  /// What was achieved.
  final Color track;

  /// Track still to run.
  final Color lane;

  /// The pace marker, for large marks only.
  final Color pace;

  /// The pace hue, dark enough for small marks and charts.
  final Color accent;
  final Color done;
  final Color ink;
  final Color muted;
  final Color surface;
  final Color line;

  @override
  Palette copyWith() => this;
  @override
  Palette lerp(Palette? other, double t) => t < 0.5 || other == null ? this : other;
}

extension PaletteContext on BuildContext {
  Palette get colors => Theme.of(this).extension<Palette>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

ThemeData buildTheme(String id, Brightness brightness) {
  final hue = _hues[id] ?? _hues['blue']!;
  final dark = brightness == Brightness.dark;
  final track = dark ? hue.$2 : hue.$1;
  final ground = dark ? const Color(0xFF0C1829) : const Color(0xFFF1F4F9);
  final surface = dark ? const Color(0xFF15243A) : Colors.white;
  final ink = dark ? const Color(0xFFF0F4FA) : const Color(0xFF0E1F38);
  final muted = dark ? const Color(0xFFA6B4C8) : const Color(0xFF52627A);
  final line = dark ? const Color(0xFF263A56) : const Color(0xFFDDE4EE);
  final onTrack = dark ? const Color(0xFF0C1829) : Colors.white;
  final palette = Palette(
    track: track,
    lane: Color.alphaBlend(track.withValues(alpha: dark ? .22 : .14), ground),
    pace: hue.$3,
    accent: dark ? hue.$3 : hue.$4,
    done: dark ? const Color(0xFF58CC9A) : const Color(0xFF0F7A4F),
    ink: ink,
    muted: muted,
    surface: surface,
    line: line,
  );
  final scheme = ColorScheme.fromSeed(seedColor: hue.$1, brightness: brightness).copyWith(
    primary: track,
    onPrimary: onTrack,
    surface: surface,
    onSurface: ink,
    onSurfaceVariant: muted,
    outline: muted,
    outlineVariant: line,
    secondaryContainer: palette.lane,
    onSecondaryContainer: ink,
    surfaceContainerLow: surface,
    surfaceContainerHigh: surface,
    error: dark ? const Color(0xFFFF9A93) : const Color(0xFFB3261E),
  );

  TextStyle t(double size, FontWeight w, {double height = 1.35, Color? color}) => TextStyle(
      fontFamily: 'Barlow', fontSize: size, fontWeight: w, height: height, color: color ?? ink);
  TextStyle board(double size, {double height = 1.05}) => TextStyle(
        fontFamily: 'BarlowCondensed',
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: height,
        color: ink,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  final button = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: ground,
    fontFamily: 'Barlow',
    extensions: [palette],
    textTheme: TextTheme(
      displayLarge: board(76, height: .95),
      displaySmall: board(38),
      headlineMedium: board(30),
      headlineSmall: board(24),
      titleLarge: board(22),
      titleMedium: t(17, FontWeight.w600),
      titleSmall: t(15, FontWeight.w600),
      bodyLarge: t(17, FontWeight.w400),
      bodyMedium: t(15.5, FontWeight.w400),
      bodySmall: t(14, FontWeight.w400, color: muted),
      labelLarge: t(16, FontWeight.w600),
      labelMedium: t(13, FontWeight.w500),
      labelSmall: t(12, FontWeight.w500),
    ),
    dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: ground,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: board(26),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(48, 50), shape: button),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: button,
        side: BorderSide(color: line, width: 1.5),
        foregroundColor: ink,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), shape: button),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ground,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: line),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: palette.lane,
      height: 68,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
    ),
    dialogTheme: DialogThemeData(backgroundColor: surface, surfaceTintColor: Colors.transparent),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
