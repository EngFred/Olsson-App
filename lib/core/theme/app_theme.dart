import 'package:flutter/material.dart';

enum AppThemeMode {
  cyberpunk,
  midnightEmerald,
  deepOcean,
  royalAmethyst,
  obsidianOnyx,
}

class AppThemes {
  // 1. Cyberpunk Neon (Dark Electric Purple & Neon Cyan)
  static final ThemeData cyberpunk = _buildTheme(
    brightness: Brightness.dark,
    primary: const Color(0xFF00F0FF),
    secondary: const Color(0xFFFF007F),
    background: const Color(0xFF0B0E14),
    surface: const Color(0xFF151922),
    cardColor: const Color(0xFF1E2330),
    userBubble: const Color(0xFF00838F),
    aiBubble: const Color(0xFF1E2330),
    textPrimary: Colors.white,
    accent: const Color(0xFF7928CA),
  );

  // 2. Midnight Emerald (Sophisticated Dark Forest & Electric Green)
  static final ThemeData midnightEmerald = _buildTheme(
    brightness: Brightness.dark,
    primary: const Color(0xFF10B981),
    secondary: const Color(0xFF34D399),
    background: const Color(0xFF061412),
    surface: const Color(0xFF0D2320),
    cardColor: const Color(0xFF13332E),
    userBubble: const Color(0xFF065F46),
    aiBubble: const Color(0xFF13332E),
    textPrimary: const Color(0xFFECFDF5),
    accent: const Color(0xFF059669),
  );

  // 3. Deep Ocean (Aquatic Indigo & Sapphire Blue)
  static final ThemeData deepOcean = _buildTheme(
    brightness: Brightness.dark,
    primary: const Color(0xFF38BDF8),
    secondary: const Color(0xFF6366F1),
    background: const Color(0xFF0B132B),
    surface: const Color(0xFF1C2541),
    cardColor: const Color(0xFF243258),
    userBubble: const Color(0xFF1E40AF),
    aiBubble: const Color(0xFF1C2541),
    textPrimary: const Color(0xFFF0F9FF),
    accent: const Color(0xFF0284C7),
  );

  // 4. Royal Amethyst (Luxury Deep Violet & Lilac)
  static final ThemeData royalAmethyst = _buildTheme(
    brightness: Brightness.dark,
    primary: const Color(0xFFA855F7),
    secondary: const Color(0xFFEC4899),
    background: const Color(0xFF0F081D),
    surface: const Color(0xFF1E1035),
    cardColor: const Color(0xFF2D184E),
    userBubble: const Color(0xFF6B21A8),
    aiBubble: const Color(0xFF1E1035),
    textPrimary: const Color(0xFFFAF5FF),
    accent: const Color(0xFF9333EA),
  );

  // 5. Obsidian Onyx (Monochrome OLED Black & Platinum Minimalist)
  static final ThemeData obsidianOnyx = _buildTheme(
    brightness: Brightness.dark,
    primary: const Color(0xFFE2E8F0),
    secondary: const Color(0xFF94A3B8),
    background: const Color(0xFF000000),
    surface: const Color(0xFF121212),
    cardColor: const Color(0xFF1E1E1E),
    userBubble: const Color(0xFF334155),
    aiBubble: const Color(0xFF1E1E1E),
    textPrimary: const Color(0xFFF8FAFC),
    accent: const Color(0xFF64748B),
  );

  static ThemeData getTheme(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.cyberpunk:
        return cyberpunk;
      case AppThemeMode.midnightEmerald:
        return midnightEmerald;
      case AppThemeMode.deepOcean:
        return deepOcean;
      case AppThemeMode.royalAmethyst:
        return royalAmethyst;
      case AppThemeMode.obsidianOnyx:
        return obsidianOnyx;
    }
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color primary,
    required Color secondary,
    required Color background,
    required Color surface,
    required Color cardColor,
    required Color userBubble,
    required Color aiBubble,
    required Color textPrimary,
    required Color accent,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      cardColor: cardColor,
      colorScheme: ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
        onSurface: textPrimary,
        tertiary: accent,
        primaryContainer: userBubble,
        surfaceContainerHighest: aiBubble,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: primary),
      ),
      // No borders on focus or idle across the entire application
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        hintStyle: TextStyle(color: textPrimary.withAlpha(100)),
      ),
    );
  }
}
