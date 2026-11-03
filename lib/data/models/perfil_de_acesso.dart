/// Papéis do sistema. Sem autenticação, o perfil é escolhido em Mais apenas
/// para demonstração; com login, virá da conta da pessoa.
enum PerfilDeAcesso {
  morador('Morador'),
  portaria('Portaria'),
  sindico('Síndico');

  const PerfilDeAcesso(this.rotulo);

  final String rotulo;
}

/// O que cada papel pode fazer além do uso comum de morador.
abstract final class Permissoes {
  static bool publicarAvisos(PerfilDeAcesso perfil) =>
      perfil != PerfilDeAcesso.morador;

  static bool registrarEncomendas(PerfilDeAcesso perfil) =>
      perfil == PerfilDeAcesso.portaria;

  static bool confirmarEntregas(PerfilDeAcesso perfil) =>
      perfil == PerfilDeAcesso.portaria;

  static bool gerenciarAchados(PerfilDeAcesso perfil) =>
      perfil != PerfilDeAcesso.morador;

  static bool gerenciarContatos(PerfilDeAcesso perfil) =>
      perfil == PerfilDeAcesso.sindico;

  static bool gerenciarContas(PerfilDeAcesso perfil) =>
      perfil == PerfilDeAcesso.sindico;

  static bool atualizarSolicitacoes(PerfilDeAcesso perfil) =>
      perfil == PerfilDeAcesso.sindico;
}
