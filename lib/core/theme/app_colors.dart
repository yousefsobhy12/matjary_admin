import 'package:material_ui/material_ui.dart';

/// Matjary color tokens: indigo primary, warm amber accent.
/// Light mode is the liquid-glass direction (soft indigo/amber
/// aurora, frosted surfaces); dark mode is the neon bento
/// direction (navy-black, indigo/cyan/amber glows, dark glass).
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
    required this.glass,
    required this.glassBorder,
    required this.panel,
    required this.auroraIndigo,
    required this.auroraAmber,
    required this.auroraCyan,
    required this.glow,
    required this.cyan,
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

  /// Translucent frosted-glass fill (sidebar, topbar, stat cards,
  /// dialogs, auth card). Paired with a backdrop blur by
  /// GlassSurface; never used for table rows.
  final Color glass;

  /// Hairline border on glass/panel surfaces.
  final Color glassBorder;

  /// Near-solid panel fill for data surfaces (tables, section
  /// cards): readable first, glassy second.
  final Color panel;

  /// Aurora background wash colors (indigo / amber / cyan).
  final Color auroraIndigo;
  final Color auroraAmber;
  final Color auroraCyan;

  /// Colored shadow tint for selected/hero surfaces. Subtle in
  /// light mode, neon in dark mode.
  final Color glow;

  /// Neon cyan accent (dark-mode shipped/chart highlights).
  final Color cyan;

  static const light = AppColors(
    background: Color(0xFFECEFF9),
    surface: Color(0xFFFBFCFF),
    surfaceMuted: Color(0xFFDCE3F2),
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
    glass: Color(0x8CFFFFFF),
    glassBorder: Color(0xB3FFFFFF),
    panel: Color(0xD9FFFFFF),
    auroraIndigo: Color(0xFF9D8FF5),
    auroraAmber: Color(0xFFF6C177),
    auroraCyan: Color(0xFF8FD8EC),
    glow: Color(0xFF5B4BD6),
    cyan: Color(0xFF0E7C9B),
  );

  static const dark = AppColors(
    background: Color(0xFF070B18),
    surface: Color(0xFF121B33),
    surfaceMuted: Color(0xFF22304F),
    primary: Color(0xFF9D8FF5),
    onPrimary: Color(0xFF17103A),
    accent: Color(0xFFF5B74D),
    onAccent: Color(0xFF33230A),
    textPrimary: Color(0xFFEAF1FB),
    textSecondary: Color(0xFFB7C6DE),
    textAccent: Color(0xFFB7ABFA),
    error: Color(0xFFFF8A80),
    onError: Color(0xFF2A0E0B),
    outline: Color(0xFF7C93B0),
    glass: Color(0x148B7CF0),
    glassBorder: Color(0x33FFFFFF),
    panel: Color(0xE0121A30),
    auroraIndigo: Color(0xFF4B3BC4),
    auroraAmber: Color(0xFFB96A1B),
    auroraCyan: Color(0xFF0E6E8C),
    glow: Color(0xFF7C6CF0),
    cyan: Color(0xFF38E1FF),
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
    Color? glass,
    Color? glassBorder,
    Color? panel,
    Color? auroraIndigo,
    Color? auroraAmber,
    Color? auroraCyan,
    Color? glow,
    Color? cyan,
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
      glass: glass ?? this.glass,
      glassBorder: glassBorder ?? this.glassBorder,
      panel: panel ?? this.panel,
      auroraIndigo: auroraIndigo ?? this.auroraIndigo,
      auroraAmber: auroraAmber ?? this.auroraAmber,
      auroraCyan: auroraCyan ?? this.auroraCyan,
      glow: glow ?? this.glow,
      cyan: cyan ?? this.cyan,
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
      glass: Color.lerp(glass, other.glass, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      auroraIndigo: Color.lerp(auroraIndigo, other.auroraIndigo, t)!,
      auroraAmber: Color.lerp(auroraAmber, other.auroraAmber, t)!,
      auroraCyan: Color.lerp(auroraCyan, other.auroraCyan, t)!,
      glow: Color.lerp(glow, other.glow, t)!,
      cyan: Color.lerp(cyan, other.cyan, t)!,
    );
  }
}

/// `context.colors` shorthand, as in Matjary.
extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
