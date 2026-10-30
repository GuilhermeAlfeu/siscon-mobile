import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/visitantes/novo_visitante_dialog.dart';
import 'package:siscon_mobile/features/mais/visitantes/visitante_detalhe_page.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';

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

  Widget _item(Visitante item) {
    final agora = _store.agora;

    return MaisPanel(
      child: ListTile(
        title: Text(item.nome),
        subtitle: Text(
          'Visita em ${formatarData(item.dataDaVisita)} · ${item.situacao(agora)}',
        ),
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.visitanteDetalhe,
          arguments: item.id,
        ),
        trailing: item.podeCancelar(agora)
            ? TextButton(
                onPressed: () => cancelarAutorizacao(context, item),
                child: const Text('Cancelar'),
              )
            : const Icon(Icons.block_outlined),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final agora = _store.agora;
        final porData = [..._store.visitantes]
          ..sort((a, b) => a.dataDaVisita.compareTo(b.dataDaVisita));
        final validas = porData.where((v) => v.podeCancelar(agora)).toList();
        final encerradas = porData.reversed
            .where((v) => !v.podeCancelar(agora))
            .toList();

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FilledButton.icon(
              onPressed: _adicionar,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Novo visitante'),
            ),
            const SizedBox(height: 14),
            const FaixaDemonstrativa(
              'Autorizações locais de demonstração: a portaria não recebe estes dados.',
            ),
            const SizedBox(height: 14),
            if (porData.isEmpty)
              const ListaVazia('Nenhuma autorização cadastrada nesta sessão.'),
            if (validas.isNotEmpty) ...[
              const Text('Próximas visitas', style: AppText.sectionTitle),
              const SizedBox(height: 10),
              ...validas.map(_item),
            ],
            if (encerradas.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text('Encerradas', style: AppText.sectionTitle),
              const SizedBox(height: 10),
              ...encerradas.map(_item),
            ],
          ],
        );
      },
    );
  }
}
