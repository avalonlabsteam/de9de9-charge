import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// De9de9 brand colours (shared with the De9de9 app).
abstract final class AppColors {
  /// Brand teal.
  static const primary = Color(0xFF65CBC4);

  /// Teal dark enough to carry white text (buttons).
  static const primaryStrong = Color(0xFF17807B);

  /// Brand red.
  static const accent = Color(0xFFE84650);

  static const success = Color(0xFF2E9D5B);
  static const warning = Color(0xFFE59A1F);
  static const danger = Color(0xFFD93025);

  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF42D1CC), Color(0xFF196B7D)],
  );

  static const lightBackground = Color(0xFFF5F7F7);
  static const darkBackground = Color(0xFF131521);
  static const darkSurface = Color(0xFF1F2634);
}

abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
}

abstract final class AppTheme {
  static const _font = 'Poppins';
  static const buttonHeight = 56.0;

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  /// The system bars for a screen of [brightness]: dark icons on a light
  /// screen, light icons on a dark one. Transparent status bar (the screen
  /// shows through); the navigation bar takes the page colour where Android
  /// still paints it (it is transparent edge-to-edge).
  static SystemUiOverlayStyle systemBarsFor(Brightness brightness) {
    final light = brightness == Brightness.light;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      // Android: the colour of the icons.
      statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
      // iOS: the brightness of what is *behind* the text.
      statusBarBrightness: light ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: light
          ? AppColors.lightBackground
          : AppColors.darkBackground,
      systemNavigationBarIconBrightness: light
          ? Brightness.dark
          : Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
    );
  }

  /// Over the camera (always black): light icons whatever the mode.
  static final SystemUiOverlayStyle systemBarsOverCamera = systemBarsFor(
    Brightness.dark,
  ).copyWith(systemNavigationBarColor: Colors.black);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
      primary: isLight ? AppColors.primaryStrong : AppColors.primary,
      error: AppColors.danger,
      surface: isLight ? Colors.white : AppColors.darkSurface,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    const buttonText = TextStyle(
      fontFamily: _font,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: _font,
      // The app bars' own back and close buttons, in Lucide like the rest.
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (context) => Icon(
          Theme.of(context).platform == TargetPlatform.iOS
              ? LucideIcons.chevronLeftDir
              : LucideIcons.arrowLeftDir,
        ),
        closeButtonIconBuilder: (_) => const Icon(LucideIcons.x),
      ),
      scaffoldBackgroundColor: isLight
          ? AppColors.lightBackground
          : AppColors.darkBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        // Transparent app bars would otherwise read as dark and always get
        // white icons: invisible on the light page.
        systemOverlayStyle: systemBarsFor(brightness),
        centerTitle: false,
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          fontFamily: _font,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: isLight
              ? BorderSide.none
              : const BorderSide(color: Color(0x1FFFFFFF)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(buttonHeight),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(buttonHeight),
          shape: buttonShape,
          textStyle: buttonText,
          side: BorderSide(color: scheme.primary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: buttonText.copyWith(fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? const Color(0xFFEDF1F1) : AppColors.darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}
