import 'package:flutter/foundation.dart';

import 'package:siscon_mobile/data/models/models.dart';

/// Contatos, achados e perdidos e prestação de contas.
///
/// As permissões ficam aqui para valerem mesmo que uma tela erre; sem login,
/// elas organizam a demonstração, mas não são segurança real.
mixin EstadoDaComunidade on ChangeNotifier {
  DateTime get agora;
  PerfilDeAcesso get perfilAtivo;
  String novoId(String prefixo);

  List<Contato> contatos = [];
  List<Achado> achados = [];
  List<Lancamento> lancamentos = [];

  bool adicionarContato({
    required String nome,
    required String telefone,
    String descricao = '',
  }) {
    if (!Permissoes.gerenciarContatos(perfilAtivo)) return false;
    contatos.add(
      Contato(
        id: novoId('contato'),
        nome: nome,
        telefone: telefone,
        descricao: descricao,
      ),
    );
    notifyListeners();
    return true;
  }

  bool removerContato(Contato contato) {
    if (!Permissoes.gerenciarContatos(perfilAtivo)) return false;
    contatos.remove(contato);
    notifyListeners();
    return true;
  }

  Achado registrarAchado({
    required String nome,
    required String descricao,
    Uint8List? foto,
  }) {
    final achado = Achado(
      id: novoId('achado'),
      nome: nome,
      descricao: descricao,
      registradoEm: agora,
      foto: foto,
    );
    achados.add(achado);
    notifyListeners();
    return achado;
  }

  bool marcarAchadoDevolvido(Achado achado) {
    if (!Permissoes.gerenciarAchados(perfilAtivo)) return false;
    achado.status = StatusAchado.devolvido;
    notifyListeners();
    return true;
  }

  bool removerAchado(Achado achado) {
    if (!Permissoes.gerenciarAchados(perfilAtivo)) return false;
    achados.remove(achado);
    notifyListeners();
    return true;
  }

  /// Meses com lançamentos, do mais recente ao mais antigo.
  List<DateTime> get mesesDasContas {
    final meses = lancamentos.map((l) => l.mes).toSet().toList()
      ..sort((a, b) => b.compareTo(a));
    return meses;
  }

  List<Lancamento> lancamentosDe(DateTime mes) =>
      lancamentos.where((l) => l.mes == mes).toList();

  int totalDe(DateTime mes, TipoLancamento tipo) =>
      lancamentosDe(mes)
          .where((l) => l.tipo == tipo)
          .fold(0, (total, l) => total + l.valorCentavos);

  bool adicionarLancamento({
    required String descricao,
    required TipoLancamento tipo,
    required int valorCentavos,
    required DateTime mes,
  }) {
    if (!Permissoes.gerenciarContas(perfilAtivo) || valorCentavos <= 0) {
      return false;
    }
    lancamentos.add(
      Lancamento(
        id: novoId('lancamento'),
        descricao: descricao,
        tipo: tipo,
        valorCentavos: valorCentavos,
        mes: DateTime(mes.year, mes.month),
      ),
    );
    notifyListeners();
    return true;
  }

  bool removerLancamento(Lancamento lancamento) {
    if (!Permissoes.gerenciarContas(perfilAtivo)) return false;
    lancamentos.remove(lancamento);
    notifyListeners();
    return true;
  }
}
