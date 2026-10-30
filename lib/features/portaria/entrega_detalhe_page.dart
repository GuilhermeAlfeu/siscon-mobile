import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

class EntregaDetalhePage extends StatelessWidget {
  const EntregaDetalhePage({super.key, required this.id});

  final String id;

  Future<void> _cancelar(BuildContext context, Entrega entrega) async {
    final confirmado = await confirmarAcao(
      context,
      titulo: 'Cancelar entrega',
      mensagem: 'Cancelar esta entrega? O código deixa de valer. O cancelamento fica apenas neste aparelho.',
      acao: 'Cancelar entrega',
    );
    if (confirmado) AppStore.instance.cancelarEntrega(entrega);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final entrega = store.entregaPorId(id);
        if (entrega == null) return const ItemNaoEncontrado();
        final agora = store.agora;
        final status = entrega.statusEm(agora);
        final previsao = entrega.previsao;
        final passos = store.passosSimulaveis(entrega);

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(entrega.titulo, style: AppText.pageTitle),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(status.rotulo, tone: _tom(status)),
            ),
            const SizedBox(height: 16),
            _CartaoDoCodigo(codigo: entrega.codigo, agora: agora),
            const SizedBox(height: 8),
            const FaixaDemonstrativa(
              'Código demonstrativo: não é verificado pela portaria e não libera a entrada. Não use códigos de aplicativos de entrega como autorização.',
            ),
            const SizedBox(height: 16),
            LinhaDeDetalhe('Local de recebimento', entrega.local.rotulo),
            if (previsao != null)
              LinhaDeDetalhe(
                'Previsão de chegada',
                formatarDataEHora(previsao),
              ),
            if (entrega.observacoes.isNotEmpty)
              LinhaDeDetalhe('Observações', entrega.observacoes),
            if (status == StatusEntrega.expirada)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton.icon(
                  onPressed: () => store.renovarCodigo(entrega),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Gerar novo código'),
                ),
              ),
            if (store.podeCancelarEntrega(entrega))
              OutlinedButton.icon(
                onPressed: () => _cancelar(context, entrega),
                icon: const Icon(Icons.close),
                label: const Text('Cancelar entrega'),
              ),
            const SizedBox(height: 16),
            const Text('Histórico', style: AppText.sectionTitle),
            const SizedBox(height: 10),
            for (final evento in entrega.historicoEm(agora))
              LinhaDeDetalhe(formatarDataEHora(evento.data), evento.descricao),
            if (passos.isNotEmpty) ...[
              const SizedBox(height: 8),
              PainelDeSimulacao(
                explicacao: 'Estes botões só demonstram o acompanhamento. Na vida real, estas etapas são da portaria, e nada aqui foi confirmado por ela.',
                acoes: [
                  for (final passo in passos)
                    OutlinedButton(
                      onPressed: () =>
                          store.simularStatusDaPortaria(entrega, passo),
                      child: Text('Simular: ${passo.rotulo}'),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  BadgeTone _tom(StatusEntrega status) => switch (status) {
    StatusEntrega.entregueAoMorador => BadgeTone.success,
    StatusEntrega.cancelada || StatusEntrega.expirada => BadgeTone.accent,
    StatusEntrega.aguardando => BadgeTone.warning,
    _ => BadgeTone.info,
  };
}

class _CartaoDoCodigo extends StatelessWidget {
  const _CartaoDoCodigo({required this.codigo, required this.agora});

  final CodigoEntrega codigo;
  final DateTime agora;

  String get _situacao {
    if (codigo.valido(agora)) {
      return 'Válido até ${formatarDataEHora(codigo.expiraEm)}';
    }
    return switch (codigo.estado) {
      EstadoDoCodigo.usado => 'Código já utilizado',
      EstadoDoCodigo.cancelado => 'Código cancelado',
      _ => 'Código expirado às ${formatarHoraDe(codigo.expiraEm)}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final valido = codigo.valido(agora);

    return SisconCard(
      color: AppColors.primarySoft,
      borderColor: AppColors.primarySoft,
      child: Column(
        children: [
          const Text('Código de identificação', style: AppText.caption),
          const SizedBox(height: 6),
          FittedBox(
            child: Text(
              codigo.valor,
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                letterSpacing: 6,
                color: valido ? AppColors.primary : AppColors.textMuted,
                decoration: valido ? null : TextDecoration.lineThrough,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(_situacao, textAlign: TextAlign.center, style: AppText.caption),
        ],
      ),
    );
  }
}
