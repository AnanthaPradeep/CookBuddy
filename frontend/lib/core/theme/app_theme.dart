import "package:flutter/material.dart";

class AppTheme {
  static const _primary = Color(0xFFF26A3D);
  static const _secondary = Color(0xFFF4A261);
  static const _tertiary = Color(0xFFFFD7B8);
  static const _textPrimary = Color(0xFF1A1613);
  static const _textSecondary = Color(0xFF2F2721);
  static const _surfaceLight = Color(0xFFFFFFFF);
  static const _surfaceVariantLight = Color(0xFFF4E9E1);
  static const _backgroundLight = Color(0xFFFDF7F2);
  static const _outlineLight = Color(0xFFDCC8BB);

  static const _primaryDark = Color(0xFFF59E79);
  static const _secondaryDark = Color(0xFFF6BD8A);
  static const _tertiaryDark = Color(0xFFFBD7B7);
  static const _surfaceDark = Color(0xFF1D1916);
  static const _surfaceVariantDark = Color(0xFF2D2622);
  static const _backgroundDark = Color(0xFF141211);
  static const _onSurfaceDark = Color(0xFFF7F1EC);
  static const _onSurfaceVariantDark = Color(0xFFEEE4DB);
  static const _outlineDark = Color(0xFF52483F);

