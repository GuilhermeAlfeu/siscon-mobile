import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/visitantes/novo_visitante_dialog.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

class VisitantesPage extends StatefulWidget {
  const VisitantesPage({super.key});

  @override
  State<VisitantesPage> createState() => _VisitantesPageState();
}

class _VisitantesPageState extends State<VisitantesPage> {
  final _store = AppStore.instance;

  Future<void> _adicionar() async {
    final novo = await showDialog<Visitante>(
      context: context,
      builder: (_) => const NovoVisitanteDialog(),
    );
    if (novo != null) _store.adicionarVisitante(novo);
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
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Novo visitante'),
          ),
          const SizedBox(height: 14),
          if (_store.visitantes.isEmpty)
            const ListaVazia('Nenhuma autorização cadastrada nesta sessão.'),
          ..._store.visitantes.map(
            (item) => MaisPanel(
              child: ListTile(
                title: Text(item.nome),
                subtitle: Text(
                  'Visita em ${formatarData(item.dataDaVisita)} · ${item.status.rotulo}',
                ),
                trailing: item.status == StatusVisitante.autorizado
                    ? TextButton(
                        onPressed: () => _store.revogarVisitante(item),
                        child: const Text('Revogar'),
                      )
                    : const Icon(Icons.block_outlined),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
