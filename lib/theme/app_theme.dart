import 'package:flutter/material.dart';

class AppTheme {
  // ── 라이트 고정 색상 (카테고리 등 모드 무관) ─────────────────────────
  static const Color primary     = Color(0xFF5B6BF8);
  static const Color primaryDark = Color(0xFF4A5AE8);

  // 라이트 전용 (BuildContext extension에서 분기)
  static const Color background      = Color(0xFFF8F9FF);
  static const Color cardBackground  = Color(0xFFFFFFFF);
  static const Color textPrimary     = Color(0xFF1A1A2E);
  static const Color textSecondary   = Color(0xFF6B7280);
  static const Color divider         = Color(0xFFE5E7EB);

  // 다크 전용
  static const Color _darkBg         = Color(0xFF0F0F1B);
  static const Color _darkCard       = Color(0xFF1C1C2E);
  static const Color _darkTextPrimary   = Color(0xFFF1F5F9);
  static const Color _darkTextSecondary = Color(0xFF94A3B8);
  static const Color _darkDivider    = Color(0xFF2D2D42);
  static const Color _darkInputFill  = Color(0xFF252538);

  static const Color categoryFood      = Color(0xFFEF4444);
  static const Color categoryTransport = Color(0xFF3B82F6);
  static const Color categoryCafe      = Color(0xFF22C55E);
  static const Color categoryShopping  = Color(0xFFA855F7);
  static const Color categoryLiving    = Color(0xFFF59E0B);
  static const Color categoryOther     = Color(0xFF9CA3AF);

  // ── 라이트 테마 ───────────────────────────────────────────────────────
  static ThemeData get theme => _build(Brightness.light);

  // ── 다크 테마 ─────────────────────────────────────────────────────────
  static ThemeData get darkTheme => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg    = isDark ? _darkBg   : background;
    final card  = isDark ? _darkCard : cardBackground;
    final onSurface = isDark ? _darkTextPrimary : textPrimary;

    return ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: brightness,
        surface: card,
        onSurface: onSurface,
      ),
      scaffoldBackgroundColor: bg,
      cardColor: card,
      dialogTheme: DialogThemeData(backgroundColor: card),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        modalBackgroundColor: card,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      fontFamily: 'Pretendard',
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: onSurface),
        titleTextStyle: TextStyle(
          fontFamily: 'Pretendard',
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
      ),
    );
  }
}

// ── BuildContext 확장 (모든 위젯에서 사용) ─────────────────────────────
extension AppColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get bgColor       => isDark ? const Color(0xFF0F0F1B) : AppTheme.background;
  Color get cardColor     => isDark ? const Color(0xFF1C1C2E) : Colors.white;
  Color get primaryText   => isDark ? const Color(0xFFF1F5F9) : AppTheme.textPrimary;
  Color get secondaryText => isDark ? const Color(0xFF94A3B8) : AppTheme.textSecondary;
  Color get dividerColor  => isDark ? const Color(0xFF2D2D42) : const Color(0xFFF3F4F6);
  Color get inputFill     => isDark ? const Color(0xFF252538) : AppTheme.background;
  Color get subtleBorder  => isDark ? const Color(0xFF2D2D42) : const Color(0xFFE5E7EB);
}
