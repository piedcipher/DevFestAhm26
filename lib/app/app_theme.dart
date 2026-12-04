import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'package:devfestahm26/app/domain/track.dart';

/// App-specific design tokens that Material's [ColorScheme] doesn't cover
/// (card surfaces, borders, and muted text), so widgets can read
/// theme-aware colors instead of hardcoding hex values that would look
/// wrong in dark mode.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.pageBackground,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });

  final Color pageBackground;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  static const light = AppColors(
    pageBackground: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF7F7F7),
    border: Color(0xFFDDDDDD),
    textPrimary: Color(0xFF222222),
    textSecondary: Color(0xFF595959),
    textMuted: Color(0xFF666666),
  );

  static const dark = AppColors(
    pageBackground: Color(0xFF1F1E1D),
    surface: Color(0xFF2A2826),
    surfaceMuted: Color(0xFF35322F),
    border: Color(0xFF4A4642),
    textPrimary: Color(0xFFF2EEE8),
    textSecondary: Color(0xFFCFC8BF),
    textMuted: Color(0xFFB5ADA3),
  );

  @override
  AppColors copyWith({
    Color? pageBackground,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
  }) {
    return AppColors(
      pageBackground: pageBackground ?? this.pageBackground,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      pageBackground: Color.lerp(pageBackground, other.pageBackground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}

/// Shorthand so widgets can write `context.appColors` instead of
/// `Theme.of(context).extension<AppColors>()!`.
extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;

  Color get glassSurface => MediaQuery.highContrastOf(this)
      ? appColors.surface
      : appColors.surface.withValues(alpha: 0.90);

  List<BoxShadow> get softShadows => MediaQuery.highContrastOf(this)
      ? const []
      : [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(this).brightness == Brightness.dark ? 0.12 : 0.07,
            ),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.white.withValues(
              alpha: Theme.of(this).brightness == Brightness.dark ? 0.02 : 0.5,
            ),
            blurRadius: 10,
            offset: const Offset(-2, -3),
          ),
        ];
}

abstract final class AppTheme {
  static const _seedColor = Color(0xFFFF385C);

  static Color trackAccent(Track? track, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (track) {
      Track.mobile => dark ? const Color(0xFF92BBD7) : const Color(0xFF355F84),
      Track.webCloud =>
        dark ? const Color(0xFFDBA8BF) : const Color(0xFF824D6C),
      Track.startup => dark ? const Color(0xFFEEA588) : const Color(0xFF9C492C),
      Track.workshop =>
        dark ? const Color(0xFF97C5A5) : const Color(0xFF386A52),
      null => dark ? const Color(0xFFCAA8C9) : const Color(0xFF795178),
    };
  }

  static Color breakAccent(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFDDC18D)
      : const Color(0xFF785A25);

  static ThemeData light() => _build(Brightness.light, AppColors.light);

  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: brightness,
        ).copyWith(
          primary: brightness == Brightness.dark
              ? const Color(0xFFD08A6E)
              : null,
          surface: colors.surface,
          onSurface: colors.textPrimary,
        );
    final textTheme = GoogleFonts.spaceGroteskTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.pageBackground,
      extensions: [colors],
      // Use the classic ripple instead of Material 3's default InkSparkle,
      // which depends on a fragment shader some platforms can't paint.
      splashFactory: InkRipple.splashFactory,
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? colors.textPrimary
                : colors.border,
            width: states.contains(WidgetState.selected) ? 1.5 : 1,
          ),
        ),
        backgroundColor: colors.surface,
        selectedColor: colors.surfaceMuted,
        labelStyle: TextStyle(
          color: colors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.22),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.textPrimary
                : colors.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? colors.textPrimary
                : colors.textSecondary,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      textTheme: textTheme.copyWith(
        headlineMedium: textTheme.headlineMedium?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w800,
          height: 1.1,
          letterSpacing: -1,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          color: colors.textSecondary,
          height: 1.4,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: TextStyle(color: colors.textMuted),
        prefixIconColor: colors.textSecondary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
    );
  }
}
