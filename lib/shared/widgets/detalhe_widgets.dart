import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';

/// Faixa que identifica dados de demonstração ou ações sem integração.
class FaixaDemonstrativa extends StatelessWidget {
  const FaixaDemonstrativa(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            size: 18,
            color: AppColors.warningDark,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppColors.warningDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Área separada para simular ações que pertencem à portaria.
class PainelDeSimulacao extends StatelessWidget {
  const PainelDeSimulacao({
    super.key,
    required this.explicacao,
    required this.acoes,
  });

  final String explicacao;
  final List<Widget> acoes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Simulação de demonstração', style: AppText.sectionTitle),
        const SizedBox(height: 8),
        FaixaDemonstrativa(explicacao),
        const SizedBox(height: 8),
        ...acoes,
      ],
    );
  }
}

/// Par rótulo e valor das telas de detalhes.
class LinhaDeDetalhe extends StatelessWidget {
  const LinhaDeDetalhe(this.rotulo, this.valor, {super.key});

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: AppText.caption),
          const SizedBox(height: 2),
          Text(valor, style: AppText.cardTitle),
        ],
      ),
    );
  }
}

/// Exibida quando a rota aponta para um item que não existe mais.
class ItemNaoEncontrado extends StatelessWidget {
  const ItemNaoEncontrado({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Item não encontrado.', style: AppText.body),
      ),
    );
  }
}

/// Explica que a ação só funcionará com uma integração ainda inexistente.
void mostrarIntegracaoFutura(
  BuildContext context, {
  required String titulo,
  required String mensagem,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Entendi'),
        ),
      ],
    ),
  );
}

/// Pede confirmação antes de uma ação; devolve true se confirmada.
Future<bool> confirmarAcao(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  required String acao,
}) async {
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Voltar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(acao),
        ),
      ],
    ),
  );
  return confirmado ?? false;
}
