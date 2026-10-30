import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';

/// Tela provisória para abas ainda não definidas (Reservas e Mais).
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    required this.icon,
    this.message = 'Esta tela ainda será desenvolvida.',
  });

  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(title, style: AppText.sectionTitle),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: AppText.body),
          ],
        ),
      ),
    );
  }
}
