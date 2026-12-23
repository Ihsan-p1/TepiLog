import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Warna dari Foto": no brand colour. A quiet grey ground and near-black
/// ink; places and photos lend their own colour to the UI around them.
class AppTheme {
  static const lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF111214),
    onPrimary: Color(0xFFF2F2F0),
    secondary: Color(0xFF111214),
    onSecondary: Color(0xFFF2F2F0),
    error: Color(0xFFC4321F),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFF2F2F0),
    onSurface: Color(0xFF111214),
    onSurfaceVariant: Color(0xFF5C5E64),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF8F8F6),
    surfaceContainer: Color(0xFFFFFFFF),
    surfaceContainerHigh: Color(0xFFE9E9E6),
    surfaceContainerHighest: Color(0xFFE2E2DF),
    outline: Color(0xFFCFCFCB),
    outlineVariant: Color(0xFFE2E2DF),
    shadow: Color(0xFF111214),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF111214),
    onInverseSurface: Color(0xFFF2F2F0),
    inversePrimary: Color(0xFFF2F2F0),
    surfaceTint: Colors.transparent,
  );

  static const darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFF2F2F0),
    onPrimary: Color(0xFF111214),
    secondary: Color(0xFFF2F2F0),
    onSecondary: Color(0xFF111214),
    error: Color(0xFFFF7B6B),
    onError: Color(0xFF111214),
    surface: Color(0xFF0B0B0C),
    onSurface: Color(0xFFF2F2F0),
    onSurfaceVariant: Color(0xFF9C9EA4),
    surfaceContainerLowest: Color(0xFF060607),
    surfaceContainerLow: Color(0xFF131315),
    surfaceContainer: Color(0xFF1A1A1C),
    surfaceContainerHigh: Color(0xFF232326),
    surfaceContainerHighest: Color(0xFF2C2C30),
    outline: Color(0xFF3A3A3F),
    outlineVariant: Color(0xFF2C2C30),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFF2F2F0),
    onInverseSurface: Color(0xFF111214),
    inversePrimary: Color(0xFF111214),
    surfaceTint: Colors.transparent,
  );

  /// A field with its label inside the box, above the text.
  static InputDecoration labelled(String label) => InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
      );

  /// A main button that is at work: disabled, but its text is the news.
  static ButtonStyle busyButton(ColorScheme scheme) => FilledButton.styleFrom(
        disabledBackgroundColor: scheme.surfaceContainerHigh,
        disabledForegroundColor: scheme.onSurface,
      );

  static ThemeData get light => _build(lightScheme);
  static ThemeData get dark => _build(darkScheme);

  static ThemeData _build(ColorScheme scheme) {
    // google_fonts has one family per weight, so bold has to be asked for here;
    // a later copyWith(fontWeight:) keeps the regular font file.
    final plain = ThemeData(brightness: scheme.brightness).textTheme;
    TextStyle? bold(TextStyle? style) => style?.copyWith(fontWeight: FontWeight.w700);
    final base = GoogleFonts.plusJakartaSansTextTheme(
      plain.copyWith(
        titleMedium: bold(plain.titleMedium),
        titleSmall: bold(plain.titleSmall),
        labelLarge: bold(plain.labelLarge),
        labelSmall: bold(plain.labelSmall),
      ),
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    // Titles: weight 800, tracking tightened with size (about -0.03em).
    TextStyle title(double size) => GoogleFonts.plusJakartaSans(
          fontSize: size,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.03 * size,
          height: 1.1,
          color: scheme.onSurface,
        );

    final radius = BorderRadius.circular(16);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: base.copyWith(
        displaySmall: title(34),
        headlineSmall: title(24),
        titleLarge: title(20),
        titleMedium: base.titleMedium?.copyWith(letterSpacing: -0.2),
        bodyLarge: base.bodyLarge?.copyWith(letterSpacing: -0.1),
        bodyMedium: base.bodyMedium?.copyWith(fontSize: 15, letterSpacing: -0.1),
        bodySmall: base.bodySmall?.copyWith(
          fontSize: 13,
          letterSpacing: 0,
          color: scheme.onSurfaceVariant,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        labelSmall: base.labelSmall?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: title(18),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(double.infinity, 54),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          backgroundColor: scheme.surfaceContainerHigh,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: radius),
          side: BorderSide.none,
          textStyle: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: _BoxBorder(borderRadius: radius, borderSide: BorderSide.none),
        enabledBorder: _BoxBorder(borderRadius: radius, borderSide: BorderSide.none),
        focusedBorder: _BoxBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.onSurface, width: 1.5),
        ),
        focusedErrorBorder: _BoxBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        errorBorder: _BoxBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        hintStyle: GoogleFonts.plusJakartaSans(color: scheme.onSurfaceVariant),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: GoogleFonts.plusJakartaSans(color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    );
  }
}

/// An outline that leaves the label inside the box. The plain one puts a
/// floating label on the line itself, which a filled box has not.
class _BoxBorder extends OutlineInputBorder {
  const _BoxBorder({super.borderRadius, super.borderSide});

  @override
  bool get isOutline => false;

  // No gap in the line for a label that is not on it.
  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) =>
      super.paint(canvas, rect, textDirection: textDirection);

  // A field animates between its borders. The plain versions would return a
  // plain outline here, and keep it once the animation is over.
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is _BoxBorder ? _mix(a, this, t) : null;

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is _BoxBorder ? _mix(this, b, t) : null;

  static _BoxBorder _mix(_BoxBorder a, _BoxBorder b, double t) => _BoxBorder(
        borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
        borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
      );
}
