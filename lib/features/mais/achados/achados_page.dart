import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class AchadosPage extends StatelessWidget {
  const AchadosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final recentes = store.achados.reversed.toList();

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FilledButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.novoAchado),
              icon: const Icon(Icons.add),
              label: const Text('Registrar item'),
            ),
            const SizedBox(height: 14),
            if (recentes.isEmpty) const ListaVazia('Nenhum item registrado.'),
            for (final achado in recentes) _CartaoDoAchado(achado),
          ],
        );
      },
    );
  }
}

class _CartaoDoAchado extends StatelessWidget {
  const _CartaoDoAchado(this.achado);

  final Achado achado;

  Future<void> _remover(BuildContext context) async {
    final confirmado = await confirmarAcao(
      context,
      titulo: 'Remover item',
      mensagem: 'Remover "${achado.nome}" da lista?',
      acao: 'Remover',
    );
    if (confirmado) AppStore.instance.removerAchado(achado);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final foto = achado.foto;
    final disponivel = achado.status == StatusAchado.disponivel;

    return MaisPanel(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (foto != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(foto, height: 160, fit: BoxFit.cover),
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                Expanded(child: Text(achado.nome, style: AppText.cardTitle)),
                StatusBadge(
                  achado.status.rotulo,
                  tone: disponivel ? BadgeTone.warning : BadgeTone.success,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(achado.descricao, style: AppText.body),
            const SizedBox(height: 4),
            Text(
              'Registrado em ${formatarData(achado.registradoEm)}',
              style: AppText.caption,
            ),
            if (Permissoes.gerenciarAchados(store.perfilAtivo))
              Wrap(
                alignment: WrapAlignment.end,
                children: [
                  if (disponivel)
                    TextButton(
                      onPressed: () => store.marcarAchadoDevolvido(achado),
                      child: const Text('Marcar como devolvido'),
                    ),
                  TextButton(
                    onPressed: () => _remover(context),
                    child: const Text('Remover'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
