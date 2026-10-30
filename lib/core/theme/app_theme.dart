import 'package:flutter/material.dart';

/// Paleta: azul vibrante com acentos quentes.
abstract final class AppColors {
  // Base
  static const background = Color(0xFFF3F6FD);
  static const surface = Colors.white;
  static const border = Color(0xFFE1E7F2);
  static const textStrong = Color(0xFF111C3A);
  static const textMuted = Color(0xFF66728A);

  // Azul (identidade)
  static const primary = Color(0xFF1D4ED8);
  static const primarySoft = Color(0xFFE6EEFF);
  static const primaryBadge = Color(0xFFD3E1FF);
  static const gradientStart = Color(0xFF1D4ED8);
  static const gradientEnd = Color(0xFF0284C7);

  // Destaque (coral): "Novo", botão principal, progresso
  static const accent = Color(0xFFFF6B4A);
  static const accentSoft = Color(0xFFFFE9E3);
  static const accentDark = Color(0xFFC2410C);

  // Status
  static const success = Color(0xFF16A34A);
  static const successSoft = Color(0xFFDCFCE7);
  static const successDark = Color(0xFF15803D);
  static const warning = Color(0xFFF59E0B);
  static const warningSoft = Color(0xFFFEF3C7);
  static const warningDark = Color(0xFFB45309);

  // Categorias
  static const purple = Color(0xFF7C3AED);
  static const purpleSoft = Color(0xFFEDE9FE);
  static const orange = Color(0xFFEA580C);
  static const orangeSoft = Color(0xFFFFEDD5);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientEnd],
  );
}

/// Estilos de texto reutilizáveis.
abstract final class AppText {
  static const pageTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.textStrong,
    height: 1.15,
  );
  static const sectionTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textStrong,
  );
  static const cardTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.textStrong,
  );
  static const itemTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textStrong,
    height: 1.2,
  );
  static const body = TextStyle(
    fontSize: 14,
    color: AppColors.textMuted,
    height: 1.4,
  );
  static const caption = TextStyle(
    fontSize: 12,
    color: AppColors.textMuted,
  );
  static const link = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );
}

abstract final class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.surface,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      dividerColor: AppColors.border,
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: const Color(0x401D4ED8),
        elevation: 12,
        height: 68,
        indicatorColor: AppColors.primarySoft,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.primary : AppColors.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? AppColors.primary : AppColors.textMuted,
          );
        }),
      ),
    );
  }
}
