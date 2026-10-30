/// Nomes das telas internas. As telas navegam por estes nomes, sem precisar
/// conhecer umas às outras; o mapeamento fica em `app_router.dart`.
abstract final class AppRoutes {
  static const perfil = '/mais/perfil';
  static const encomendas = '/mais/encomendas';
  static const visitantes = '/mais/visitantes';
  static const manutencao = '/mais/manutencao';
  static const mensagens = '/mais/mensagens';
  static const documentos = '/mais/documentos';
  static const notificacoes = '/mais/notificacoes';
  static const configuracoes = '/mais/configuracoes';
  static const ajuda = '/mais/ajuda';
}
