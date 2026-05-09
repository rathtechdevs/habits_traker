import 'package:flutter/material.dart';

class AppTheme {
  // Cyberpunk Color Palette
  static const Color primaryColor = Color(0xFF00FFFF); // Cyan
  static const Color secondaryColor = Color(0xFFFF00FF); // Magenta
  static const Color accentColor = Color(0xFF00FF41); // Neon Green
  static const Color backgroundColor = Color(0xFF0A0A0A); // Dark Black
  static const Color surfaceColor = Color(0xFF1A1A2E); // Dark Blue
  static const Color cardColor = Color(0xFF16213E); // Card Blue
  static const Color errorColor = Color(0xFFFF4757); // Red
  static const Color warningColor = Color(0xFFFFA502); // Orange
  static const Color successColor = Color(0xFF00D2D3); // Teal

  // 🌸 Vaporwave Dream Theme
  static const Color vaporwavePrimary = Color(0xFFFF00FF); 
  static const Color vaporwaveSecondary = Color(0xFF00FFFF); 
  static const Color vaporwaveBackground = Color(0xFF1B0022); 
  static const List<Color> vaporwaveGradient = [
    Color(0xFFFF00FF),
    Color(0xFF7B2CBF),
    Color(0xFF00FFFF),
  ];

  // 📟 Matrix Core Theme
  static const Color matrixPrimary = Color(0xFF00FF41); 
  static const Color matrixSecondary = Color(0xFF003B00); 
  static const Color matrixBackground = Color(0xFF010203); 
  static const List<Color> matrixGradient = [
    Color(0xFF00FF41),
    Color(0xFF008F11),
    Color(0xFF003B00),
  ];

  // ☀️ Solar Flare Theme
  static const Color solarPrimary = Color(0xFFFF7B00); 
  static const Color solarSecondary = Color(0xFFFFD000); 
  static const Color solarBackground = Color(0xFF120C06); 
  static const List<Color> solarGradient = [
    Color(0xFFFF7B00),
    Color(0xFFFFB700),
    Color(0xFF120C06),
  ];
  
  // Text Colors
  static const Color primaryTextColor = Color(0xFFFFFFFF);
  static const Color secondaryTextColor = Color(0xFFB8B8D1);
  static const Color disabledTextColor = Color(0xFF666666);
  
  // Gradient Colors
  static const List<Color> primaryGradient = [
    Color(0xFF00FFFF),
    Color(0xFF0099CC),
  ];
  
  static const List<Color> secondaryGradient = [
    Color(0xFFFF00FF),
    Color(0xFFCC00CC),
  ];
  
  static const List<Color> backgroundGradient = [
    Color(0xFF0A0A0A),
    Color(0xFF1A1A2E),
    Color(0xFF0F3460),
  ];

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        background: backgroundColor,
        error: errorColor,
        onPrimary: backgroundColor,
        onSecondary: primaryTextColor,
        onSurface: primaryTextColor,
        onBackground: primaryTextColor,
        onError: primaryTextColor,
      ),
      
      // App Bar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: primaryTextColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
        iconTheme: IconThemeData(color: primaryColor),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: backgroundColor,
          elevation: 8,
          shadowColor: primaryColor.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      ),
      
      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: errorColor, width: 2),
        ),
        labelStyle: const TextStyle(color: secondaryTextColor),
        hintStyle: TextStyle(color: disabledTextColor),
        prefixIconColor: primaryColor,
        suffixIconColor: primaryColor,
      ),
      
      // Text Theme
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: primaryTextColor,
          fontSize: 32,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
        displayMedium: TextStyle(
          color: primaryTextColor,
          fontSize: 28,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.3,
        ),
        displaySmall: TextStyle(
          color: primaryTextColor,
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.1,
        ),
        headlineLarge: TextStyle(
          color: primaryTextColor,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,
        ),
        headlineMedium: TextStyle(
          color: primaryTextColor,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.9,
        ),
        headlineSmall: TextStyle(
          color: primaryTextColor,
          fontSize: 18,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.8,
        ),
        titleLarge: TextStyle(
          color: primaryTextColor,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.7,
        ),
        titleMedium: TextStyle(
          color: primaryTextColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.6,
        ),
        titleSmall: TextStyle(
          color: primaryTextColor,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
        ),
        bodyLarge: TextStyle(
          color: primaryTextColor,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
        ),
        bodyMedium: TextStyle(
          color: secondaryTextColor,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.3,
        ),
        bodySmall: TextStyle(
          color: secondaryTextColor,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.2,
        ),
        labelLarge: TextStyle(
          color: primaryTextColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
        labelMedium: TextStyle(
          color: secondaryTextColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
        labelSmall: TextStyle(
          color: disabledTextColor,
          fontSize: 10,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.2,
        ),
      ),
      
      // Icon Theme
      iconTheme: const IconThemeData(
        color: primaryColor,
        size: 24,
      ),
      
      // Floating Action Button Theme
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: backgroundColor,
        elevation: 12,
        shape: CircleBorder(),
      ),
      
      // Progress Indicator Theme
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: surfaceColor,
        circularTrackColor: surfaceColor,
      ),
      
      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor;
          }
          return disabledTextColor;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor.withOpacity(0.5);
          }
          return surfaceColor;
        }),
      ),
      
      // Checkbox Theme
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor;
          }
          return Colors.transparent;
        }),
        checkColor: MaterialStateProperty.all(backgroundColor),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      
      // Radio Theme
      radioTheme: RadioThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor;
          }
          return disabledTextColor;
        }),
      ),
      
      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: surfaceColor,
        selectedColor: primaryColor,
        disabledColor: disabledTextColor,
        labelStyle: const TextStyle(color: primaryTextColor),
        secondaryLabelStyle: const TextStyle(color: backgroundColor),
        brightness: Brightness.dark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: primaryColor.withOpacity(0.3)),
        ),
      ),
    );
  }
}

class AppTextStyles {
  static const TextStyle neonText = TextStyle(
    color: AppTheme.primaryColor,
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: 2.0,
    shadows: [
      Shadow(
        color: AppTheme.primaryColor,
        blurRadius: 10,
        offset: Offset(0, 0),
      ),
      Shadow(
        color: AppTheme.primaryColor,
        blurRadius: 20,
        offset: Offset(0, 0),
      ),
    ],
  );
  
  static const TextStyle cardTitle = TextStyle(
    color: AppTheme.primaryTextColor,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.0,
  );
  
  static const TextStyle cardSubtitle = TextStyle(
    color: AppTheme.secondaryTextColor,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
  );
  
  static const TextStyle buttonText = TextStyle(
    color: AppTheme.backgroundColor,
    fontSize: 16,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.1,
  );
}
