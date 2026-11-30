import 'package:material_ui/material_ui.dart';
import '../models/theme_preferences.dart';

class CanopyColors extends ThemeExtension<CanopyColors> {
  const CanopyColors({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentBright,
    required this.accentSoft,
    required this.onAccent,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSubtle;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentBright;
  final Color accentSoft;
  final Color onAccent;

  static CanopyColors of(BuildContext context) {
    return Theme.of(context).extension<CanopyColors>()!;
  }

  @override
  CanopyColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentBright,
    Color? accentSoft,
    Color? onAccent,
  }) {
    return CanopyColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentBright: accentBright ?? this.accentBright,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  CanopyColors lerp(ThemeExtension<CanopyColors>? other, double t) {
    if (other is! CanopyColors) return this;
    return CanopyColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentBright: Color.lerp(accentBright, other.accentBright, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}

class AppTheme {
  static CanopyColors paletteFor(ThemePreferences prefs) {
    final accent = prefs.accentColor;
    final hsl = HSLColor.fromColor(accent);
    final isDark = prefs.surfacePreset.isDark;

    // Ensure readable interactive accent on dark vs light backgrounds
    final accentBright = isDark
        ? hsl
            .withLightness((hsl.lightness + 0.16).clamp(0.48, 0.72))
            .withSaturation((hsl.saturation + 0.05).clamp(0.25, 0.80))
            .toColor()
        : hsl
            .withLightness((hsl.lightness - 0.08).clamp(0.24, 0.44))
            .toColor();

    final onAccent =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
            ? const Color(0xFFF3F7F5)
            : const Color(0xFF0E1311);

    switch (prefs.surfacePreset) {
      case SurfacePreset.obsidianForest:
        return CanopyColors(
          canvas: const Color(0xFF0C110F),
          surface: const Color(0xFF131A17),
          surfaceElevated: const Color(0xFF19221E),
          surfaceSubtle: const Color(0xFF101614),
          border: const Color(0xFF23302A),
          borderStrong: const Color(0xFF31443B),
          textPrimary: const Color(0xFFEDF3F0),
          textSecondary: const Color(0xFFA0B2A8),
          textMuted: const Color(0xFF6A7D73),
          accent: accent,
          accentBright: accentBright,
          accentSoft: Color.alphaBlend(
            accent.withValues(alpha: 0.18),
            const Color(0xFF131A17),
          ),
          onAccent: onAccent,
        );
      case SurfacePreset.midnightSlate:
        return CanopyColors(
          canvas: const Color(0xFF0D1016),
          surface: const Color(0xFF141922),
          surfaceElevated: const Color(0xFF1B222E),
          surfaceSubtle: const Color(0xFF10141C),
          border: const Color(0xFF252E3D),
          borderStrong: const Color(0xFF344156),
          textPrimary: const Color(0xFFEEF2F7),
          textSecondary: const Color(0xFF9EAAB9),
          textMuted: const Color(0xFF697689),
          accent: accent,
          accentBright: accentBright,
          accentSoft: Color.alphaBlend(
            accent.withValues(alpha: 0.18),
            const Color(0xFF141922),
          ),
          onAccent: onAccent,
        );
      case SurfacePreset.warmCharcoal:
        return CanopyColors(
          canvas: const Color(0xFF121110),
          surface: const Color(0xFF1A1816),
          surfaceElevated: const Color(0xFF23201D),
          surfaceSubtle: const Color(0xFF161412),
          border: const Color(0xFF2E2A26),
          borderStrong: const Color(0xFF423C36),
          textPrimary: const Color(0xFFF3F0EC),
          textSecondary: const Color(0xFFB2ABA3),
          textMuted: const Color(0xFF7D766F),
          accent: accent,
          accentBright: accentBright,
          accentSoft: Color.alphaBlend(
            accent.withValues(alpha: 0.18),
            const Color(0xFF1A1816),
          ),
          onAccent: onAccent,
        );
      case SurfacePreset.softLinen:
        return CanopyColors(
          canvas: const Color(0xFFF5F7F5),
          surface: const Color(0xFFFFFFFF),
          surfaceElevated: const Color(0xFFEDF1EE),
          surfaceSubtle: const Color(0xFFF0F3F1),
          border: const Color(0xFFDCE3DE),
          borderStrong: const Color(0xFFC1CDC5),
          textPrimary: const Color(0xFF16201B),
          textSecondary: const Color(0xFF4E6056),
          textMuted: const Color(0xFF7E9086),
          accent: accent,
          accentBright: accentBright,
          accentSoft: Color.alphaBlend(
            accent.withValues(alpha: 0.12),
            const Color(0xFFFFFFFF),
          ),
          onAccent: onAccent,
        );
    }
  }

  static ThemeData build(ThemePreferences prefs) {
    final c = paletteFor(prefs);
    final isDark = prefs.surfacePreset.isDark;

    final colorScheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: c.accent,
      onPrimary: c.onAccent,
      primaryContainer: c.accentSoft,
      onPrimaryContainer: c.accentBright,
      secondary: c.accentBright,
      onSecondary: c.onAccent,
      secondaryContainer: c.surfaceElevated,
      onSecondaryContainer: c.textPrimary,
      surface: c.surface,
      onSurface: c.textPrimary,
      surfaceContainerLowest: c.canvas,
      surfaceContainerLow: c.surfaceSubtle,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceElevated,
      surfaceContainerHighest: c.surfaceElevated,
      onSurfaceVariant: c.textSecondary,
      outline: c.border,
      outlineVariant: c.border,
      error: const Color(0xFFD65D62),
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.canvas,
      extensions: [c],
      dividerColor: c.border,
      dividerTheme: DividerThemeData(
        color: c.border,
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
          color: c.textPrimary,
          height: 1.25,
        ),
        headlineSmall: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: c.textPrimary,
          height: 1.3,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: c.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
        ),
        titleSmall: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          color: c.textPrimary,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          color: c.textSecondary,
          height: 1.45,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: c.textMuted,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: c.textSecondary,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
          color: c.textMuted,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.borderStrong),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          side: BorderSide(color: c.borderStrong),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        hintStyle: TextStyle(color: c.textMuted, fontSize: 14),
        labelStyle: TextStyle(color: c.textSecondary, fontSize: 13.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.accentBright, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          side: BorderSide(color: c.borderStrong),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.accentBright,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceElevated,
        selectedColor: c.accentSoft,
        side: BorderSide(color: c.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: TextStyle(color: c.textPrimary, fontSize: 12.5),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return c.onAccent;
          return c.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return c.accent;
          return c.surfaceElevated;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return c.borderStrong;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.surfaceElevated,
        contentTextStyle: TextStyle(color: c.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.borderStrong),
        ),
      ),
    );
  }
}
