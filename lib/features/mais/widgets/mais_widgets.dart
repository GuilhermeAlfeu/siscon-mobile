import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

/// Cartão usado nas listas da aba Mais.
class MaisPanel extends StatelessWidget {
  const MaisPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SisconCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: child,
      ),
    );
  }
}

/// Item de menu com ícone, título e descrição.
class MaisMenuItem extends StatelessWidget {
  const MaisMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MaisPanel(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(title, style: AppText.cardTitle),
        subtitle: Text(subtitle, style: AppText.caption),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
        onTap: onTap,
      ),
    );
  }
}

/// Mensagem exibida quando uma lista ainda não tem itens.
class ListaVazia extends StatelessWidget {
  const ListaVazia(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(texto, textAlign: TextAlign.center, style: AppText.body),
      ),
    );
  }
}

/// Decoração padrão dos campos de formulário.
InputDecoration decoracaoCampo(String label) =>
    InputDecoration(labelText: label, border: const OutlineInputBorder());
