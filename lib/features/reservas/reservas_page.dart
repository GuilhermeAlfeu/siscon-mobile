import 'package:flutter/material.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/detalhe_widgets.dart';

class ReservasPage extends StatefulWidget {
  const ReservasPage({super.key});

  @override
  State<ReservasPage> createState() => _ReservasPageState();
}

class _ReservasPageState extends State<ReservasPage> {
  static const _azul = CorTematica(0xFF204CAB, 0xFF5B8DEF);

  static IconData _iconeDe(TipoEspaco tipo) => switch (tipo) {
    TipoEspaco.churrasqueira => Icons.local_fire_department_outlined,
    TipoEspaco.salaoDeFestas => Icons.celebration_outlined,
    TipoEspaco.quadra => Icons.sports_volleyball_outlined,
  };

  final _store = AppStore.instance;
  List<Reserva> get _reservas => _store.reservas;
  List<Espaco> get _espacos => _store.espacos;

  Future<void> _consultar(Espaco espaco) async {
    final agora = _store.agora;
    final dia = await showDatePicker(
      context: context,
      initialDate: agora,
      firstDate: DateTime(agora.year, agora.month, agora.day),
      lastDate: agora.add(const Duration(days: 180)),
      helpText: 'Escolha a data · ${espaco.nome}',
    );
    if (dia == null || !mounted) return;
    final inicio = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 12, minute: 0), helpText: 'Horário de início');
    if (inicio == null || !mounted) return;
    final fim = await showTimePicker(context: context, initialTime: TimeOfDay(hour: (inicio.hour + 2).clamp(0, 23), minute: inicio.minute), helpText: 'Horário de término');
    if (fim == null || !mounted) return;
    if (!espaco.aceitaIntervalo(inicio, fim)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Escolha um intervalo válido: ${espaco.horario.toLowerCase()}.')));
      return;
    }
    final nova = Reserva(espaco.nome, dia, inicio, fim);
    final impedimento = _store.validarReserva(nova);
    if (impedimento != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(impedimento)));
      return;
    }
    final confirmar = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Solicitar reserva'),
      content: Text('${espaco.nome}\n${formatarData(dia)} · ${formatarIntervalo(inicio, fim)}\n\nReserva de demonstração: a disponibilidade real ainda não é consultada.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Voltar')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmar'))],
    ));
    if (confirmar == true && mounted) {
      _store.adicionarReserva(nova);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reserva adicionada localmente (demonstração).')));
    }
  }

  void _escolherEspaco() {
    showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (sheet) => SafeArea(child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Escolha um espaço', style: AppText.sectionTitle),
        const SizedBox(height: 12),
        ..._espacos.map((espaco) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(_iconeDe(espaco.tipo), color: _azul),
          title: Text(espaco.nome),
          subtitle: Text('${espaco.descricao}\n${espaco.horario}'),
          isThreeLine: true,
          onTap: () {Navigator.pop(sheet); _consultar(espaco);},
        )),
      ]),
    )));
  }

  Future<void> _cancelar(BuildContext sheet, Reserva reserva) async {
    final confirmado = await confirmarAcao(sheet,
      titulo: 'Cancelar reserva',
      mensagem: 'Cancelar ${reserva.espaco} em ${formatarData(reserva.data)}, ${formatarIntervalo(reserva.inicio, reserva.fim)}? O cancelamento fica apenas neste aparelho.',
      acao: 'Cancelar reserva',
    );
    if (confirmado) _store.cancelarReserva(reserva);
  }

  void _minhasReservas() {
    showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (sheet) => SafeArea(child: AnimatedBuilder(animation: _store, builder: (context, _) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Minhas reservas', style: AppText.sectionTitle),
        const SizedBox(height: 12),
        if (_reservas.isEmpty) const Text('Nenhuma reserva criada.', style: AppText.body),
        ..._reservas.map((r) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.event_available_outlined, color: _azul),
          title: Text(r.espaco),
          subtitle: Text('${formatarData(r.data)} · ${formatarIntervalo(r.inicio, r.fim)}\n${r.situacao(_store.agora)}'),
          isThreeLine: true,
          trailing: r.podeCancelar(_store.agora) ? IconButton(tooltip: 'Cancelar reserva local', icon: const Icon(Icons.delete_outline), onPressed: () => _cancelar(sheet, r)) : null,
        )),
      ]),
    ))));
  }

  void _regras() => showDialog<void>(context: context, builder: (context) => AlertDialog(
    title: const Text('Regras de uso'),
    content: const Text('• Respeite o horário de funcionamento de cada espaço.\n• Preserve a limpeza e os equipamentos.\n• Evite ruídos excessivos.\n• As regras oficiais e eventuais taxas devem ser confirmadas com a administração do condomínio.'),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendi'))],
  ));

  @override
  Widget build(BuildContext context) {
    final proxima = _store.proximaReserva;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 28), children: [
      Row(children: [
        const Expanded(child: Text('Reservas', style: AppText.pageTitle)),
        Flexible(child: TextButton(onPressed: _minhasReservas, child: const Text('Minhas reservas'))),
      ]),
      const SizedBox(height: 3),
      const Text('Aproveite os espaços do condomínio.\nReserve e acompanhe tudo por aqui.', style: AppText.body),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Text('Sua próxima reserva', style: TextStyle(color: _azul, fontSize: 13, fontWeight: FontWeight.w600))),
          if (proxima != null) const Flexible(child: Text('● Demonstração', style: TextStyle(color: _azul, fontSize: 11))),
        ]),
        const SizedBox(height: 12),
        if (proxima == null) const Text('Você ainda não tem reservas.', style: AppText.body)
        else Row(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)), child: Column(children: [Text(formatarDia(proxima.data), style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: _azul)), Text('${mesAbreviado(proxima.data)}/${proxima.data.year}', style: AppText.caption)])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(proxima.espaco, style: AppText.cardTitle), Text(formatarData(proxima.data), style: AppText.caption), Text(formatarIntervalo(proxima.inicio, proxima.fim), style: AppText.caption)])),
        ]),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: _azul), onPressed: proxima == null ? _escolherEspaco : _minhasReservas, child: Text(proxima == null ? 'Consultar espaços' : 'Ver detalhes da reserva'))),
      ])),
      const SizedBox(height: 24),
      Row(children: [const Expanded(child: Text('Espaços comuns', style: AppText.sectionTitle)), Text('${_espacos.length} espaços', style: AppText.caption)]),
      const SizedBox(height: 6),
      const Text('Escolha um espaço para ver as datas disponíveis.', style: AppText.caption),
      const SizedBox(height: 12),
      ..._espacos.map((espaco) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Container(
        padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.surface, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Row(children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)), child: Icon(_iconeDe(espaco.tipo), color: _azul)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(espaco.nome, style: AppText.cardTitle), Text(espaco.descricao, style: AppText.caption)]))]),
          const SizedBox(height: 10),
          Row(children: [Expanded(child: Text(espaco.horario, style: AppText.caption)), Flexible(child: TextButton(onPressed: () => _consultar(espaco), child: const Text('Consultar datas ›')))]),
        ]),
      ))),
      const SizedBox(height: 8),
      Center(child: TextButton.icon(onPressed: _regras, icon: const Icon(Icons.assignment_outlined, size: 17), label: const Text('Consultar regras de uso'))),
      const Center(child: Text('Reservas demonstrativas, sem sincronização com a administração.', textAlign: TextAlign.center, style: AppText.caption)),
    ]);
  }
}
