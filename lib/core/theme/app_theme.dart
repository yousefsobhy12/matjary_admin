import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';

/// Light/Dark themes built from the Matjary tokens. [AppColors] is
/// the single source of truth; the [ColorScheme] is derived from
/// it so stock Material widgets pick up the identity automatically.
///
/// Fonts (bundled subsetted OFL assets, no runtime fetching):
/// Arabic = IBM Plex Sans Arabic, English = Bricolage Grotesque,
/// each the other's fallback for mixed-direction text.
abstract final class AppTheme {
  static const arabicFont = 'IBMPlexSansArabic';
  static const englishFont = 'BricolageGrotesque';

  static ThemeData light({Locale? locale}) => _build(
    brightness: Brightness.light,
    colors: AppColors.light,
    locale: locale,
  );

  static ThemeData dark({Locale? locale}) => _build(
    brightness: Brightness.dark,
    colors: AppColors.dark,
    locale: locale,
  );

  static ThemeData _build({
    required Brightness brightness,
    required AppColors colors,
    Locale? locale,
  }) {
    final dark = brightness == Brightness.dark;
    final arabic = locale?.languageCode == 'ar';
    final fontFamily = arabic ? arabicFont : englishFont;
    final fontFallback = [arabic ? englishFont : arabicFont];

    TextStyle style(
      double size,
      FontWeight weight, {
      double? height,
      double? spacing,
    }) => TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: arabic ? 0 : spacing,
      color: colors.textPrimary,
    );

    final textTheme = TextTheme(
      displaySmall: style(36, FontWeight.w700, height: 1.15, spacing: -0.5),
      headlineMedium: style(28, FontWeight.w700, height: 1.2, spacing: -0.4),
      headlineSmall: style(24, FontWeight.w700, height: 1.25, spacing: -0.3),
      titleLarge: style(20, FontWeight.w700, height: 1.3),
      titleMedium: style(16, FontWeight.w700, height: 1.35),
      titleSmall: style(14, FontWeight.w600, height: 1.35),
      bodyLarge: style(16, FontWeight.w400, height: 1.5),
      bodyMedium: style(14, FontWeight.w400, height: 1.5),
      bodySmall: style(
        12.5,
        FontWeight.w400,
        height: 1.45,
      ).copyWith(color: colors.textSecondary),
      labelLarge: style(14, FontWeight.w600, height: 1.3),
      labelMedium: style(12.5, FontWeight.w600, height: 1.3),
      labelSmall: style(11.5, FontWeight.w600, height: 1.3),
    );
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.accent,
      onSecondary: colors.onAccent,
      tertiary: colors.textAccent,
      onTertiary: colors.onPrimary,
      error: colors.error,
      onError: colors.onError,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      surfaceContainerHighest: colors.surfaceMuted,
      outline: colors.outline,
      outlineVariant: colors.surfaceMuted,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.glassBorder),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      textTheme: textTheme,
      // AuroraBackground (app.dart) is the backdrop; scaffolds
      // stay transparent so glass has something to refract.
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: colors.background,
      extensions: [colors],
      iconTheme: IconThemeData(color: colors.textSecondary),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.panel,
        hintStyle: TextStyle(color: colors.textSecondary),
        labelStyle: TextStyle(color: colors.textSecondary),
        prefixIconColor: colors.textSecondary,
        suffixIconColor: colors.textSecondary,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 1.8),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.error, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          backgroundColor: dark ? const Color(0xFF5B4BD6) : colors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: style(15, FontWeight.w700).copyWith(color: Colors.white),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          foregroundColor: colors.textPrimary,
          backgroundColor: colors.glass,
          side: BorderSide(color: colors.glassBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: style(15, FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.textAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: style(14, FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.panel,
        selectedColor: dark ? const Color(0xFF5B4BD6) : colors.primary,
        checkmarkColor: Colors.white,
        labelStyle: style(13, FontWeight.w600),
        secondaryLabelStyle: style(
          13,
          FontWeight.w600,
        ).copyWith(color: Colors.white),
        side: BorderSide(color: colors.glassBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      cardTheme: CardThemeData(
        color: colors.panel,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.glassBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colors.glassBorder),
        ),
        titleTextStyle: style(19, FontWeight.w700),
        contentTextStyle: style(14.5, FontWeight.w400, height: 1.5),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surface,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.glassBorder),
        ),
        textStyle: style(14, FontWeight.w500),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: dark ? const Color(0xFF1C2745) : colors.textPrimary,
        contentTextStyle: style(
          14,
          FontWeight.w600,
        ).copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colors.glassBorder),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : colors.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (dark ? const Color(0xFF5B4BD6) : colors.primary)
              : colors.surfaceMuted,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: dark ? colors.cyan : colors.primary,
        linearTrackColor: colors.surfaceMuted,
      ),
      navigationRailTheme: NavigationRailThemeData(
        // Transparent: the shell wraps the rail in GlassSurface.
        backgroundColor: Colors.transparent,
        indicatorColor: dark ? const Color(0xFF5B4BD6) : colors.primary,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        selectedIconTheme: const IconThemeData(color: Colors.white),
        // The label sits beside the indicator pill, on the rail
        // surface -- not on the indigo -- so it takes the indigo
        // itself (visible on the surface in both themes), while
        // the icon inside the pill keeps onPrimary.
        selectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFallback,
          color: colors.primary,
          fontWeight: FontWeight.w700,
        ),
        unselectedIconTheme: IconThemeData(color: colors.textSecondary),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFallback,
          color: colors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.surfaceMuted.withValues(alpha: dark ? 0.7 : 1),
      ),
    );
  }
}
