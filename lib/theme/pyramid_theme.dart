import 'package:flutter/material.dart';

/// Official Brand Color Palette
/// These colors must be used consistently across all UI elements
class BrandColors {
  // Required Brand Colors (EXACT HEX VALUES from requirements)
  static const Color primaryPurple = Color(0xFF442B48); // #442B48
  static const Color secondaryOrange = Color(0xFFF19A3E); // #F19A3E
  static const Color accentGreen = Color(0xFFB6DC76); // #B6DC76
  static const Color neutralGray = Color(0xFF726E60); // #726E60
  static const Color backgroundLight = Color(0xFFF8F4F9); // #F8F4F9

  // Legacy names for compatibility
  static const Color darkPurple = primaryPurple; // #442B48
  static const Color orange = secondaryOrange; // #F19A3E
  static const Color lightGreen = accentGreen; // #B6DC76
  static const Color greyBrown = neutralGray; // #726E60
  static const Color lightBackground = backgroundLight; // #F8F4F9
  
  // Standard Colors (derived from palette)
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  
  // Derived Colors for UI States (maintaining brand harmony)
  static const Color lightPurple = Color(0xFF5A3A5F); // Lighter version of dark purple
  static const Color darkGrey = Color(0xFF5A5751); // Darker version of grey-brown
  static const Color lightGrey = Color(0xFF8A8680); // Lighter version of grey-brown
  
  // Success/Alert Colors (using brand-approved palette)
  static const Color success = lightGreen; // Light green for success states
  static const Color warning = orange; // Orange for warnings
  static const Color error = Color(0xFF6B3A42); // Darker version of dark purple for errors
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [darkPurple, lightPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [lightBackground, white],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [orange, Color(0xFFE8912F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [lightGreen, Color(0xFFA5D066)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Surface Colors
  static const Color surface = lightBackground;
  static const Color cardBackground = white;
  static const Color inputBackground = lightBackground;
  
  // Text Colors
  static const Color primaryText = darkPurple;
  static const Color secondaryText = greyBrown;
  static const Color onPrimary = white;
  static const Color onAccent = white;
  static const Color onSurface = darkPurple;
}

/// Typography following brand guidelines
class BrandTextStyles {
  static const String fontFamily = 'Inter'; // Modern, accessible font
  
  // Headings
  static const TextStyle heading1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: BrandColors.primaryText,
    fontFamily: fontFamily,
    height: 1.2,
  );
  
  static const TextStyle heading2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: BrandColors.primaryText,
    fontFamily: fontFamily,
    height: 1.3,
  );
  
  static const TextStyle heading3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: BrandColors.primaryText,
    fontFamily: fontFamily,
    height: 1.4,
  );
  
  // Body Text
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: BrandColors.primaryText,
    fontFamily: fontFamily,
    height: 1.5,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: BrandColors.primaryText,
    fontFamily: fontFamily,
    height: 1.5,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: BrandColors.secondaryText,
    fontFamily: fontFamily,
    height: 1.4,
  );
  
  // Special Text
  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: fontFamily,
    height: 1.2,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: BrandColors.secondaryText,
    fontFamily: fontFamily,
    height: 1.3,
  );
}

/// Custom theme using brand colors
class BrandTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: BrandTextStyles.fontFamily,
      
      // Color Scheme
      colorScheme: const ColorScheme.light(
        brightness: Brightness.light,
        primary: BrandColors.darkPurple,
        onPrimary: BrandColors.onPrimary,
        secondary: BrandColors.orange,
        onSecondary: BrandColors.onAccent,
        tertiary: BrandColors.lightGreen,
        onTertiary: BrandColors.darkPurple,
        surface: BrandColors.surface,
        onSurface: BrandColors.onSurface,
        background: BrandColors.lightBackground,
        onBackground: BrandColors.primaryText,
        error: BrandColors.error,
        onError: BrandColors.white,
      ),
      
      // AppBar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: BrandColors.darkPurple,
        foregroundColor: BrandColors.onPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: BrandColors.onPrimary,
          fontFamily: BrandTextStyles.fontFamily,
        ),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        color: BrandColors.cardBackground,
        shadowColor: BrandColors.greyBrown.withOpacity(0.2),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BrandColors.darkPurple,
          foregroundColor: BrandColors.onPrimary,
          elevation: 2,
          shadowColor: BrandColors.darkPurple.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: BrandTextStyles.buttonText,
        ),
      ),
      
      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: BrandColors.darkPurple,
          side: const BorderSide(color: BrandColors.darkPurple, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: BrandTextStyles.buttonText,
        ),
      ),
      
      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: BrandColors.darkPurple,
          textStyle: BrandTextStyles.buttonText,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: BrandColors.inputBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: BrandColors.greyBrown.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: BrandColors.greyBrown.withOpacity(0.3)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: BrandColors.darkPurple, width: 2),
        ),
        labelStyle: const TextStyle(color: BrandColors.secondaryText),
        hintStyle: TextStyle(color: BrandColors.lightGrey),
      ),
      
      // Floating Action Button Theme
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: BrandColors.orange,
        foregroundColor: BrandColors.onAccent,
        elevation: 4,
      ),
      
      // Progress Indicator Theme
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: BrandColors.darkPurple,
        linearTrackColor: BrandColors.lightGrey,
      ),
      
      // Snackbar Theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: BrandColors.darkGrey,
        contentTextStyle: const TextStyle(color: BrandColors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        behavior: SnackBarBehavior.floating,
      ),
      
      // Icon Theme
      iconTheme: const IconThemeData(
        color: BrandColors.greyBrown,
        size: 24,
      ),
      
      // Primary Icon Theme
      primaryIconTheme: const IconThemeData(
        color: BrandColors.onPrimary,
        size: 24,
      ),
      
      // Checkbox Theme
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return BrandColors.darkPurple;
          }
          return Colors.transparent;
        }),
        checkColor: MaterialStateProperty.all(BrandColors.onPrimary),
      ),
      
      // Radio Theme
      radioTheme: RadioThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return BrandColors.darkPurple;
          }
          return BrandColors.greyBrown;
        }),
      ),
      
      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return BrandColors.darkPurple;
          }
          return BrandColors.greyBrown;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return BrandColors.lightPurple;
          }
          return BrandColors.lightGrey;
        }),
      ),
    );
  }
}

/// Custom widgets maintaining brand consistency
class BrandWidgets {
  /// Branded gradient background
  static Widget gradientBackground({required Widget child}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: BrandColors.backgroundGradient,
      ),
      child: child,
    );
  }
  
  /// Success badge with brand colors
  static Widget successBadge({required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: BrandColors.lightGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: BrandTextStyles.bodySmall.copyWith(
          color: BrandColors.darkPurple,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
  
  /// Achievement badge
  static Widget achievementBadge({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: BrandColors.primaryGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: BrandColors.onPrimary, size: 32),
          const SizedBox(height: 8),
          Text(
            title,
            style: BrandTextStyles.heading3.copyWith(
              color: BrandColors.onPrimary,
            ),
          ),
          Text(
            description,
            style: BrandTextStyles.bodySmall.copyWith(
              color: BrandColors.onPrimary.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}