  static TextTheme _textTheme(Brightness brightness) {
    final base = ThemeData(brightness: brightness).textTheme;
    return base.copyWith(
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: base.bodyLarge?.copyWith(height: 1.35),
      bodyMedium: base.bodyMedium?.copyWith(height: 1.35),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  static ThemeData lightTheme = _buildTheme(Brightness.light);

  static ThemeData darkTheme = _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final scheme = isLight
        ? const ColorScheme.light(
            primary: _primary,
            onPrimary: Colors.white,
            primaryContainer: Color(0xFFFFD7C6),
            onPrimaryContainer: Color(0xFF4B1F12),
            secondary: _secondary,
            onSecondary: Colors.white,
            secondaryContainer: Color(0xFFFFE6CC),
            onSecondaryContainer: Color(0xFF4A2C18),
            tertiary: _tertiary,
            onTertiary: Color(0xFF4A2A16),
            tertiaryContainer: Color(0xFFFFEBDD),
            onTertiaryContainer: Color(0xFF4A2C18),
            error: Color(0xFFB3261E),
            onError: Colors.white,
            errorContainer: Color(0xFFF9DEDC),
            onErrorContainer: Color(0xFF410E0B),
            surface: _surfaceLight,
            onSurface: _textPrimary,
            surfaceContainerHighest: _surfaceVariantLight,
            onSurfaceVariant: _textSecondary,
            outline: _outlineLight,
            shadow: Color(0xFF2A221E),
            scrim: Color(0xFF2A221E),
            inverseSurface: Color(0xFF2B2622),
            onInverseSurface: Color(0xFFF9F2EC),
            inversePrimary: Color(0xFFFFBEA2),
          )
        : const ColorScheme.dark(
            primary: _primaryDark,
            onPrimary: Color(0xFF4B1F12),
            primaryContainer: Color(0xFF7A3A22),
            onPrimaryContainer: Color(0xFFFFD7C6),
            secondary: _secondaryDark,
            onSecondary: Color(0xFF4A2C18),
            secondaryContainer: Color(0xFF6A3B24),
            onSecondaryContainer: Color(0xFFFFE6CC),
            tertiary: _tertiaryDark,
            onTertiary: Color(0xFF4A2A16),
            tertiaryContainer: Color(0xFF6B4C34),
            onTertiaryContainer: Color(0xFFFFEBDD),
            error: Color(0xFFF2B8B5),
            onError: Color(0xFF601410),
            errorContainer: Color(0xFF8C1D18),
            onErrorContainer: Color(0xFFF9DEDC),
            surface: _surfaceDark,
            onSurface: _onSurfaceDark,
            surfaceContainerHighest: _surfaceVariantDark,
            onSurfaceVariant: _onSurfaceVariantDark,
            outline: _outlineDark,
            shadow: Color(0xFF0A0908),
            scrim: Color(0xFF0A0908),
            inverseSurface: Color(0xFFF7F1EC),
            onInverseSurface: Color(0xFF141211),
            inversePrimary: _primary,
          );

    final visuals = AppVisuals(
      brandGradient: LinearGradient(
        colors: [scheme.primary, scheme.secondary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      overlayGradient: LinearGradient(
        colors: [
          scheme.scrim.withValues(alpha: isLight ? 0.6 : 0.75),
          Colors.transparent,
        ],
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
      ),
      overlayGradientTop: LinearGradient(
        colors: [
          Colors.transparent,
          scheme.scrim.withValues(alpha: isLight ? 0.55 : 0.7),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      glassBackground: scheme.scrim.withValues(alpha: isLight ? 0.35 : 0.5),
      glassBorder: (isLight ? scheme.onPrimary : scheme.onSurface).withValues(
        alpha: 0.2,
      ),
      pillBackground: (isLight ? scheme.onPrimary : scheme.onSurface)
          .withValues(alpha: 0.2),
      pillBorder: (isLight ? scheme.onPrimary : scheme.onSurface).withValues(
        alpha: 0.25,
      ),
      pillTextColor: isLight ? scheme.onPrimary : scheme.onSurface,
      headerIconForeground: isLight ? scheme.onPrimary : scheme.onSurface,
      shadowColor: scheme.shadow,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: isLight ? _backgroundLight : _backgroundDark,
      textTheme: _textTheme(brightness),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      chipTheme: ChipThemeData(
        selectedColor: scheme.primaryContainer,
        backgroundColor: scheme.surfaceContainerHighest,
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.6)),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: scheme.primary.withValues(alpha: 0.6)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.onSurface.withValues(alpha: 0.5),
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        backgroundColor: scheme.surface,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outline.withValues(alpha: 0.6),
        thickness: 1,
      ),
      extensions: [visuals],
    );
  }
}

class AppVisuals extends ThemeExtension<AppVisuals> {
  const AppVisuals({
    required this.brandGradient,
    required this.overlayGradient,
    required this.overlayGradientTop,
    required this.glassBackground,
    required this.glassBorder,
    required this.pillBackground,
    required this.pillBorder,
    required this.pillTextColor,
    required this.headerIconForeground,
    required this.shadowColor,
  });

  final Gradient brandGradient;
  final Gradient overlayGradient;
  final Gradient overlayGradientTop;
  final Color glassBackground;
  final Color glassBorder;
  final Color pillBackground;
  final Color pillBorder;
  final Color pillTextColor;
  final Color headerIconForeground;
  final Color shadowColor;

  @override
  AppVisuals copyWith({
    Gradient? brandGradient,
    Gradient? overlayGradient,
    Gradient? overlayGradientTop,
    Color? glassBackground,
    Color? glassBorder,
    Color? pillBackground,
    Color? pillBorder,
    Color? pillTextColor,
    Color? headerIconForeground,
    Color? shadowColor,
  }) {
    return AppVisuals(
      brandGradient: brandGradient ?? this.brandGradient,
      overlayGradient: overlayGradient ?? this.overlayGradient,
      overlayGradientTop: overlayGradientTop ?? this.overlayGradientTop,
      glassBackground: glassBackground ?? this.glassBackground,
      glassBorder: glassBorder ?? this.glassBorder,
      pillBackground: pillBackground ?? this.pillBackground,
      pillBorder: pillBorder ?? this.pillBorder,
      pillTextColor: pillTextColor ?? this.pillTextColor,
      headerIconForeground: headerIconForeground ?? this.headerIconForeground,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  ThemeExtension<AppVisuals> lerp(ThemeExtension<AppVisuals>? other, double t) {
    if (other is! AppVisuals) return this;
    return AppVisuals(
      brandGradient: Gradient.lerp(brandGradient, other.brandGradient, t)!,
      overlayGradient: Gradient.lerp(
        overlayGradient,
        other.overlayGradient,
        t,
      )!,
      overlayGradientTop: Gradient.lerp(
        overlayGradientTop,
        other.overlayGradientTop,
        t,
      )!,
      glassBackground: Color.lerp(glassBackground, other.glassBackground, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      pillBackground: Color.lerp(pillBackground, other.pillBackground, t)!,
      pillBorder: Color.lerp(pillBorder, other.pillBorder, t)!,
      pillTextColor: Color.lerp(pillTextColor, other.pillTextColor, t)!,
      headerIconForeground: Color.lerp(
        headerIconForeground,
        other.headerIconForeground,
        t,
      )!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

extension AppThemeX on BuildContext {
  AppVisuals get appVisuals =>
      Theme.of(this).extension<AppVisuals>() ??
      const AppVisuals(
        brandGradient: LinearGradient(
          colors: [Colors.transparent, Colors.transparent],
        ),
        overlayGradient: LinearGradient(
          colors: [Colors.transparent, Colors.transparent],
        ),
        overlayGradientTop: LinearGradient(
          colors: [Colors.transparent, Colors.transparent],
        ),
        glassBackground: Colors.transparent,
        glassBorder: Colors.transparent,
        pillBackground: Colors.transparent,
        pillBorder: Colors.transparent,
        pillTextColor: Colors.transparent,
        headerIconForeground: Colors.transparent,
        shadowColor: Colors.transparent,
      );
}
