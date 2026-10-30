import 'package:flutter/material.dart';
import 'package:siscon_mobile/core/theme/app_theme.dart';
import 'package:siscon_mobile/core/utils/formatadores.dart';
import 'package:siscon_mobile/data/app_store.dart';
import 'package:siscon_mobile/shared/widgets/siscon_widgets.dart';

final _store = AppStore.instance;

void _abrir(BuildContext context, String titulo, Widget tela) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _SubPage(titulo: titulo, child: tela)));

/// Atalhos para os serviços de Mais a partir de outras telas.
void abrirEncomendas(BuildContext context) => _abrir(context, 'Encomendas', const _EncomendasPage());
void abrirVisitantes(BuildContext context) => _abrir(context, 'Visitantes', const _VisitantesPage());
void abrirManutencao(BuildContext context) => _abrir(context, 'Manutenção', const _ManutencaoPage());
void abrirNotificacoes(BuildContext context) => _abrir(context, 'Notificações', const _NotificacoesPage());

class MaisPage extends StatefulWidget {
  const MaisPage({super.key});
  @override
  State<MaisPage> createState() => _MaisPageState();
}

class _MaisPageState extends State<MaisPage> {
  void abrir(String titulo, Widget tela) => _abrir(context, titulo, tela);
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: _store, builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Mais', style: AppText.pageTitle),
    const SizedBox(height: 4),
    const Text('Serviços e configurações do seu condomínio.', style: AppText.body),
    const SizedBox(height: 18),
    _Panel(child: ListTile(contentPadding: EdgeInsets.zero, leading: const CircleAvatar(backgroundColor: AppColors.primarySoft, child: Icon(Icons.person_outline, color: AppColors.primary)), title: Text(_store.usuario.nome, style: AppText.cardTitle), subtitle: Text('${_store.usuario.condominio} · ${_store.usuario.unidade}'), trailing: const Icon(Icons.chevron_right), onTap: () => abrir('Meu perfil', const _PerfilPage()))),
    const SizedBox(height: 22), const Text('Serviços do condomínio', style: AppText.sectionTitle), const SizedBox(height: 10),
    _Menu(icon: Icons.inventory_2_outlined, title: 'Encomendas', subtitle: 'Acompanhe suas entregas', onTap: () => abrir('Encomendas', const _EncomendasPage())),
    _Menu(icon: Icons.people_outline, title: 'Visitantes', subtitle: 'Gerencie autorizações de entrada', onTap: () => abrir('Visitantes', const _VisitantesPage())),
    _Menu(icon: Icons.build_outlined, title: 'Manutenção', subtitle: 'Solicitações e acompanhamento', onTap: () => abrir('Manutenção', const _ManutencaoPage())),
    _Menu(icon: Icons.chat_bubble_outline, title: 'Fale com a administração', subtitle: 'Envie mensagens', onTap: () => abrir('Administração', const _ChatPage())),
    _Menu(icon: Icons.description_outlined, title: 'Documentos', subtitle: 'Regimentos, atas e arquivos', onTap: () => abrir('Documentos', const _DocumentosPage())),
    const SizedBox(height: 18), const Text('Preferências', style: AppText.sectionTitle), const SizedBox(height: 10),
    _Menu(icon: Icons.notifications_none, title: 'Notificações', subtitle: 'Gerencie seus alertas', onTap: () => abrir('Notificações', const _NotificacoesPage())),
    _Menu(icon: Icons.settings_outlined, title: 'Configurações', subtitle: 'Preferências e segurança', onTap: () => abrir('Configurações', const _ConfiguracoesPage())),
    _Menu(icon: Icons.help_outline, title: 'Ajuda e suporte', subtitle: 'Perguntas frequentes', onTap: () => abrir('Ajuda e suporte', const _AjudaPage())),
    const SizedBox(height: 12), TextButton.icon(onPressed: () => showDialog<void>(context: context, builder: (ctx) => AlertDialog(title: const Text('Sair da conta'), content: const Text('A autenticação ainda não foi integrada. Esta ação estará disponível quando houver login.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Entendi'))])), icon: const Icon(Icons.logout, color: Colors.red), label: const Text('Sair da conta', style: TextStyle(color: Colors.red))),
    const Center(child: Text('SISCON • Versão demonstrativa', style: AppText.caption)),
  ]));
}

