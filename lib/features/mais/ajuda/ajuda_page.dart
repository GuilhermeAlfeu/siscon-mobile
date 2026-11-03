import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

class AjudaPage extends StatelessWidget {
  const AjudaPage({super.key});

  static const _perguntas = {
    'Como faço uma reserva?': 'Abra Reservas, escolha o espaço, a data e os horários. Nesta versão a reserva é demonstrativa.',
    'Como autorizo um visitante?':
        'Em Mais > Visitantes, selecione Novo visitante e preencha os dados.',
    'Como acompanho uma manutenção?':
        'Em Mais > Manutenção, abra sua solicitação para ver o status local.',
    'Os dados estão sincronizados?': 'Ainda não. Os dados ficam salvos só neste aparelho, porque esta versão não possui backend.',
  };

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Perguntas frequentes', style: AppText.sectionTitle),
        const SizedBox(height: 12),
        for (final pergunta in _perguntas.entries)
          MaisPanel(
            child: ExpansionTile(
              title: Text(pergunta.key),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(pergunta.value),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'Suporte e atendimento serão integrados futuramente.',
          style: AppText.body,
        ),
      ],
    );
  }
}
