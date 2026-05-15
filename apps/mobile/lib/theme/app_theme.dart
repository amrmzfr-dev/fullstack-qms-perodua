import "package:flutter/material.dart";

abstract final class AppTokens {
  static const Color primary = Color(0xFFC8102E);
  static const Color primaryDark = Color(0xFF8A0A1E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFFFE5E9);
  static const Color onPrimaryContainer = Color(0xFF3D000A);
  static const Color surface = Color(0xFFF2F2F7);
  static const Color onSurface = Color(0xFF0F0F0F);
  static const Color surfaceContainer = Color(0xFFFFFFFF);
  static const Color outline = Color(0xFFE5E5EA);
  static const Color statusWaiting = Color(0xFFFF9500);
  static const Color statusServing = Color(0xFF34C759);
  static const Color statusCompleted = Color(0xFF8E8E93);
  static const Color statusCancelled = Color(0xFFC8102E);
  static const Color caption = Color(0xFF6C6C70);
  static const Color captionLight = Color(0xFFAEAEB2);

  static const double borderRadiusCard = 20;
  static const double borderRadiusButton = 14;
  static const double borderRadiusChip = 20;
  static const double paddingPageH = 20;
  static const double paddingPageV = 24;
  static const double paddingCard = 20;
  static const double buttonHeight = 56;

  static LinearGradient get primaryGradient => const LinearGradient(
        colors: [Color(0xFFD4132F), Color(0xFF8A0A1E)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get queueGradient => const LinearGradient(
        colors: [Color(0xFF1E72D4), Color(0xFF0D47A1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF000000).withValues(alpha: 0.07),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: const Color(0xFF000000).withValues(alpha: 0.03),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get primaryShadow => [
        BoxShadow(
          color: const Color(0xFFC8102E).withValues(alpha: 0.40),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get queueShadow => [
        BoxShadow(
          color: const Color(0xFF1565C0).withValues(alpha: 0.40),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
}

/// Dark palette (system dark mode). Primary / status / gradients unchanged per design.
abstract final class AppTokensDark {
  static const Color surface = Color(0xFF0F0F0F);
  static const Color onSurface = Color(0xFFF2F2F2);
  static const Color surfaceContainer = Color(0xFF1C1C1E);
  static const Color outline = Color(0xFF2C2C2E);
  static const Color caption = Color(0xFFAEAEB2);
  static const Color captionLight = Color(0xFF636366);
  static const Color scaffoldBg = Color(0xFF0F0F0F);
  static const Color appBarBg = Color(0xFF0F0F0F);
  static const Color cardBg = Color(0xFF1C1C1E);

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF000000).withValues(alpha: 0.40),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: const Color(0xFF000000).withValues(alpha: 0.25),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];
}

abstract final class AppTheme {
  static List<BoxShadow> cardShadow(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? AppTokensDark.cardShadow : AppTokens.cardShadow;
  }

  static ThemeData light() {
    final ThemeData base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: AppTokens.primary,
        onPrimary: AppTokens.onPrimary,
        primaryContainer: AppTokens.primaryContainer,
        onPrimaryContainer: AppTokens.onPrimaryContainer,
        secondary: const Color(0xFF1565C0),
        onSecondary: AppTokens.onPrimary,
        error: AppTokens.statusCancelled,
        onError: AppTokens.onPrimary,
        surface: AppTokens.surface,
        onSurface: AppTokens.onSurface,
        surfaceContainerHighest: AppTokens.surfaceContainer,
        outline: AppTokens.outline,
        onSurfaceVariant: AppTokens.caption,
      ),
      scaffoldBackgroundColor: AppTokens.surface,
    );

    final TextTheme textTheme = base.textTheme.copyWith(
      displayLarge: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: AppTokens.onSurface, letterSpacing: -0.5),
      headlineLarge: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppTokens.onSurface, letterSpacing: -0.3),
      headlineMedium: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTokens.onSurface, letterSpacing: -0.2),
      titleLarge: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTokens.onSurface, letterSpacing: -0.1),
      titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTokens.onSurface, letterSpacing: -0.1),
      titleSmall: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTokens.onSurface),
      bodyLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppTokens.onSurface),
      bodyMedium: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppTokens.onSurface),
      bodySmall: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppTokens.caption),
      labelLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTokens.onPrimary, letterSpacing: 0.1),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: AppTokens.surface,
        foregroundColor: AppTokens.onSurface,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: const IconThemeData(color: AppTokens.onSurface),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppTokens.buttonHeight),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton)),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppTokens.buttonHeight),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppTokens.primary,
          textStyle: textTheme.titleMedium?.copyWith(color: AppTokens.primary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
          borderSide: const BorderSide(color: AppTokens.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: AppTokens.captionLight, fontSize: 14),
      ),
    );
  }

  static ThemeData dark() {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppTokens.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppTokens.primary,
      onPrimary: AppTokens.onPrimary,
      primaryContainer: AppTokens.primaryContainer,
      onPrimaryContainer: AppTokens.onPrimaryContainer,
      surface: AppTokensDark.surface,
      onSurface: AppTokensDark.onSurface,
      surfaceContainerHighest: AppTokensDark.surfaceContainer,
      outline: AppTokensDark.outline,
      onSurfaceVariant: AppTokensDark.caption,
      error: AppTokens.statusCancelled,
      onError: AppTokens.onPrimary,
    );

    final ThemeData base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppTokensDark.scaffoldBg,
    );

    final TextTheme textTheme = base.textTheme.copyWith(
      displayLarge: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: AppTokensDark.onSurface, letterSpacing: -0.5),
      headlineLarge: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppTokensDark.onSurface, letterSpacing: -0.3),
      headlineMedium: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTokensDark.onSurface, letterSpacing: -0.2),
      titleLarge: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTokensDark.onSurface, letterSpacing: -0.1),
      titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTokensDark.onSurface, letterSpacing: -0.1),
      titleSmall: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTokensDark.onSurface),
      bodyLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppTokensDark.onSurface),
      bodyMedium: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppTokensDark.onSurface),
      bodySmall: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppTokensDark.caption),
      labelLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTokens.onPrimary, letterSpacing: 0.1),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: AppTokensDark.appBarBg,
        foregroundColor: AppTokensDark.onSurface,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: const IconThemeData(color: AppTokensDark.onSurface),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppTokens.buttonHeight),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton)),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppTokens.buttonHeight),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppTokens.primary,
          textStyle: textTheme.titleMedium?.copyWith(color: AppTokens.primary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokensDark.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
          borderSide: const BorderSide(color: AppTokens.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: AppTokensDark.captionLight, fontSize: 14),
      ),
    );
  }
}
