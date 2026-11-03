import 'package:siscon_mobile/data/models/models.dart';

/// DADOS FICTÍCIOS, apenas para testar a interface.
/// Ainda não existe API nem banco de dados: é a fonte usada por
/// `MockSisconRepository` até existir um repositório ligado ao backend.
abstract final class MockData {
  static const usuario = Usuario(
    nome: 'Ana',
    iniciais: 'AC',
    unidades: [
      Unidade(
        condominio: 'Jardim das Oliveiras',
        bloco: 'Bloco B',
        apartamento: 'Apto 204',
      ),
    ],
  );

  /// Configuração demonstrativa; o morador não pode alterá-la.
  static const regrasDeRecebimento = RegrasDeRecebimento(
    modalidade: ModalidadeDeRecebimento.ambas,
  );

  static final cobrancasEmAberto = [
    Cobranca(
      id: 'cobranca-2026-11',
      titulo: 'Condomínio · Novembro',
      vencimento: DateTime(2026, 11, 5),
      cicloDias: 30,
      itens: const [
        ItemCobranca(descricao: 'Cota condominial', valorCentavos: 58000),
        ItemCobranca(descricao: 'Fundo de reserva', valorCentavos: 6500),
        ItemCobranca(
          descricao: 'Água · consumo da unidade',
          valorCentavos: 4000,
        ),
      ],
    ),
  ];

  static final pagamentos = [
    Pagamento(
      id: 'pagamento-2026-10',
      referencia: DateTime(2026, 10),
      pagoEm: DateTime(2026, 10, 3),
      valorCentavos: 68500,
    ),
    Pagamento(
      id: 'pagamento-2026-09',
      referencia: DateTime(2026, 9),
      pagoEm: DateTime(2026, 9, 4),
      valorCentavos: 67250,
    ),
    Pagamento(
      id: 'pagamento-2026-08',
      referencia: DateTime(2026, 8),
      pagoEm: DateTime(2026, 8, 5),
      valorCentavos: 67800,
    ),
  ];

  static final avisos = [
    Aviso(
      id: 'aviso-limpeza',
      categoria: CategoriaAviso.manutencao,
      titulo: 'Limpeza da caixa d\'água',
      data: DateTime(2026, 10, 28),
      horario: 'Das 9h às 12h',
      descricao: 'Haverá interrupção de água durante a limpeza. Reserve água com antecedência e mantenha as torneiras fechadas.',
      resumo: 'Quarta, 28/10, das 9h às 12h. Programe-se para a interrupção de água.',
      local: 'Abastecimento suspenso em todos os blocos',
      publicadoEm: DateTime(2026, 10, 27, 8, 30),
      novo: true,
      destaque: true,
    ),
    Aviso(
      id: 'aviso-assembleia',
      categoria: CategoriaAviso.reuniao,
      titulo: 'Assembleia de moradores',
      data: DateTime(2026, 10, 29),
      horario: 'Às 19h',
      descricao: 'Vamos conversar sobre as melhorias e a manutenção das áreas comuns. Sua participação faz a diferença.',
      resumo:
          'Nossa próxima reunião será em 29/10, às 19h, no salão de festas.',
      local: 'Salão de festas',
      publicadoEm: DateTime(2026, 10, 26, 8, 30),
    ),
    Aviso(
      id: 'aviso-jardins',
      categoria: CategoriaAviso.areasComuns,
      titulo: 'Cuidado com os jardins',
      data: DateTime(2026, 10, 31),
      horario: 'Das 8h às 11h',
      descricao: 'Nossa equipe fará a poda e a manutenção dos jardins. Evite circular pelas áreas sinalizadas durante o serviço.',
      local: 'Jardins e caminhos de acesso aos blocos',
      publicadoEm: DateTime(2026, 10, 26, 8, 30),
    ),
  ];

  /// Telefones de emergência são públicos; os demais são fictícios.
  static const contatos = [
    Contato(
      id: 'contato-portaria',
      nome: 'Portaria',
      telefone: '(00) 0000-0000',
      descricao: 'Número de exemplo',
    ),
    Contato(
      id: 'contato-administracao',
      nome: 'Administração',
      telefone: '(00) 0000-0001',
      descricao: 'Número de exemplo',
    ),
    Contato(
      id: 'contato-policia',
      nome: 'Polícia Militar',
      telefone: '190',
      descricao: 'Emergência',
    ),
    Contato(
      id: 'contato-samu',
      nome: 'SAMU',
      telefone: '192',
      descricao: 'Emergência',
    ),
    Contato(
      id: 'contato-bombeiros',
      nome: 'Corpo de Bombeiros',
      telefone: '193',
      descricao: 'Emergência',
    ),
  ];

