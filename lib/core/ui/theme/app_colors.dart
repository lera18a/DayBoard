import 'package:material_ui/material_ui.dart';

/// Light palette tokens kept for tests and for the default fallback palette.
abstract final class AppColors {
  static const Color background = Color(0xFFF7F1E7);
  static const Color surface = Color(0xFFFFFCF7);
  static const Color softSurface = Color(0xFFF0E6D8);
  static const Color accent = Color(0xFFE3D0B8);
  static const Color primary = Color(0xFF826243);
  static const Color primaryDark = Color(0xFF66492F);
  static const Color onPrimary = Color(0xFFFFF9F1);
  static const Color ink = Color(0xFF2E2720);
  static const Color muted = Color(0xFF6E6255);
  static const Color border = Color(0xFFE5D8C6);
  static const Color success = Color(0xFF3E7A5A);
  static const Color warning = Color(0xFFA15C00);
  static const Color error = Color(0xFFB3261E);
  static const Color info = Color(0xFF4C6FA8);

  // Backwards-compatible aliases for the old pink token names.
  static const Color pinkSurface = softSurface;
  static const Color pinkAccent = accent;
}

abstract final class AppDarkColors {
  static const Color background = Color(0xFF17130F);
  static const Color surface = Color(0xFF221C16);
  static const Color softSurface = Color(0xFF2C241D);
  static const Color accent = Color(0xFF3B3024);
  static const Color primary = Color(0xFFD6B78F);
  static const Color primaryDark = Color(0xFFA9855F);
  static const Color onPrimary = Color(0xFF241A12);
  static const Color ink = Color(0xFFF4EBDF);
  static const Color muted = Color(0xFFB9A896);
  static const Color border = Color(0xFF3B3026);
  static const Color success = Color(0xFF8BC7A3);
  static const Color warning = Color(0xFFE6B76A);
  static const Color error = Color(0xFFFFB4A8);
  static const Color info = Color(0xFFAFC7FF);
}

/// Colour tokens exposed through the theme so the same widgets work in both
/// light and dark mode.
@immutable
final class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.softSurface,
    required this.accent,
    required this.primary,
    required this.primaryDark,
    required this.onPrimary,
    required this.ink,
    required this.muted,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
  });

  static const AppPalette light = AppPalette(
    background: AppColors.background,
    surface: AppColors.surface,
    softSurface: AppColors.softSurface,
    accent: AppColors.accent,
    primary: AppColors.primary,
    primaryDark: AppColors.primaryDark,
    onPrimary: AppColors.onPrimary,
    ink: AppColors.ink,
    muted: AppColors.muted,
    border: AppColors.border,
    success: AppColors.success,
    warning: AppColors.warning,
    error: AppColors.error,
    info: AppColors.info,
  );

  static const AppPalette dark = AppPalette(
    background: AppDarkColors.background,
    surface: AppDarkColors.surface,
    softSurface: AppDarkColors.softSurface,
    accent: AppDarkColors.accent,
    primary: AppDarkColors.primary,
    primaryDark: AppDarkColors.primaryDark,
    onPrimary: AppDarkColors.onPrimary,
    ink: AppDarkColors.ink,
    muted: AppDarkColors.muted,
    border: AppDarkColors.border,
    success: AppDarkColors.success,
    warning: AppDarkColors.warning,
    error: AppDarkColors.error,
    info: AppDarkColors.info,
  );

  final Color background;
  final Color surface;
  final Color softSurface;
  final Color accent;
  final Color primary;
  final Color primaryDark;
  final Color onPrimary;
  final Color ink;
  final Color muted;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;

  bool get isDark => background.computeLuminance() < 0.2;

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? softSurface,
    Color? accent,
    Color? primary,
    Color? primaryDark,
    Color? onPrimary,
    Color? ink,
    Color? muted,
    Color? border,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      softSurface: softSurface ?? this.softSurface,
      accent: accent ?? this.accent,
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      onPrimary: onPrimary ?? this.onPrimary,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      info: info ?? this.info,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) {
      return this;
    }
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      softSurface: Color.lerp(softSurface, other.softSurface, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get appColors {
    return Theme.of(this).extension<AppPalette>() ??
        (Theme.of(this).brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }
}
