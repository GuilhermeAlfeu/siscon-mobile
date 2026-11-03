import 'package:flutter/material.dart';

/// Cor com versão clara e escura. Continua sendo `const`, então as telas não
/// precisam mudar: o tom é escolhido na hora de desenhar, conforme [escuro].
/// O `SisconApp` recria a árvore de widgets quando o modo muda.
class CorTematica extends Color {
  const CorTematica(this._claro, this._escuro) : super(_claro);

  static bool escuro = false;

  final int _claro;
  final int _escuro;

  Color get _atual => Color(escuro ? _escuro : _claro);

  @override
  double get a => _atual.a;
  @override
  double get r => _atual.r;
  @override
  double get g => _atual.g;
  @override
  double get b => _atual.b;
}

/// Paleta: azul vibrante com acentos quentes.
abstract final class AppColors {
  // Base
  static const background = CorTematica(0xFFF3F6FD, 0xFF0E1424);
  static const surface = CorTematica(0xFFFFFFFF, 0xFF182238);
  static const border = CorTematica(0xFFE1E7F2, 0xFF2A3654);
  static const textStrong = CorTematica(0xFF111C3A, 0xFFE8EDF8);
  static const textMuted = CorTematica(0xFF66728A, 0xFF9AA6BF);

  // Azul (identidade)
  static const primary = CorTematica(0xFF1D4ED8, 0xFF5B8DEF);
  static const primarySoft = CorTematica(0xFFE6EEFF, 0xFF1E2E52);
  static const primaryBadge = CorTematica(0xFFD3E1FF, 0xFF27386A);
  static const gradientStart = Color(0xFF1D4ED8);
  static const gradientEnd = Color(0xFF0284C7);

  // Destaque (coral): "Novo", botão principal, progresso
  static const accent = Color(0xFFFF6B4A);
  static const accentSoft = CorTematica(0xFFFFE9E3, 0xFF3D2420);
  static const accentDark = CorTematica(0xFFC2410C, 0xFFFF9C80);

  // Status
  static const success = CorTematica(0xFF16A34A, 0xFF34C46A);
  static const successSoft = CorTematica(0xFFDCFCE7, 0xFF16372A);
  static const successDark = CorTematica(0xFF15803D, 0xFF5EDB8A);
  static const warning = Color(0xFFF59E0B);
  static const warningSoft = CorTematica(0xFFFEF3C7, 0xFF3A2F14);
  static const warningDark = CorTematica(0xFFB45309, 0xFFF4B860);

  // Categorias
  static const purple = CorTematica(0xFF7C3AED, 0xFFA78BFA);
  static const purpleSoft = CorTematica(0xFFEDE9FE, 0xFF2C2350);
  static const orange = CorTematica(0xFFEA580C, 0xFFFB8B4C);
  static const orangeSoft = CorTematica(0xFFFFEDD5, 0xFF3A2A1A);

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
  static const caption = TextStyle(fontSize: 12, color: AppColors.textMuted);
  static const link = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );
}

abstract final class AppTheme {
  /// Monta o tema do modo atual; as cores já seguem [CorTematica.escuro].
  static ThemeData get atual {
    final brilho = CorTematica.escuro ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brilho,
      primary: AppColors.primary,
      surface: AppColors.surface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brilho,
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