  static final lancamentos = [
    Lancamento(
      id: 'lancamento-1',
      descricao: 'Taxas condominiais',
      tipo: TipoLancamento.receita,
      valorCentavos: 4110000,
      mes: DateTime(2026, 10),
    ),
    Lancamento(
      id: 'lancamento-2',
      descricao: 'Folha da portaria',
      tipo: TipoLancamento.despesa,
      valorCentavos: 1850000,
      mes: DateTime(2026, 10),
    ),
    Lancamento(
      id: 'lancamento-3',
      descricao: 'Água e energia das áreas comuns',
      tipo: TipoLancamento.despesa,
      valorCentavos: 920000,
      mes: DateTime(2026, 10),
    ),
    Lancamento(
      id: 'lancamento-4',
      descricao: 'Manutenção dos jardins',
      tipo: TipoLancamento.despesa,
      valorCentavos: 310000,
      mes: DateTime(2026, 10),
    ),
    Lancamento(
      id: 'lancamento-5',
      descricao: 'Taxas condominiais',
      tipo: TipoLancamento.receita,
      valorCentavos: 4035000,
      mes: DateTime(2026, 9),
    ),
    Lancamento(
      id: 'lancamento-6',
      descricao: 'Folha da portaria',
      tipo: TipoLancamento.despesa,
      valorCentavos: 1850000,
      mes: DateTime(2026, 9),
    ),
  ];

  static const espacos = [
    Espaco(
      tipo: TipoEspaco.churrasqueira,
      nome: 'Churrasqueira',
      descricao: 'Até 20 pessoas · Área com churrasqueira',
      horaAbertura: 10,
      horaFechamento: 22,
    ),
    Espaco(
      tipo: TipoEspaco.salaoDeFestas,
      nome: 'Salão de festas',
      descricao: 'Até 50 pessoas · Cozinha de apoio',
      horaAbertura: 9,
      horaFechamento: 22,
    ),
    Espaco(
      tipo: TipoEspaco.quadra,
      nome: 'Quadra poliesportiva',
      descricao: 'Até 12 pessoas · Uso por hora',
      horaAbertura: 8,
      horaFechamento: 22,
    ),
  ];

  static List<Encomenda> get encomendas => [
    Encomenda(
      id: 'encomenda-1',
      titulo: 'Encomenda na portaria',
      local: 'Portaria',
      recebidaEm: DateTime(2026, 10, 29, 14, 20),
      status: StatusEncomenda.pendente,
    ),
    Encomenda(
      id: 'encomenda-2',
      titulo: 'Pacote retirado',
      local: 'Portaria',
      recebidaEm: DateTime(2026, 10, 20, 10, 5),
      retiradaEm: DateTime(2026, 10, 20, 18, 40),
      status: StatusEncomenda.retirada,
    ),
  ];

  static List<Solicitacao> get solicitacoes => [
    Solicitacao(
      id: 'solicitacao-1042',
      titulo: 'Iluminação da garagem',
      local: 'Garagem',
      descricao: 'Solicitação #1042 (exemplo demonstrativo).',
      categoria: 'Elétrica',
      criadaEm: DateTime(2026, 10, 22, 9, 15),
      historico: [
        EventoSolicitacao(
          data: DateTime(2026, 10, 22, 9, 15),
          descricao: 'Solicitação registrada (exemplo)',
        ),
        EventoSolicitacao(
          data: DateTime(2026, 10, 23, 11),
          descricao: 'Em atendimento (exemplo)',
        ),
      ],
      status: StatusSolicitacao.emAtendimento,
    ),
  ];

  static const mensagens = [
    Mensagem(
      texto:
          'Olá! Este é um canal demonstrativo de contato com a administração.',
      daAdministracao: true,
    ),
  ];

  static const preferencias = {
    'Avisos': true,
    'Reservas': true,
    'Encomendas': true,
    'Entregas': true,
    'Financeiro': true,
  };
}
