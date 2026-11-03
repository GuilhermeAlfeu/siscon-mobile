import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/features/avisos/aviso_detalhe_page.dart';
import 'package:siscon_mobile/features/avisos/novo_aviso_page.dart';
import 'package:siscon_mobile/features/financas/prestacao_contas_page.dart';
import 'package:siscon_mobile/features/mais/achados/achados_page.dart';
import 'package:siscon_mobile/features/mais/achados/novo_achado_page.dart';
import 'package:siscon_mobile/features/mais/contatos/contatos_page.dart';
import 'package:siscon_mobile/features/financas/cobranca_detalhe_page.dart';
import 'package:siscon_mobile/features/financas/pagamento_detalhe_page.dart';
import 'package:siscon_mobile/features/mais/ajuda/ajuda_page.dart';
import 'package:siscon_mobile/features/mais/configuracoes/configuracoes_page.dart';
import 'package:siscon_mobile/features/mais/documentos/documentos_page.dart';
import 'package:siscon_mobile/features/mais/encomendas/encomenda_detalhe_page.dart';
import 'package:siscon_mobile/features/mais/encomendas/encomendas_page.dart';
import 'package:siscon_mobile/features/mais/manutencao/manutencao_page.dart';
import 'package:siscon_mobile/features/mais/manutencao/solicitacao_detalhe_page.dart';
import 'package:siscon_mobile/features/mais/mensagens/mensagens_page.dart';
import 'package:siscon_mobile/features/mais/notificacoes/notificacoes_page.dart';
import 'package:siscon_mobile/features/mais/perfil/perfil_page.dart';
import 'package:siscon_mobile/features/mais/visitantes/visitante_detalhe_page.dart';
import 'package:siscon_mobile/features/mais/visitantes/visitantes_page.dart';
import 'package:siscon_mobile/features/portaria/central_portaria_page.dart';
import 'package:siscon_mobile/features/portaria/entrega_detalhe_page.dart';
import 'package:siscon_mobile/features/portaria/nova_entrega_page.dart';
import 'package:siscon_mobile/shared/widgets/sub_page.dart';

/// Monta a tela de cada rota dentro de uma [SubPage].
abstract final class AppRouter {
  static const _telas = <String, (String, Widget)>{
    AppRoutes.perfil: ('Meu perfil', PerfilPage()),
    AppRoutes.encomendas: ('Encomendas', EncomendasPage()),
    AppRoutes.visitantes: ('Visitantes', VisitantesPage()),
    AppRoutes.manutencao: ('Manutenção', ManutencaoPage()),
    AppRoutes.mensagens: ('Administração', MensagensPage()),
    AppRoutes.documentos: ('Documentos', DocumentosPage()),
    AppRoutes.notificacoes: ('Notificações', NotificacoesPage()),
    AppRoutes.configuracoes: ('Configurações', ConfiguracoesPage()),
    AppRoutes.ajuda: ('Ajuda e suporte', AjudaPage()),
    AppRoutes.portaria: ('Central da Portaria', CentralPortariaPage()),
    AppRoutes.novaEntrega: ('Nova entrega', NovaEntregaPage()),
    AppRoutes.contatos: ('Contatos úteis', ContatosPage()),
    AppRoutes.achados: ('Achados e perdidos', AchadosPage()),
    AppRoutes.novoAchado: ('Registrar item', NovoAchadoPage()),
    AppRoutes.prestacaoContas: ('Prestação de contas', PrestacaoContasPage()),
    AppRoutes.novoAviso: ('Novo aviso', NovoAvisoPage()),
  };

  static (String, Widget)? _detalhe(String? rota, String id) {
    return switch (rota) {
      AppRoutes.avisoDetalhe => ('Aviso', AvisoDetalhePage(id: id)),
      AppRoutes.encomendaDetalhe => ('Encomenda', EncomendaDetalhePage(id: id)),
      AppRoutes.entregaDetalhe => ('Entrega', EntregaDetalhePage(id: id)),
      AppRoutes.visitanteDetalhe => ('Visitante', VisitanteDetalhePage(id: id)),
      AppRoutes.solicitacaoDetalhe => (
        'Solicitação',
        SolicitacaoDetalhePage(id: id),
      ),
      AppRoutes.cobrancaDetalhe => ('Cobrança', CobrancaDetalhePage(id: id)),
      AppRoutes.pagamentoDetalhe => ('Pagamento', PagamentoDetalhePage(id: id)),
      _ => null,
    };
  }

  static Route<void>? gerarRota(RouteSettings settings) {
    final id = settings.arguments;
    final tela = id is String
        ? _detalhe(settings.name, id) ?? _telas[settings.name]
        : _telas[settings.name];
    if (tela == null) return null;
    final (titulo, child) = tela;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => SubPage(titulo: titulo, child: child),
    );
  }
}
