import 'package:flutter/material.dart';

class AppTheme {
  // Color Palette - Refined Purple Theme
  static const Color primaryColor = Color(
    0xFF6200EE,
  ); // Material Design primary purple
  static const Color primaryVariant = Color(
    0xFF3700B3,
  ); // Darker purple for depth
  static const Color secondaryColor = Color(0xFFBB86FC); // Light purple accent
  static const Color surfaceLight = Color(
    0xFFF5F0FF,
  ); // Very light purple tint for surfaces
  static const Color errorColor = Color(
    0xFFB00020,
  ); // Material Design error color
  static const Color backgroundColor = Colors.white;
  static const Color textPrimary = Color(
    0xFF1F1F1F,
  ); // Nearly black for primary text
  static const Color textSecondary = Color(
    0xFF6E6E6E,
  ); // Gray for secondary text

  // Elevation
  static List<BoxShadow> getShadow({double elevation = 1.0}) {
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05 * elevation),
        blurRadius: 6.0 * elevation,
        spreadRadius: 1.0,
        offset: Offset(0, 2.0 * elevation),
      ),
    ];
  }

  // Text Styles - More refined typography
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: primaryColor,
    height: 1.2,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: primaryColor,
    height: 1.3,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: primaryColor,
    height: 1.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
    color: textPrimary,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    color: textPrimary,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    color: textSecondary,
    height: 1.5,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    color: Colors.white,
  );

  // ThemeData for Light Theme
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true, // Enable Material 3 design system
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: false,
        titleTextStyle: headlineMedium.copyWith(color: Colors.white),
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      textTheme: TextTheme(
        headlineLarge: headlineLarge,
        headlineMedium: headlineMedium,
        headlineSmall: headlineSmall,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
            if (states.contains(MaterialState.disabled)) {
              return primaryColor.withValues(alpha: 0.3);
            }
            return primaryColor;
          }),
          foregroundColor: MaterialStateProperty.all(Colors.white),
          padding: MaterialStateProperty.all(
            const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          ),
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          elevation: MaterialStateProperty.all(0),
          textStyle: MaterialStateProperty.all(buttonText),
          overlayColor: MaterialStateProperty.resolveWith<Color?>((states) {
            if (states.contains(MaterialState.hovered)) {
              return Colors.white.withValues(alpha: 0.1);
            }
            if (states.contains(MaterialState.pressed)) {
              return Colors.white.withValues(alpha: 0.2);
            }
            return null;
          }),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: MaterialStateProperty.all(primaryColor),
          side: MaterialStateProperty.resolveWith<BorderSide>((states) {
            if (states.contains(MaterialState.disabled)) {
              return BorderSide(color: primaryColor.withValues(alpha: 0.3));
            }
            return BorderSide(color: primaryColor);
          }),
          padding: MaterialStateProperty.all(
            const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          ),
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          textStyle: MaterialStateProperty.all(
            buttonText.copyWith(color: primaryColor),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: MaterialStateProperty.all(primaryColor),
          padding: MaterialStateProperty.all(
            const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          ),
          textStyle: MaterialStateProperty.all(
            buttonText.copyWith(color: primaryColor),
          ),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.white,
        margin: EdgeInsets.zero,
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: MaterialStateProperty.all(surfaceLight),
        dataRowColor: MaterialStateProperty.resolveWith((states) {
          return states.contains(MaterialState.hovered)
              ? surfaceLight.withValues(alpha: 0.5)
              : backgroundColor;
        }),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        columnSpacing: 32,
        horizontalMargin: 24,
        headingTextStyle: bodyMedium.copyWith(
          fontWeight: FontWeight.w600,
          color: primaryColor,
        ),
        dataTextStyle: bodyMedium,
      ),
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        error: errorColor,
        surface: surfaceLight,
        onPrimary: Colors.white,
        onSecondary: textPrimary,
        onSurface: textPrimary,
        primaryContainer: primaryColor.withValues(alpha: 0.1),
        onPrimaryContainer: primaryColor,
        background: backgroundColor,
        onBackground: textPrimary,
      ),
      dividerTheme: DividerThemeData(
        color: Colors.grey.withValues(alpha: 0.15),
        thickness: 1,
        space: 32,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceLight,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: errorColor, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: errorColor, width: 1),
        ),
        labelStyle: bodyMedium.copyWith(color: textSecondary),
        hintStyle: bodyMedium.copyWith(
          color: textSecondary.withValues(alpha: 0.7),
        ),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        errorStyle: bodySmall.copyWith(color: errorColor),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor;
          }
          return Colors.transparent;
        }),
        side: BorderSide(width: 1.5, color: Colors.grey.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      radioTheme: RadioThemeData(
        fillColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor;
          }
          return Colors.grey.withValues(alpha: 0.5);
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor;
          }
          return Colors.grey.shade400;
        }),
        trackColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor.withValues(alpha: 0.3);
          }
          return Colors.grey.shade300;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryColor,
        inactiveTrackColor: primaryColor.withValues(alpha: 0.2),
        thumbColor: primaryColor,
        overlayColor: primaryColor.withValues(alpha: 0.2),
        valueIndicatorColor: primaryColor,
        valueIndicatorTextStyle: bodySmall.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: primaryColor.withValues(alpha: 0.2),
        circularTrackColor: primaryColor.withValues(alpha: 0.2),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: primaryVariant,
        contentTextStyle: bodyMedium.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        actionTextColor: secondaryColor,
      ),
      dialogTheme: DialogTheme(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: headlineSmall,
        contentTextStyle: bodyMedium,
        backgroundColor: backgroundColor,
        elevation: 8,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceLight,
        labelStyle: bodySmall.copyWith(color: primaryColor),
        secondaryLabelStyle: bodySmall.copyWith(color: Colors.white),
        secondarySelectedColor: primaryColor,
        selectedColor: primaryColor.withValues(alpha: 0.2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
      ),
      tabBarTheme: TabBarTheme(
        labelColor: primaryColor,
        unselectedLabelColor: textSecondary,
        indicatorColor: primaryColor,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: bodyMedium.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: bodyMedium,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: primaryVariant.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: bodySmall.copyWith(color: Colors.white),
      ),
    );
  }

  // Dark Theme
  static ThemeData darkTheme() {
    final Color darkBackground = Color(0xFF121212);
    final Color darkSurface = Color(0xFF1E1E1E);
    final Color darkError = Color(0xFFCF6679);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: Colors.white,
        centerTitle: false,
        titleTextStyle: headlineMedium.copyWith(color: Colors.white),
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      textTheme: TextTheme(
        headlineLarge: headlineLarge.copyWith(color: Colors.white),
        headlineMedium: headlineMedium.copyWith(color: Colors.white),
        headlineSmall: headlineSmall.copyWith(color: Colors.white),
        bodyLarge: bodyLarge.copyWith(
          color: Colors.white.withValues(alpha: 0.87),
        ),
        bodyMedium: bodyMedium.copyWith(
          color: Colors.white.withValues(alpha: 0.87),
        ),
        bodySmall: bodySmall.copyWith(
          color: Colors.white.withValues(alpha: 0.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
            if (states.contains(MaterialState.disabled)) {
              return primaryColor.withValues(alpha: 0.3);
            }
            return primaryColor;
          }),
          foregroundColor: MaterialStateProperty.all(Colors.white),
          padding: MaterialStateProperty.all(
            const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          ),
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          elevation: MaterialStateProperty.all(0),
          textStyle: MaterialStateProperty.all(buttonText),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: MaterialStateProperty.all(secondaryColor),
          side: MaterialStateProperty.resolveWith<BorderSide>((states) {
            if (states.contains(MaterialState.disabled)) {
              return BorderSide(color: secondaryColor.withValues(alpha: 0.3));
            }
            return BorderSide(color: secondaryColor);
          }),
          padding: MaterialStateProperty.all(
            const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          ),
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          textStyle: MaterialStateProperty.all(
            buttonText.copyWith(color: secondaryColor),
          ),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: darkSurface,
        margin: EdgeInsets.zero,
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: MaterialStateProperty.all(
          darkSurface.withValues(alpha: 0.7),
        ),
        dataRowColor: MaterialStateProperty.resolveWith((states) {
          return states.contains(MaterialState.hovered)
              ? darkSurface.withValues(alpha: 0.5)
              : darkBackground;
        }),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        columnSpacing: 32,
        horizontalMargin: 24,
        headingTextStyle: bodyMedium.copyWith(
          fontWeight: FontWeight.w600,
          color: secondaryColor,
        ),
        dataTextStyle: bodyMedium.copyWith(
          color: Colors.white.withValues(alpha: 0.87),
        ),
      ),
      colorScheme: ColorScheme.dark(
        primary: secondaryColor,
        secondary: primaryColor,
        error: darkError,
        surface: darkSurface,
        onPrimary: Colors.black,
        onSecondary: Colors.white,
        onSurface: Colors.white.withValues(alpha: 0.87),
        primaryContainer: secondaryColor.withValues(alpha: 0.12),
        onPrimaryContainer: secondaryColor,
        background: darkBackground,
        onBackground: Colors.white.withValues(alpha: 0.87),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.white.withValues(alpha: 0.12),
        thickness: 1,
        space: 32,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: secondaryColor, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: darkError, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: darkError, width: 1),
        ),
        labelStyle: bodyMedium.copyWith(
          color: Colors.white.withValues(alpha: 0.6),
        ),
        hintStyle: bodyMedium.copyWith(
          color: Colors.white.withValues(alpha: 0.4),
        ),
        prefixIconColor: Colors.white.withValues(alpha: 0.7),
        suffixIconColor: Colors.white.withValues(alpha: 0.7),
        errorStyle: bodySmall.copyWith(color: darkError),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return secondaryColor;
          }
          return Colors.transparent;
        }),
        side: BorderSide(
          width: 1.5,
          color: Colors.white.withValues(alpha: 0.5),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      radioTheme: RadioThemeData(
        fillColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return secondaryColor;
          }
          return Colors.white.withValues(alpha: 0.5);
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return secondaryColor;
          }
          return Colors.grey.shade400;
        }),
        trackColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return secondaryColor.withValues(alpha: 0.3);
          }
          return Colors.grey.shade700;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: secondaryColor,
        inactiveTrackColor: secondaryColor.withValues(alpha: 0.2),
        thumbColor: secondaryColor,
        overlayColor: secondaryColor.withValues(alpha: 0.2),
        valueIndicatorColor: secondaryColor,
        valueIndicatorTextStyle: bodySmall.copyWith(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: secondaryColor,
        linearTrackColor: secondaryColor.withValues(alpha: 0.2),
        circularTrackColor: secondaryColor.withValues(alpha: 0.2),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: darkSurface,
        contentTextStyle: bodyMedium.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        actionTextColor: secondaryColor,
      ),
      dialogTheme: DialogTheme(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: headlineSmall.copyWith(color: Colors.white),
        contentTextStyle: bodyMedium.copyWith(
          color: Colors.white.withValues(alpha: 0.87),
        ),
        backgroundColor: darkSurface,
        elevation: 8,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkSurface.withValues(alpha: 0.7),
        labelStyle: bodySmall.copyWith(color: secondaryColor),
        secondaryLabelStyle: bodySmall.copyWith(color: Colors.black),
        secondarySelectedColor: secondaryColor,
        selectedColor: secondaryColor.withValues(alpha: 0.2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
      ),
      tabBarTheme: TabBarTheme(
        labelColor: secondaryColor,
        unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
        indicatorColor: secondaryColor,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: bodyMedium.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: bodyMedium,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: darkSurface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: bodySmall.copyWith(color: Colors.white),
      ),
    );
  }
}