class _SubPage extends StatelessWidget {
  const _SubPage({required this.titulo, required this.child});
  final String titulo;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(titulo), backgroundColor: AppColors.surface), body: SafeArea(child: child));
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 10), child: SisconCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: child));
}

class _Menu extends StatelessWidget {
  const _Menu({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _Panel(child: ListTile(contentPadding: EdgeInsets.zero, leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.primary)), title: Text(title, style: AppText.cardTitle), subtitle: Text(subtitle, style: AppText.caption), trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted), onTap: onTap));
}

Widget _listaVazia(String texto) => Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(texto, textAlign: TextAlign.center, style: AppText.body)));
InputDecoration _decoracao(String label) => InputDecoration(labelText: label, border: const OutlineInputBorder());

class _PerfilPage extends StatefulWidget {const _PerfilPage(); @override State<_PerfilPage> createState() => _PerfilPageState();}
class _PerfilPageState extends State<_PerfilPage> {
  late final nome = TextEditingController(text: _store.nome);
  late final telefone = TextEditingController(text: _store.telefone);
  late final email = TextEditingController(text: _store.email);
  final chave = GlobalKey<FormState>();
  @override void dispose() {nome.dispose(); telefone.dispose(); email.dispose(); super.dispose();}
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Text('Condomínio: ${_store.usuario.condominio}', style: AppText.cardTitle),
    Text('Unidade: ${_store.usuario.unidade}', style: AppText.body), const SizedBox(height: 20),
    Form(key: chave, child: Column(children: [TextFormField(controller: nome, decoration: _decoracao('Nome completo'), validator: (v) => v == null || v.trim().isEmpty ? 'Informe seu nome' : null), const SizedBox(height: 12), TextFormField(controller: telefone, keyboardType: TextInputType.phone, decoration: _decoracao('Telefone')), const SizedBox(height: 12), TextFormField(controller: email, keyboardType: TextInputType.emailAddress, decoration: _decoracao('E-mail'), validator: (v) => v != null && v.isNotEmpty && !v.contains('@') ? 'E-mail inválido' : null), const SizedBox(height: 18), FilledButton(onPressed: () {if (chave.currentState!.validate()) {_store.atualizarPerfil(nome.text.trim(), telefone.text.trim(), email.text.trim()); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perfil atualizado nesta sessão.')));}}, child: const Text('Salvar alterações'))]))
  ]);
}

class _EncomendasPage extends StatelessWidget {
  const _EncomendasPage();
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _store,
    builder: (context, _) => ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Suas entregas', style: AppText.sectionTitle),
        const SizedBox(height: 12),
        ..._store.encomendas.map(
          (item) => _Panel(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.inventory_2_outlined, color: AppColors.primary),
              title: Text(item.titulo),
              subtitle: Text('${item.detalhe}\n${item.status}'),
              isThreeLine: true,
              trailing: item.status == 'Pendente'
                  ? TextButton(
                      onPressed: () => _store.atualizarStatus(item, 'Retirada'),
                      child: const Text('Marcar retirada'),
                    )
                  : const Icon(Icons.check_circle_outline, color: AppColors.success),
            ),
          ),
        ),
      ],
    ),
  );
}

class _VisitantesPage extends StatefulWidget {const _VisitantesPage(); @override State<_VisitantesPage> createState() => _VisitantesPageState();}
class _VisitantesPageState extends State<_VisitantesPage> {
  Future<void> adicionar() async {
    final novo = await showDialog<Registro>(context: context, builder: (_) => const _NovoVisitanteDialog());
    if (novo != null) _store.adicionarVisitante(novo);
  }
  @override Widget build(BuildContext context) => AnimatedBuilder(animation: _store, builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [FilledButton.icon(onPressed: adicionar, icon: const Icon(Icons.person_add_alt_1), label: const Text('Novo visitante')), const SizedBox(height: 14), if (_store.visitantes.isEmpty) _listaVazia('Nenhuma autorização cadastrada nesta sessão.'), ..._store.visitantes.map((item) => _Panel(child: ListTile(title: Text(item.titulo), subtitle: Text('${item.detalhe} · ${item.status}'), trailing: item.status == 'Autorizado' ? TextButton(onPressed: () => _store.atualizarStatus(item, 'Revogado'), child: const Text('Revogar')) : const Icon(Icons.block_outlined))))]));
}

