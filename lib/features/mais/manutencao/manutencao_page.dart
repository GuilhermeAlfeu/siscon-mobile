import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/manutencao/nova_solicitacao_dialog.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

class ManutencaoPage extends StatefulWidget {
  const ManutencaoPage({super.key});

  @override
  State<ManutencaoPage> createState() => _ManutencaoPageState();
}

class _ManutencaoPageState extends State<ManutencaoPage> {
  final _store = AppStore.instance;

  Future<void> _adicionar() async {
    final nova = await showDialog<Solicitacao>(
      context: context,
      builder: (_) => const NovaSolicitacaoDialog(),
    );
    if (nova != null) _store.adicionarSolicitacao(nova);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FilledButton.icon(
            onPressed: _adicionar,
            icon: const Icon(Icons.add),
            label: const Text('Nova solicitação'),
          ),
          const SizedBox(height: 14),
          if (_store.solicitacoes.isEmpty)
            const ListaVazia('Nenhuma solicitação cadastrada nesta sessão.'),
          ..._store.solicitacoes.reversed.map(
            (item) => MaisPanel(
              child: ListTile(
                title: Text(item.titulo),
                subtitle: Text(
                  '${item.categoria} · ${item.status.rotulo}\n${item.descricao}',
                ),
                isThreeLine: true,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.solicitacaoDetalhe,
                  arguments: item.id,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
