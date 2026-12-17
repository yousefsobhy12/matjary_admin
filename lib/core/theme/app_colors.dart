import 'package:material_ui/material_ui.dart';

/// Matjary color tokens, shared with the customer app so the dashboard
/// reads as the same product: indigo primary, warm amber accent,
/// blue-grey light background, deep navy dark background.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textAccent,
    required this.error,
    required this.onError,
    required this.outline,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color onAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textAccent;
  final Color error;
  final Color onError;
  final Color outline;

  static const light = AppColors(
    background: Color(0xFFF2F5FA),
    surface: Color(0xFFF7F9FC),
    surfaceMuted: Color(0xFFE2EAF4),
    primary: Color(0xFF5B4BD6),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFF2A93B),
    onAccent: Color(0xFF3A2703),
    textPrimary: Color(0xFF101E33),
    textSecondary: Color(0xFF44566E),
    textAccent: Color(0xFF4636B8),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    outline: Color(0xFF5F738C),
  );

  static const dark = AppColors(
    background: Color(0xFF0A1628),
    surface: Color(0xFF12233C),
    surfaceMuted: Color(0xFF1B3050),
    primary: Color(0xFF9D8FF5),
    onPrimary: Color(0xFF17103A),
    accent: Color(0xFFF5B74D),
    onAccent: Color(0xFF33230A),
    textPrimary: Color(0xFFEAF1FB),
    textSecondary: Color(0xFFA9BCD4),
    textAccent: Color(0xFFB7ABFA),
    error: Color(0xFFFF8A80),
    onError: Color(0xFF2A0E0B),
    outline: Color(0xFF7C93B0),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? onAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textAccent,
    Color? error,
    Color? onError,
    Color? outline,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textAccent: textAccent ?? this.textAccent,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      outline: outline ?? this.outline,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textAccent: Color.lerp(textAccent, other.textAccent, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
    );
  }
}

/// `context.colors` shorthand, as in Matjary.
extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
