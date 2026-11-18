import 'package:flutter/material.dart';

/// Brand palette taken from the app icon.
abstract final class Brand {
  static const navy = Color(0xFF111827);
  static const indigo = Color(0xFF4338CA);
  static const mint = Color(0xFF34D399);
}

/// Extra semantic colors for connection status (not covered by ColorScheme).
///
/// Read anywhere with `StatusColors.of(context)`.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({required this.connected, required this.connecting, required this.disconnected});

  final Color connected;
  final Color connecting;
  final Color disconnected;

  // Light values are the 700 shades: the 600 shades sit at ~3:1 on the light
  // surface, too close to the WCAG non-text minimum.
  static const light = StatusColors(
    connected: Color(0xFF047857),
    connecting: Color(0xFFB45309),
    disconnected: Color(0xFFB91C1C),
  );

  static const dark = StatusColors(
    connected: Brand.mint,
    connecting: Color(0xFFFBBF24),
    disconnected: Color(0xFFF87171),
  );

  static StatusColors of(BuildContext context) => Theme.of(context).extension<StatusColors>()!;

  @override
  StatusColors copyWith({Color? connected, Color? connecting, Color? disconnected}) => StatusColors(
    connected: connected ?? this.connected,
    connecting: connecting ?? this.connecting,
    disconnected: disconnected ?? this.disconnected,
  );

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) return this;
    return StatusColors(
      connected: Color.lerp(connected, other.connected, t)!,
      connecting: Color.lerp(connecting, other.connecting, t)!,
      disconnected: Color.lerp(disconnected, other.disconnected, t)!,
    );
  }
}

abstract final class AppTheme {
  // Contrast notes (WCAG 2.x): text pairs are >= 4.5:1, component boundaries
  // and icons (outline, status, secondary on surface) are >= 3:1.
  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Brand.indigo,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE0E7FF),
    onPrimaryContainer: Color(0xFF1E1B4B),
    secondary: Color(0xFF047857), // emerald-700: white text 5.5:1 (600 was 3.8:1)
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFD1FAE5),
    onSecondaryContainer: Color(0xFF064E3B),
    error: Color(0xFFB91C1C), // red-700: 5.2:1 on input fill (600 was 3.9:1)
    onError: Colors.white,
    surface: Color(0xFFF9FAFB),
    onSurface: Brand.navy,
    onSurfaceVariant: Color(0xFF4B5563),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFF3F4F6),
    surfaceContainer: Color(0xFFEEF0F3),
    surfaceContainerHigh: Color(0xFFE9EBEE),
    surfaceContainerHighest: Color(0xFFE5E7EB),
    outline: Color(0xFF6B7280), // gray-500: 4.6:1 on surface (gray-400 was 2.4:1)
    outlineVariant: Color(0xFFD1D5DB),
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF818CF8), // lighter indigo for contrast on navy
    onPrimary: Brand.navy,
    primaryContainer: Brand.indigo,
    onPrimaryContainer: Colors.white,
    secondary: Brand.mint,
    onSecondary: Brand.navy,
    secondaryContainer: Color(0xFF065F46),
    onSecondaryContainer: Color(0xFFD1FAE5),
    error: Color(0xFFF87171),
    onError: Brand.navy,
    surface: Brand.navy,
    onSurface: Color(0xFFF9FAFB),
    onSurfaceVariant: Color(0xFF9CA3AF),
    surfaceContainerLowest: Color(0xFF0B1120),
    surfaceContainerLow: Color(0xFF151C2C),
    surfaceContainer: Color(0xFF182030),
    surfaceContainerHigh: Color(0xFF1C2534),
    surfaceContainerHighest: Color(0xFF1F2937),
    outline: Color(0xFF7C8594), // 3.9:1 on input fill (gray-500 was 3.0:1)
    outlineVariant: Color(0xFF374151),
  );

  static ThemeData light() => _build(_lightScheme, StatusColors.light);
  static ThemeData dark() => _build(_darkScheme, StatusColors.dark);

  static ThemeData _build(ColorScheme scheme, StatusColors status) {
    final radius = BorderRadius.circular(12);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [status],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerHighest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      // Input borders use `outline`, not `outlineVariant`: the field boundary
      // must reach 3:1 against both the page and its own fill to be discernible.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: radius),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(borderRadius: radius),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.onSurface,
        contentTextStyle: TextStyle(color: scheme.surface),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    );
  }
}
