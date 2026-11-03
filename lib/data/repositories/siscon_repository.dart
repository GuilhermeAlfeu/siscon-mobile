import 'package:siscon_mobile/data/models/models.dart';

/// Contrato de leitura dos dados do condomínio.
///
/// As telas não falam com esta interface: elas leem o `AppStore`, que carrega
/// os dados por aqui. Para ligar o backend, basta criar outra implementação e
/// entregá-la em `main.dart`.
abstract interface class SisconRepository {
  Future<Usuario> buscarUsuario();
  Future<List<Aviso>> buscarAvisos();
  Future<List<Cobranca>> buscarCobrancasEmAberto();
  Future<List<Pagamento>> buscarPagamentos();
  Future<List<Espaco>> buscarEspacos();
  Future<List<Reserva>> buscarReservas();
  Future<List<Encomenda>> buscarEncomendas();
  Future<List<Entrega>> buscarEntregas();
  Future<List<Contato>> buscarContatos();
  Future<List<Lancamento>> buscarLancamentos();
  Future<RegrasDeRecebimento> buscarRegrasDeRecebimento();
  Future<List<Visitante>> buscarVisitantes();
  Future<List<Solicitacao>> buscarSolicitacoes();
  Future<List<Mensagem>> buscarMensagens();
  Future<Map<String, bool>> buscarPreferencias();
}
