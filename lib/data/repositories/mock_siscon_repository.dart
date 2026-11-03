import 'package:siscon_mobile/data/mock/mock_data.dart';
import 'package:siscon_mobile/data/models/models.dart';
import 'package:siscon_mobile/data/repositories/siscon_repository.dart';

/// Entrega os dados fictícios enquanto não existe backend.
class MockSisconRepository implements SisconRepository {
  @override
  Future<Usuario> buscarUsuario() async => MockData.usuario;

  @override
  Future<List<Entrega>> buscarEntregas() async => [];

  @override
  Future<List<Contato>> buscarContatos() async => MockData.contatos;

  @override
  Future<List<Lancamento>> buscarLancamentos() async => MockData.lancamentos;

  @override
  Future<RegrasDeRecebimento> buscarRegrasDeRecebimento() async =>
      MockData.regrasDeRecebimento;

  @override
  Future<List<Aviso>> buscarAvisos() async => MockData.avisos;

  @override
  Future<List<Cobranca>> buscarCobrancasEmAberto() async =>
      MockData.cobrancasEmAberto;

  @override
  Future<List<Pagamento>> buscarPagamentos() async => MockData.pagamentos;

  @override
  Future<List<Espaco>> buscarEspacos() async => MockData.espacos;

  @override
  Future<List<Reserva>> buscarReservas() async => [];

  @override
  Future<List<Encomenda>> buscarEncomendas() async => MockData.encomendas;

  @override
  Future<List<Visitante>> buscarVisitantes() async => [];

  @override
  Future<List<Solicitacao>> buscarSolicitacoes() async => MockData.solicitacoes;

  @override
  Future<List<Mensagem>> buscarMensagens() async => MockData.mensagens;

  @override
  Future<Map<String, bool>> buscarPreferencias() async => MockData.preferencias;
}
