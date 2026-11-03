import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/visual/categoria_aviso_visual.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

/// Abrir o aviso conta como leitura.
class AvisoDetalhePage extends StatefulWidget {
  const AvisoDetalhePage({super.key, required this.id});

  final String id;

  @override
  State<AvisoDetalhePage> createState() => _AvisoDetalhePageState();
}

class _AvisoDetalhePageState extends State<AvisoDetalhePage> {
  final _store = AppStore.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final aviso = _store.avisoPorId(widget.id);
      if (mounted && aviso != null) _store.marcarAviso(aviso, naoLido: false);
    });
  }

  Future<void> _excluir(Aviso aviso) async {
    final confirmado = await confirmarAcao(
      context,
      titulo: 'Excluir aviso',
      mensagem: 'Excluir "${aviso.titulo}"?',
      acao: 'Excluir',
    );
    if (!confirmado || !mounted) return;
    _store.excluirAviso(aviso);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final aviso = _store.avisoPorId(widget.id);
        if (aviso == null) return const ItemNaoEncontrado();
        final naoLido = _store.avisoNaoLido(aviso);
        final publicadoEm = aviso.publicadoEm;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    aviso.categoria.rotulo,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: aviso.categoria.cor,
                    ),
                  ),
                ),
                if (aviso.encerrado(_store.agora))
                  const StatusBadge('Encerrado'),
                if (naoLido) const NewDot(),
              ],
            ),
            const SizedBox(height: 8),
            Text(aviso.titulo, style: AppText.pageTitle),
            const SizedBox(height: 16),
            Row(
              children: [
                DateBox(
                  month: mesAbreviado(aviso.data),
                  day: formatarDia(aviso.data),
                  color: aviso.categoria.cor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(diaDaSemana(aviso.data), style: AppText.cardTitle),
                      const SizedBox(height: 2),
                      Text(aviso.horario, style: AppText.caption),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(aviso.descricao, style: AppText.body),
            const SizedBox(height: 16),
            LinhaDeDetalhe('Local', aviso.local),
            LinhaDeDetalhe(
              'Publicado em',
              '${formatarData(publicadoEm)} às ${formatarHora(TimeOfDay.fromDateTime(publicadoEm))}',
            ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: () => _store.marcarAviso(aviso, naoLido: !naoLido),
              icon: Icon(
                naoLido
                    ? Icons.mark_email_read_outlined
                    : Icons.mark_email_unread_outlined,
              ),
              label: Text(
                naoLido ? 'Marcar como lido' : 'Marcar como não lido',
              ),
            ),
            if (aviso.criadoNoApp &&
                Permissoes.publicarAvisos(_store.perfilAtivo)) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => _excluir(aviso),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Excluir aviso'),
              ),
            ],
            const SizedBox(height: 16),
            const FaixaDemonstrativa(
              'Aviso de demonstração. A leitura fica registrada apenas neste aparelho.',
            ),
          ],
        );
      },
    );
  }
}
