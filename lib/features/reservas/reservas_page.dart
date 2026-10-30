import 'package:flutter/material.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/data/app_store.dart';

class ReservasPage extends StatefulWidget {
  const ReservasPage({super.key});

  @override
  State<ReservasPage> createState() => _ReservasPageState();
}

class _Espaco {
  const _Espaco(this.nome, this.descricao, this.horario, this.icone);
  final String nome;
  final String descricao;
  final String horario;
  final IconData icone;
}

class _ReservasPageState extends State<ReservasPage> {
  static const _azul = Color(0xFF204CAB);
  static const _espacos = [
    _Espaco('Churrasqueira', 'Até 20 pessoas · Área com churrasqueira', 'Das 10h às 22h', Icons.local_fire_department_outlined),
    _Espaco('Salão de festas', 'Até 50 pessoas · Cozinha de apoio', 'Das 9h às 22h', Icons.celebration_outlined),
    _Espaco('Quadra poliesportiva', 'Até 12 pessoas · Uso por hora', 'Das 8h às 22h', Icons.sports_volleyball_outlined),
  ];

  final _store = AppStore.instance;
  List<ReservaItem> get _reservas => _store.reservas;
  String _data(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  String _hora(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _consultar(_Espaco espaco) async {
    final agora = DateTime.now();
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
    final minInicio = inicio.hour * 60 + inicio.minute;
    final minFim = fim.hour * 60 + fim.minute;
    final abre = espaco.nome == 'Churrasqueira' ? 10 : espaco.nome == 'Salão de festas' ? 9 : 8;
    if (minInicio < abre * 60 || minFim > 22 * 60 || minFim <= minInicio) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Escolha um intervalo válido: ${espaco.horario.toLowerCase()}.')));
      return;
    }
    final conflito = _reservas.any((r) => r.espaco == espaco.nome && DateUtils.isSameDay(r.data, dia) && minInicio < r.fim.hour * 60 + r.fim.minute && minFim > r.inicio.hour * 60 + r.inicio.minute);
    if (conflito) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Já existe uma reserva local nesse horário.')));
      return;
    }
    final confirmar = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Solicitar reserva'),
      content: Text('${espaco.nome}\n${_data(dia)} · ${_hora(inicio)} às ${_hora(fim)}\n\nReserva de demonstração: a disponibilidade real ainda não é consultada.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Voltar')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmar'))],
    ));
    if (confirmar == true && mounted) {
      _store.adicionarReserva(ReservaItem(espaco.nome, dia, inicio, fim));
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reserva adicionada localmente (demonstração).')));
    }
  }

  void _minhasReservas() {
    showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (context) => SafeArea(child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Minhas reservas', style: AppText.sectionTitle),
        const SizedBox(height: 12),
        if (_reservas.isEmpty) const Text('Nenhuma reserva criada nesta sessão.', style: AppText.body),
        ..._reservas.map((r) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.event_available_outlined, color: _azul),
          title: Text(r.espaco),
          subtitle: Text('${_data(r.data)} · ${_hora(r.inicio)} às ${_hora(r.fim)}'),
          trailing: IconButton(tooltip: 'Cancelar reserva local', icon: const Icon(Icons.delete_outline), onPressed: () {_store.cancelarReserva(r); setState(() {}); Navigator.pop(context); _minhasReservas();}),
        )),
      ]),
    )));
  }

  void _regras() => showDialog<void>(context: context, builder: (context) => AlertDialog(
    title: const Text('Regras de uso'),
    content: const Text('• Respeite o horário de funcionamento de cada espaço.\n• Preserve a limpeza e os equipamentos.\n• Evite ruídos excessivos.\n• As regras oficiais e eventuais taxas devem ser confirmadas com a administração do condomínio.'),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendi'))],
  ));

  @override
  Widget build(BuildContext context) {
    final proxima = _reservas.where((r) => !r.data.isBefore(DateUtils.dateOnly(DateTime.now()))).toList()..sort((a, b) => a.data.compareTo(b.data));
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 28), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Reservas', style: AppText.pageTitle),
        TextButton(onPressed: _minhasReservas, child: const Text('Minhas reservas')),
      ]),
      const SizedBox(height: 3),
      const Text('Aproveite os espaços do condomínio.\nReserve e acompanhe tudo por aqui.', style: AppText.body),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Sua próxima reserva', style: TextStyle(color: _azul, fontSize: 13, fontWeight: FontWeight.w600)),
          if (proxima.isNotEmpty) const Text('● Demonstração', style: TextStyle(color: _azul, fontSize: 11)),
        ]),
        const SizedBox(height: 12),
        if (proxima.isEmpty) const Text('Você ainda não tem reservas nesta sessão.', style: AppText.body)
        else Row(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: Column(children: [Text('${proxima.first.data.day}', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: _azul)), Text('${proxima.first.data.month}/${proxima.first.data.year}', style: AppText.caption)])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(proxima.first.espaco, style: AppText.cardTitle), Text(_data(proxima.first.data), style: AppText.caption), Text('${_hora(proxima.first.inicio)} às ${_hora(proxima.first.fim)}', style: AppText.caption)])),
        ]),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: _azul), onPressed: proxima.isEmpty ? () => _consultar(_espacos.first) : _minhasReservas, child: Text(proxima.isEmpty ? 'Consultar espaços' : 'Ver detalhes da reserva'))),
      ])),
      const SizedBox(height: 24),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Espaços comuns', style: AppText.sectionTitle), Text('${_espacos.length} espaços', style: AppText.caption)]),
      const SizedBox(height: 6),
      const Text('Escolha um espaço para ver as datas disponíveis.', style: AppText.caption),
      const SizedBox(height: 12),
      ..._espacos.map((espaco) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Container(
        padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Row(children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)), child: Icon(espaco.icone, color: _azul)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(espaco.nome, style: AppText.cardTitle), Text(espaco.descricao, style: AppText.caption)]))]),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(espaco.horario, style: AppText.caption), TextButton(onPressed: () => _consultar(espaco), child: const Text('Consultar datas ›'))]),
        ]),
      ))),
      const SizedBox(height: 8),
      Center(child: TextButton.icon(onPressed: _regras, icon: const Icon(Icons.assignment_outlined, size: 17), label: const Text('Consultar regras de uso'))),
      const Center(child: Text('Reservas demonstrativas, sem sincronização com a administração.', textAlign: TextAlign.center, style: AppText.caption)),
    ]);
  }
}
