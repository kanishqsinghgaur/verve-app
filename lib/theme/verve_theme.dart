import 'package:material_ui/material_ui.dart';

/// Design tokens from `verve_design_system.md` (Light Warm Ivory + Peacock Teal
/// & Marigold Saffron; Dark Deep Pine + Teal Mint & Amber).
@immutable
class VervePalette extends ThemeExtension<VervePalette> {
  const VervePalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.error,
    required this.background,
    required this.surface,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.isDark,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color error;
  final Color background;
  final Color surface;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final bool isDark;

  static const VervePalette light = VervePalette(
    primary: Color(0xFF00443E),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF0B5D56),
    onPrimaryContainer: Color(0xFFA7F3D0),
    secondary: Color(0xFF92400E),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFF59E0B),
    onSecondaryContainer: Color(0xFF451A03),
    success: Color(0xFF15803D),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFDCFCE7),
    onSuccessContainer: Color(0xFF14532D),
    error: Color(0xFFBA1A1A),
    background: Color(0xFFFFFBF5),
    surface: Color(0xFFFFFBF5),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF7F1E5),
    surfaceContainer: Color(0xFFEFE6D5),
    surfaceContainerHigh: Color(0xFFE7DCC8),
    onSurface: Color(0xFF1C1917),
    onSurfaceVariant: Color(0xFF44403C),
    outline: Color(0xFF78716C),
    outlineVariant: Color(0xFFD6CEC2),
    isDark: false,
  );

  static const VervePalette dark = VervePalette(
    primary: Color(0xFF5EEAD4),
    onPrimary: Color(0xFF003733),
    primaryContainer: Color(0xFF0B5D56),
    onPrimaryContainer: Color(0xFFA7F3D0),
    secondary: Color(0xFFFBBF24),
    onSecondary: Color(0xFF451A03),
    secondaryContainer: Color(0xFFB45309),
    onSecondaryContainer: Color(0xFFFEF3C7),
    success: Color(0xFF4ADE80),
    onSuccess: Color(0xFF052E16),
    successContainer: Color(0xFF14532D),
    onSuccessContainer: Color(0xFFDCFCE7),
    error: Color(0xFFFFB4AB),
    background: Color(0xFF101413),
    surface: Color(0xFF101413),
    surfaceContainerLowest: Color(0xFF0B0F0E),
    surfaceContainerLow: Color(0xFF191C1C),
    surfaceContainer: Color(0xFF1D2020),
    surfaceContainerHigh: Color(0xFF272B2A),
    onSurface: Color(0xFFE7E5E4),
    onSurfaceVariant: Color(0xFFD6D3D1),
    outline: Color(0xFFA8A29E),
    outlineVariant: Color(0xFF3F4947),
    isDark: true,
  );

  @override
  VervePalette copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? error,
    Color? background,
    Color? surface,
    Color? surfaceContainerLowest,
    Color? surfaceContainerLow,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? outline,
    Color? outlineVariant,
    bool? isDark,
  }) {
    return VervePalette(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      error: error ?? this.error,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceContainerLowest:
          surfaceContainerLowest ?? this.surfaceContainerLowest,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  VervePalette lerp(ThemeExtension<VervePalette>? other, double t) {
    if (other is! VervePalette) return this;
    return VervePalette(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimaryContainer:
          Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      secondaryContainer:
          Color.lerp(secondaryContainer, other.secondaryContainer, t)!,
      onSecondaryContainer:
          Color.lerp(onSecondaryContainer, other.onSecondaryContainer, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      error: Color.lerp(error, other.error, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceContainerLowest:
          Color.lerp(surfaceContainerLowest, other.surfaceContainerLowest, t)!,
      surfaceContainerLow:
          Color.lerp(surfaceContainerLow, other.surfaceContainerLow, t)!,
      surfaceContainer: Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceContainerHigh:
          Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant: Color.lerp(onSurfaceVariant, other.onSurfaceVariant, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension VerveThemeContext on BuildContext {
  VervePalette get verve =>
      Theme.of(this).extension<VervePalette>() ?? VervePalette.light;
}

class VerveRadii {
  static const double sm = 8;
  static const double base = 12;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 24;
  static const double full = 9999;
}

class VerveType {
  static const String displayFont = 'SpaceGrotesk';
  static const String bodyFont = 'InstrumentSans';
  static const String monoFont = 'SpaceMono';

  static TextStyle displayLgMobile(Color color) => TextStyle(
        fontFamily: displayFont,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 34 / 28,
        letterSpacing: -0.4,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle headlineMd(Color color) => TextStyle(
        fontFamily: displayFont,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 26 / 20,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle titleLg(Color color) => TextStyle(
        fontFamily: displayFont,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        letterSpacing: -0.1,
        color: color,
      );

  static TextStyle titleMd(Color color) => TextStyle(
        fontFamily: bodyFont,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 20 / 15,
        color: color,
      );

  static TextStyle bodyMd(Color color) => TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: color,
      );

  static TextStyle bodySm(Color color) => TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelLg(Color color) => TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 18 / 14,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelMd(Color color) => TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.2,
        color: color,
      );

  static TextStyle labelSm(Color color) => TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 14 / 12,
        letterSpacing: 0.2,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle monoLg(Color color) => TextStyle(
        fontFamily: monoFont,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.3,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle monoMd(Color color) => TextStyle(
        fontFamily: monoFont,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 18 / 14,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle monoSm(Color color) => TextStyle(
        fontFamily: monoFont,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

ThemeData buildVerveTheme(VervePalette p) {
  final brightness = p.isDark ? Brightness.dark : Brightness.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.primary,
    onPrimary: p.onPrimary,
    primaryContainer: p.primaryContainer,
    onPrimaryContainer: p.onPrimaryContainer,
    secondary: p.secondary,
    onSecondary: p.onSecondary,
    secondaryContainer: p.secondaryContainer,
    onSecondaryContainer: p.onSecondaryContainer,
    error: p.error,
    onError: Colors.white,
    surface: p.surface,
    onSurface: p.onSurface,
    onSurfaceVariant: p.onSurfaceVariant,
    outline: p.outline,
    outlineVariant: p.outlineVariant,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.background,
    fontFamily: VerveType.bodyFont,
    extensions: [p],
    dividerColor: p.outlineVariant,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.isDark ? p.surfaceContainerHigh : const Color(0xFF1C1917),
      contentTextStyle: VerveType.bodyMd(Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VerveRadii.md),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(VerveRadii.lg)),
      ),
    ),
  );
}

/// Formats a rupee value using Indian grouping (e.g. `₹18,450.00`).
String formatInr(double value, {bool decimals = true, bool showPlus = false}) {
  final neg = value < 0;
  final abs = value.abs();
  final fixed = decimals ? abs.toStringAsFixed(2) : abs.round().toString();
  final parts = fixed.split('.');
  final intPart = parts[0];
  String grouped;
  if (intPart.length <= 3) {
    grouped = intPart;
  } else {
    final last3 = intPart.substring(intPart.length - 3);
    var rest = intPart.substring(0, intPart.length - 3);
    final chunks = <String>[];
    while (rest.length > 2) {
      chunks.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) chunks.insert(0, rest);
    grouped = '${chunks.join(',')},$last3';
  }
  final numStr = decimals ? '$grouped.${parts[1]}' : grouped;
  if (neg) return '-₹$numStr';
  if (showPlus && value > 0) return '+₹$numStr';
  return '₹$numStr';
}
