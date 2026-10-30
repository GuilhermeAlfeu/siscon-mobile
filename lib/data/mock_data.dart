import 'package:flutter/material.dart';

import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/models.dart';

/// DADOS FICTÍCIOS, apenas para testar a interface.
/// Ainda não existe API nem banco de dados: quando existirem,
/// esta classe será substituída por repositórios que leem do backend.
abstract final class MockData {
  static const usuario = Usuario(
    nome: 'Ana',
    iniciais: 'AC',
    condominio: 'Jardim das Oliveiras',
    unidade: 'Bloco B · Apto 204',
  );

  static const cobranca = Cobranca(
    titulo: 'Condomínio · Novembro',
    valor: 'R\$ 685,00',
    vencimentoCurto: 'Vence em 05 nov',
    vencimentoLongo: 'Vencimento em 05 de novembro de 2026',
    diasParaVencer: 8,
    cicloDias: 30,
    itens: [
      ItemCobranca(descricao: 'Cota condominial', valor: 'R\$ 580,00'),
      ItemCobranca(descricao: 'Fundo de reserva', valor: 'R\$ 65,00'),
      ItemCobranca(descricao: 'Água · consumo da unidade', valor: 'R\$ 40,00'),
    ],
  );

  static const pagamentos = [
    Pagamento(
      titulo: 'Outubro 2026',
      pagoEm: 'Pago em 03 out 2026',
      valor: 'R\$ 685,00',
    ),
    Pagamento(
      titulo: 'Setembro 2026',
      pagoEm: 'Pago em 04 set 2026',
      valor: 'R\$ 672,50',
    ),
    Pagamento(
      titulo: 'Agosto 2026',
      pagoEm: 'Pago em 05 ago 2026',
      valor: 'R\$ 678,00',
    ),
  ];

  static const comunicados = [
    Comunicado(
      origem: 'ADMINISTRAÇÃO',
      quando: 'HOJE, 08:30',
      titulo: 'Limpeza da caixa d\'água',
      resumo:
          'Quarta, 28/10, das 9h às 12h. Programe-se para a interrupção de água.',
      cor: AppColors.orange,
      corSoft: AppColors.orangeSoft,
      novo: true,
    ),
    Comunicado(
      origem: 'ADMINISTRAÇÃO',
      quando: 'ONTEM',
      titulo: 'Assembleia de moradores',
      resumo: 'Nossa próxima reunião será em 29/10, às 19h, no salão de festas.',
      cor: AppColors.purple,
      corSoft: AppColors.purpleSoft,
    ),
  ];

  static const avisos = [
    Aviso(
      categoria: 'MANUTENÇÃO',
      titulo: 'Limpeza da caixa d\'água',
      mes: 'OUT',
      dia: '28',
      diaSemana: 'Quarta-feira, 28/10',
      horario: 'Das 9h às 12h',
      descricao:
          'Haverá interrupção de água durante a limpeza. Reserve água com antecedência e mantenha as torneiras fechadas.',
      local: 'Abastecimento suspenso em todos os blocos',
      localIcon: Icons.water_drop_outlined,
      cor: AppColors.orange,
      corSoft: AppColors.orangeSoft,
      novo: true,
      destaque: true,
    ),
    Aviso(
      categoria: 'REUNIÃO',
      titulo: 'Assembleia de moradores',
      mes: 'OUT',
      dia: '29',
      diaSemana: 'Quinta-feira, 29/10',
      horario: 'Às 19h',
      descricao:
          'Vamos conversar sobre as melhorias e a manutenção das áreas comuns. Sua participação faz a diferença.',
      local: 'Salão de festas',
      localIcon: Icons.place_outlined,
      cor: AppColors.purple,
      corSoft: AppColors.purpleSoft,
    ),
    Aviso(
      categoria: 'ÁREAS COMUNS',
      titulo: 'Cuidado com os jardins',
      mes: 'OUT',
      dia: '31',
      diaSemana: 'Sábado, 31/10',
      horario: 'Das 8h às 11h',
      descricao:
          'Nossa equipe fará a poda e a manutenção dos jardins. Evite circular pelas áreas sinalizadas durante o serviço.',
      local: 'Jardins e caminhos de acesso aos blocos',
      localIcon: Icons.place_outlined,
      cor: AppColors.success,
      corSoft: AppColors.successSoft,
    ),
  ];

  static const proximaReserva = Reserva(
    mes: 'OUT',
    dia: '25',
    local: 'Churrasqueira',
    quando: 'Domingo · 12h às 18h',
    status: 'Confirmada',
  );

  static const solicitacao = Solicitacao(
    titulo: 'Sua solicitação está em atendimento',
    detalhe: '#1042 · iluminação da garagem',
  );
}