/// O diálogo é dono dos controllers: eles só são descartados depois da
/// animação de saída, quando os campos já saíram da árvore.
class _NovoVisitanteDialog extends StatefulWidget {const _NovoVisitanteDialog(); @override State<_NovoVisitanteDialog> createState() => _NovoVisitanteDialogState();}
class _NovoVisitanteDialogState extends State<_NovoVisitanteDialog> {
  final nome = TextEditingController();
  final documento = TextEditingController();
  DateTime dia = DateTime.now();
  @override void dispose() {nome.dispose(); documento.dispose(); super.dispose();}
  Future<void> escolherDia() async {
    final escolhido = await showDatePicker(context: context, initialDate: dia, firstDate: DateUtils.dateOnly(DateTime.now()), lastDate: DateTime.now().add(const Duration(days: 180)));
    if (escolhido != null && mounted) setState(() => dia = escolhido);
  }
  void autorizar() {
    if (nome.text.trim().isEmpty) {ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe o nome do visitante.'))); return;}
    Navigator.pop(context, Registro(nome.text.trim(), 'Visita em ${formatarData(dia)}', 'Autorizado', extra: documento.text.trim()));
  }
  @override Widget build(BuildContext context) => AlertDialog(title: const Text('Novo visitante'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: nome, decoration: _decoracao('Nome do visitante')), const SizedBox(height: 12), TextField(controller: documento, decoration: _decoracao('Documento (opcional)')), const SizedBox(height: 12), OutlinedButton.icon(onPressed: escolherDia, icon: const Icon(Icons.calendar_today_outlined), label: Text(formatarData(dia)))])), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')), FilledButton(onPressed: autorizar, child: const Text('Autorizar'))]);
}

class _ManutencaoPage extends StatefulWidget {const _ManutencaoPage(); @override State<_ManutencaoPage> createState() => _ManutencaoPageState();}
class _ManutencaoPageState extends State<_ManutencaoPage> {
  Future<void> adicionar() async {
    final nova = await showDialog<Registro>(context: context, builder: (_) => const _NovaManutencaoDialog());
    if (nova != null) _store.adicionarManutencao(nova);
  }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _store,
    builder: (context, _) => ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FilledButton.icon(
          onPressed: adicionar,
          icon: const Icon(Icons.add),
          label: const Text('Nova solicitação'),
        ),
        const SizedBox(height: 14),
        if (_store.manutencoes.isEmpty)
          _listaVazia('Nenhuma solicitação cadastrada nesta sessão.'),
        ..._store.manutencoes.map(
          (item) => _Panel(
            child: ListTile(
              title: Text(item.titulo),
              subtitle: Text('${item.extra} · ${item.status}\n${item.detalhe}'),
              isThreeLine: true,
              onTap: () => showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(item.titulo),
                  content: Text(
                    'Categoria: ${item.extra}\nStatus: ${item.status}\n\n${item.detalhe}\n\nO andamento real depende da administração.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Fechar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _NovaManutencaoDialog extends StatefulWidget {const _NovaManutencaoDialog(); @override State<_NovaManutencaoDialog> createState() => _NovaManutencaoDialogState();}
class _NovaManutencaoDialogState extends State<_NovaManutencaoDialog> {
  final titulo = TextEditingController();
  final descricao = TextEditingController();
  String categoria = 'Elétrica';
  @override void dispose() {titulo.dispose(); descricao.dispose(); super.dispose();}
  void enviar() {
    if (titulo.text.trim().isEmpty || descricao.text.trim().isEmpty) {ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha assunto e descrição.'))); return;}
    Navigator.pop(context, Registro(titulo.text.trim(), descricao.text.trim(), 'Aberta', extra: categoria));
  }
  @override Widget build(BuildContext context) => AlertDialog(title: const Text('Nova solicitação'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [DropdownButtonFormField<String>(initialValue: categoria, decoration: _decoracao('Categoria'), items: ['Elétrica', 'Hidráulica', 'Limpeza', 'Estrutura', 'Outros'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => categoria = v ?? categoria)), const SizedBox(height: 12), TextField(controller: titulo, decoration: _decoracao('Local ou assunto')), const SizedBox(height: 12), TextField(controller: descricao, maxLines: 3, decoration: _decoracao('Descrição'))])), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')), FilledButton(onPressed: enviar, child: const Text('Enviar'))]);
}

class _ChatPage extends StatefulWidget {const _ChatPage(); @override State<_ChatPage> createState() => _ChatPageState();}
class _ChatPageState extends State<_ChatPage> {
  final campo = TextEditingController();
  @override void dispose() {campo.dispose(); super.dispose();}
  @override Widget build(BuildContext context) => Column(children: [const Padding(padding: EdgeInsets.all(12), child: Text('Conversa demonstrativa: as mensagens não são enviadas à administração.', style: AppText.caption)), Expanded(child: AnimatedBuilder(animation: _store, builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: _store.mensagens.asMap().entries.map((entry) => Align(alignment: entry.key == 0 ? Alignment.centerLeft : Alignment.centerRight, child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(12), constraints: const BoxConstraints(maxWidth: 300), decoration: BoxDecoration(color: entry.key == 0 ? Colors.white : AppColors.primarySoft, borderRadius: BorderRadius.circular(14)), child: Text(entry.value)))).toList()))), Padding(padding: const EdgeInsets.all(12), child: Row(children: [Expanded(child: TextField(controller: campo, decoration: _decoracao('Digite sua mensagem'))), IconButton(onPressed: () {if (campo.text.trim().isNotEmpty) {_store.enviarMensagem(campo.text.trim()); campo.clear();}}, icon: const Icon(Icons.send, color: AppColors.primary))]))]);
}

class _DocumentosPage extends StatelessWidget {
  const _DocumentosPage();
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [const Text('Biblioteca do condomínio', style: AppText.sectionTitle), const SizedBox(height: 6), const Text('Documentos ilustrativos; os arquivos oficiais serão disponibilizados pela administração.', style: AppText.body), const SizedBox(height: 16), for (final item in ['Regimento interno', 'Convenção do condomínio', 'Atas de assembleia', 'Outros documentos']) _Panel(child: ListTile(leading: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.primary), title: Text(item), subtitle: const Text('Arquivo ainda não disponibilizado'), trailing: const Icon(Icons.chevron_right), onTap: () => showDialog<void>(context: context, builder: (ctx) => AlertDialog(title: Text(item), content: const Text('Nenhum documento oficial foi anexado ainda.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Entendi'))]))))]);
}

