import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Instagram Insights light-mode palette tuned from client screenshots + feedback.
class IgColors {
  static const Color background = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF000000);

  /// Secondary labels (client WA0045 ≈ #717277)
  static const Color textSecondary = Color(0xFF717277);
  static const Color textTertiary = Color(0xFF737373);
  static const Color divider = Color(0xFFDBDBDB);

  /// Summary cards / inactive bar track (client ≈ #F1F2F6)
  static const Color cardBg = Color(0xFFF1F2F6);

  /// Selected soft filter pills (same cool grey as cards)
  static const Color pillBg = Color(0xFFF1F2F6);

  /// Chart + bar accent — sampled from client WA0039 graph (~#D73BC7)
  static const Color magenta = Color(0xFFD73BC7);
  static const Color magentaBright = Color(0xFFFF2D72);

  /// Non-followers / Women bars — blue (client: not purple)
  static const Color blue = Color(0xFF5f00e5);

  /// Alias kept for older call sites
  static const Color purple = blue;

  /// Positive "Higher" status (share/like/save/repost)
  static const Color positive = Color(0xFF1AAE4B);

  /// Skip "Higher" / "Typical" status
  static const Color typical = Color(0xFF8E8E8E);
  static const Color reelBlack = Color(0xFF000000);

  /// Typical-reel dashed line — sampled from client graph (~#6A6F74)
  static const Color chartGray = Color(0xFF6A6F74);

  /// Inactive tab labels (client ≈ #73767B)
  static const Color tabInactive = Color(0xFF73767B);

  /// Filled selected filter (Views over time)
  static const Color pillSelected = Color(0xFF262626);
}

class IgTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: IgColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: IgColors.magenta,
        brightness: Brightness.light,
        surface: IgColors.background,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: IgColors.background,
        foregroundColor: IgColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color: IgColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
      ),
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: IgColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: IgColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: IgColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: IgColors.textPrimary,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: IgColors.textSecondary,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: IgColors.textPrimary,
        ),
      ),
      dividerColor: IgColors.divider,
    );
  }
}
