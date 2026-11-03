import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class SolicitacaoDetalhePage extends StatelessWidget {
  const SolicitacaoDetalhePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final item = store.solicitacaoPorId(id);
        if (item == null) return const ItemNaoEncontrado();
        final foto = item.foto;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(item.titulo, style: AppText.pageTitle),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(item.status.rotulo),
            ),
            const SizedBox(height: 20),
            LinhaDeDetalhe('Categoria', item.categoria),
            LinhaDeDetalhe('Local', item.local),
            LinhaDeDetalhe('Aberta em', formatarData(item.criadaEm)),
            LinhaDeDetalhe('Descrição', item.descricao),
            if (foto != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(foto, height: 200, fit: BoxFit.cover),
              ),
              const SizedBox(height: 12),
            ],
            if (Permissoes.atualizarSolicitacoes(store.perfilAtivo)) ...[
              const Text('Atualizar andamento', style: AppText.sectionTitle),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final status in StatusSolicitacao.values)
                    if (status != item.status)
                      OutlinedButton(
                        onPressed: () =>
                            store.atualizarSolicitacao(item, status),
                        child: Text(status.rotulo),
                      ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 8),
            const Text('Histórico', style: AppText.sectionTitle),
            const SizedBox(height: 10),
            for (final evento in item.historico) _Evento(evento),
            const SizedBox(height: 8),
            const FaixaDemonstrativa(
              'Dados de demonstração. Sem login, o andamento só muda no perfil Síndico deste aparelho.',
            ),
          ],
        );
      },
    );
  }
}

class _Evento extends StatelessWidget {
  const _Evento(this.evento);

  final EventoSolicitacao evento;

  @override
  Widget build(BuildContext context) {
    final hora = formatarHora(TimeOfDay.fromDateTime(evento.data));

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(Icons.circle, size: 10, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(evento.descricao, style: AppText.cardTitle),
                Text(
                  '${formatarData(evento.data)} às $hora',
                  style: AppText.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