class _NotificacoesPage extends StatelessWidget {
  const _NotificacoesPage();
  @override Widget build(BuildContext context) => AnimatedBuilder(animation: _store, builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [const Text('Preferências de alertas', style: AppText.sectionTitle), const SizedBox(height: 6), const Text('Preferências locais, sem notificações push ativas.', style: AppText.body), const SizedBox(height: 14), ..._store.preferencias.entries.map((e) => _Panel(child: SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(e.key), value: e.value, onChanged: (v) => _store.alternarPreferencia(e.key, v))))]));
}

class _ConfiguracoesPage extends StatelessWidget {
  const _ConfiguracoesPage();
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [_Menu(icon: Icons.person_outline, title: 'Dados cadastrais', subtitle: 'Editar nome e contato', onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const _SubPage(titulo: 'Meu perfil', child: _PerfilPage())))), _Menu(icon: Icons.notifications_none, title: 'Notificações', subtitle: 'Preferências de alertas', onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const _SubPage(titulo: 'Notificações', child: _NotificacoesPage())))), const _Panel(child: ListTile(leading: Icon(Icons.lock_outline), title: Text('Segurança'), subtitle: Text('Alteração de senha disponível após integração do login.')))]);
}

class _AjudaPage extends StatelessWidget {
  const _AjudaPage();
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [const Text('Perguntas frequentes', style: AppText.sectionTitle), const SizedBox(height: 12), for (final pergunta in <String, String>{'Como faço uma reserva?': 'Abra Reservas, escolha o espaço, a data e os horários. Nesta versão a reserva é demonstrativa.', 'Como autorizo um visitante?': 'Em Mais > Visitantes, selecione Novo visitante e preencha os dados.', 'Como acompanho uma manutenção?': 'Em Mais > Manutenção, abra sua solicitação para ver o status local.', 'Os dados estão sincronizados?': 'Ainda não. Esta versão funciona com dados em memória e não possui backend.'}.entries) _Panel(child: ExpansionTile(title: Text(pergunta.key), children: [Padding(padding: const EdgeInsets.all(12), child: Text(pergunta.value))])), const SizedBox(height: 12), const Text('Suporte e atendimento serão integrados futuramente.', style: AppText.body)]);
}
