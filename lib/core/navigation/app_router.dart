import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/navigation/app_routes.dart';
import 'package:siscon_mobile/features/mais/ajuda/ajuda_page.dart';
import 'package:siscon_mobile/features/mais/configuracoes/configuracoes_page.dart';
import 'package:siscon_mobile/features/mais/documentos/documentos_page.dart';
import 'package:siscon_mobile/features/mais/encomendas/encomendas_page.dart';
import 'package:siscon_mobile/features/mais/manutencao/manutencao_page.dart';
import 'package:siscon_mobile/features/mais/mensagens/mensagens_page.dart';
import 'package:siscon_mobile/features/mais/notificacoes/notificacoes_page.dart';
import 'package:siscon_mobile/features/mais/perfil/perfil_page.dart';
import 'package:siscon_mobile/features/mais/visitantes/visitantes_page.dart';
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
  };

  static Route<void>? gerarRota(RouteSettings settings) {
    final tela = _telas[settings.name];
    if (tela == null) return null;
    final (titulo, child) = tela;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => SubPage(titulo: titulo, child: child),
    );
  }
}
