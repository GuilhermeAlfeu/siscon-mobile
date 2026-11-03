import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/features/mais/widgets/mais_widgets.dart';

class MensagensPage extends StatefulWidget {
  const MensagensPage({super.key});

  @override
  State<MensagensPage> createState() => _MensagensPageState();
}

class _MensagensPageState extends State<MensagensPage> {
  final _store = AppStore.instance;
  final _campo = TextEditingController();

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  void _enviar() {
    if (_campo.text.trim().isEmpty) return;
    _store.enviarMensagem(_campo.text.trim());
    _campo.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'Conversa demonstrativa: as mensagens não são enviadas à administração.',
            style: AppText.caption,
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: _store,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.all(16),
              children: _store.mensagens
                  .map((mensagem) => _Balao(mensagem: mensagem))
                  .toList(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _campo,
                  decoration: decoracaoCampo('Digite sua mensagem'),
                ),
              ),
              IconButton(
                onPressed: _enviar,
                icon: const Icon(Icons.send, color: AppColors.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Balao extends StatelessWidget {
  const _Balao({required this.mensagem});

  final Mensagem mensagem;

  @override
  Widget build(BuildContext context) {
    final daAdministracao = mensagem.daAdministracao;

    return Align(
      alignment: daAdministracao ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: daAdministracao ? AppColors.surface : AppColors.primarySoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(mensagem.texto),
      ),
    );
  }
}
