// lib/screens/cadastros/cadastros_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/app_state.dart';
import '../../models/empresa.dart';
import '../../models/estoque.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../../widgets/shared_widgets.dart';

class CadastrosScreen extends StatefulWidget {
  const CadastrosScreen({super.key});
  @override
  State<CadastrosScreen> createState() => _CadastrosScreenState();
}

class _CadastrosScreenState extends State<CadastrosScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  @override
  void initState() { super.initState(); _tab = TabController(length: 5, vsync: this); }
  @override
  void dispose()   { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state  = context.watch<AppState>();
    final mobile = R.isMobile(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Padding(
        padding: R.pagePadding(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!mobile) ...[
            const Row(children: [
              Icon(Icons.settings_rounded, color: AppColors.primary, size: 26),
              SizedBox(width: 12),
              Text('Cadastros', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 20),
          ],
          Container(
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
            child: TabBar(
              controller: _tab,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textMuted,
              labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: mobile ? 11 : 13),
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: const [
                Tab(text: '  Produtos  '),
                Tab(text: '  Categorias  '),
                Tab(text: '  Usuários  '),
                Tab(text: '  Unidades  '),
                Tab(text: '  Empresas  '),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(child: TabBarView(controller: _tab, children: [
            _ProdutosTab(state: state),
            _CategoriasTab(state: state),
            _UsuariosTab(state: state),
            _UnidadesTab(state: state),
            _EmpresasTab(state: state),
          ])),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  PRODUTOS
// ══════════════════════════════════════════════════════════════════

class _ProdutosTab extends StatelessWidget {
  final AppState state;
  const _ProdutosTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final cur     = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final mobile  = R.isMobile(context);
    final produtos = state.produtos.where((p) => p.codEmpresa == state.empresaAtual?.codEmpresa).toList();

    return Column(children: [
      Align(
        alignment: Alignment.centerRight,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Novo Produto'),
          onPressed: () => showDialog(context: context, builder: (_) => _NovoProdutoDialog(state: state)),
        ),
      ),
      const SizedBox(height: 12),
      Expanded(
        child: produtos.isEmpty
            ? const EmptyState(icon: Icons.inventory_2_outlined, message: 'Nenhum produto cadastrado')
            : ListView.builder(
                itemCount: produtos.length,
                padding: const EdgeInsets.only(bottom: 16),
                itemBuilder: (ctx, i) {
                  final p    = produtos[i];
                  final cat  = state.categorias.firstWhere((c) => c.codCategoria == p.codCategoria, orElse: () => Categoria(codCategoria: '', nome: '-'));
                  final forn = state.getFornecedor(p.codFornecedor);
                  final hist = state.getHistoricoPreco(p.codProduto);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: EdgeInsets.all(mobile ? 12 : 14),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: mobile
                        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Expanded(child: Text(p.nome, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13))),
                              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                                child: Text(p.unidade, style: const TextStyle(color: AppColors.secondary, fontSize: 11, fontWeight: FontWeight.w700))),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => showDialog(context: context, builder: (_) => _NovoProdutoDialog(state: state, produto: p)),
                                child: const Icon(Icons.edit_outlined, color: AppColors.textMuted, size: 18)),
                            ]),
                            const SizedBox(height: 4),
                            Text(cat.nome, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                            const SizedBox(height: 4),
                            Row(children: [
                              Expanded(child: Text(forn?.nome ?? '-', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11), overflow: TextOverflow.ellipsis)),
                              if (p.ultimoValorCompra != null) ...[
                                Text(cur.format(p.ultimoValorCompra), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                                if (hist.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () => _showHistorico(context, state, p.codProduto, p.nome),
                                    child: Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(5)),
                                        child: const Icon(Icons.history_rounded, color: AppColors.primary, size: 13))),
                                ],
                              ],
                            ]),
                          ])
                        : Row(children: [
                            _Cell(p.codProduto, muted: true, flex: 1),
                            _Cell(p.nome, flex: 2),
                            Expanded(flex: 1, child: Row(children: [
                              Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.12), borderRadius: BorderRadius.circular(5)),
                                  child: Text(p.unidade, style: const TextStyle(color: AppColors.secondary, fontSize: 11, fontWeight: FontWeight.w600))),
                            ])),
                            _Cell(cat.nome, secondary: true, flex: 1),
                            _Cell(forn?.nome ?? '-', secondary: true, flex: 2),
                            Expanded(flex: 1, child: Row(children: [
                              if (p.ultimoValorCompra != null)
                                Text(cur.format(p.ultimoValorCompra), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500, fontSize: 13)),
                              if (hist.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () => _showHistorico(context, state, p.codProduto, p.nome),
                                  child: Tooltip(message: 'Histórico de preços', child: Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(5)),
                                      child: const Icon(Icons.history_rounded, color: AppColors.primary, size: 13)))),
                              ],
                            ])),
                            IconButton(icon: const Icon(Icons.edit_outlined, color: AppColors.textMuted, size: 16), padding: EdgeInsets.zero, onPressed: () => showDialog(context: context, builder: (_) => _NovoProdutoDialog(state: state, produto: p))),
                          ]),
                  );
                },
              ),
      ),
    ]);
  }

  void _showHistorico(BuildContext context, AppState state, String codProduto, String nome) {
    final cur = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final hist = state.getHistoricoPreco(codProduto);
    final mobile = R.isMobile(context);
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.surface,
        insetPadding: EdgeInsets.symmetric(horizontal: mobile ? 12 : 60, vertical: 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: R.dialogWidth(context),
          padding: EdgeInsets.all(mobile ? 18 : 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              const Icon(Icons.history_rounded, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text('Histórico de Preços — $nome', style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700))),
              IconButton(icon: const Icon(Icons.close, color: AppColors.textMuted, size: 20), onPressed: () => Navigator.pop(context)),
            ]),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(color: AppColors.surfaceElevated, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Column(children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                  child: const Row(children: [
                    Expanded(flex: 2, child: Text('Data/Hora', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600))),
                    Expanded(flex: 2, child: Text('Fornecedor', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600))),
                    Text('Preço', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
                  ])),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 260),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: hist.length,
                    itemBuilder: (ctx, i) {
                      final h = hist[i];
                      final forn = state.getFornecedor(h.codFornecedor);
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border, width: i == hist.length - 1 ? 0 : 1))),
                        child: Row(children: [
                          Expanded(flex: 2, child: Text(DateFormat('dd/MM/yy HH:mm').format(h.dataCompra), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
                          Expanded(flex: 2, child: Text(forn?.nome ?? h.codFornecedor, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12), overflow: TextOverflow.ellipsis)),
                          Text(cur.format(h.preco), style: TextStyle(color: i == 0 ? AppColors.primary : AppColors.textSecondary, fontWeight: i == 0 ? FontWeight.w700 : FontWeight.normal, fontSize: 13)),
                        ]),
                      );
                    },
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  CATEGORIAS
// ══════════════════════════════════════════════════════════════════

class _CategoriasTab extends StatelessWidget {
  final AppState state;
  const _CategoriasTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final cats = state.categorias;
    return Column(children: [
      Align(
        alignment: Alignment.centerRight,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Nova Categoria'),
          onPressed: () => _show(context),
        ),
      ),
      const SizedBox(height: 12),
      Expanded(
        child: cats.isEmpty
            ? const EmptyState(icon: Icons.category_outlined, message: 'Nenhuma categoria')
            : ListView.builder(
                itemCount: cats.length,
                padding: const EdgeInsets.only(bottom: 16),
                itemBuilder: (ctx, i) {
                  final c = cats[i];
                  final qtde = state.produtos.where((p) => p.codCategoria == c.codCategoria).length;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: Row(children: [
                      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.category_rounded, color: AppColors.primary, size: 18)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.nome, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                        Text(c.codCategoria, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                      ])),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: Text('$qtde itens', style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w600))),
                    ]),
                  );
                },
              ),
      ),
    ]);
  }

  void _show(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.surface,
        insetPadding: EdgeInsets.symmetric(horizontal: R.isMobile(context) ? 16 : 80, vertical: 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Nova Categoria', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextField(controller: ctrl, autofocus: true, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(labelText: 'Nome da Categoria')),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: AppColors.textMuted))),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () { if (ctrl.text.trim().isNotEmpty) { context.read<AppState>().adicionarCategoria(ctrl.text.trim()); Navigator.pop(context); } },
                child: const Text('Salvar'),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  NOVO PRODUTO DIALOG
// ══════════════════════════════════════════════════════════════════

class _NovoProdutoDialog extends StatefulWidget {
  final AppState state;
  final Produto? produto;
  const _NovoProdutoDialog({required this.state, this.produto});
  @override
  State<_NovoProdutoDialog> createState() => _NovoProdutoDialogState();
}

class _NovoProdutoDialogState extends State<_NovoProdutoDialog> {
  final _nomeCtrl   = TextEditingController();
  final _barrasCtrl = TextEditingController();
  String? _codCat, _codForn;
  String _unidade = 'kg';

  @override
  void initState() {
    super.initState();
    if (widget.produto != null) {
      final p = widget.produto!;
      _nomeCtrl.text   = p.nome;
      _barrasCtrl.text = p.codigoBarras ?? '';
      _codCat  = p.codCategoria;
      _unidade = p.unidade;
      _codForn = p.codFornecedor;
    }
  }
  @override
  void dispose() { _nomeCtrl.dispose(); _barrasCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state  = widget.state;
    final mobile = R.isMobile(context);
    final cats   = state.categorias;
    final forn   = state.fornecedores.where((f) => f.codEmpresa == state.empresaAtual?.codEmpresa).toList();
    final isEdit = widget.produto != null;

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: mobile ? 10 : 60, vertical: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: R.dialogWidth(context),
        constraints: BoxConstraints(maxHeight: R.dialogMaxHeight(context)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: EdgeInsets.all(mobile ? 18 : 24),
            child: Row(children: [
              Expanded(child: Text(isEdit ? 'Editar Produto' : 'Novo Produto', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700))),
              IconButton(icon: const Icon(Icons.close, color: AppColors.textMuted), onPressed: () => Navigator.pop(context)),
            ]),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(mobile ? 18 : 24, 0, mobile ? 18 : 24, mobile ? 18 : 24),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextField(controller: _nomeCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(labelText: 'Nome do Produto')),
                const SizedBox(height: 12),
                if (mobile)
                  Column(children: [
                    DropdownButtonFormField<String>(
                      value: tiposUnidade.contains(_unidade) ? _unidade : tiposUnidade.first,
                      dropdownColor: AppColors.surfaceElevated, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Tipo / Unidade'),
                      items: tiposUnidade.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                      onChanged: (v) => setState(() => _unidade = v!),
                    ),
                    const SizedBox(height: 10),
                    TextField(controller: _barrasCtrl, style: const TextStyle(color: AppColors.textPrimary),
                        decoration: const InputDecoration(labelText: 'Código de Barras', prefixIcon: Icon(Icons.barcode_reader, color: AppColors.textMuted, size: 18))),
                  ])
                else
                  Row(children: [
                    Expanded(child: DropdownButtonFormField<String>(
                      value: tiposUnidade.contains(_unidade) ? _unidade : tiposUnidade.first,
                      dropdownColor: AppColors.surfaceElevated, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Tipo / Unidade'),
                      items: tiposUnidade.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                      onChanged: (v) => setState(() => _unidade = v!),
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: TextField(controller: _barrasCtrl, style: const TextStyle(color: AppColors.textPrimary),
                        decoration: const InputDecoration(labelText: 'Código de Barras', prefixIcon: Icon(Icons.barcode_reader, color: AppColors.textMuted, size: 18)))),
                  ]),
                const SizedBox(height: 12),
                if (mobile)
                  Column(children: [
                    DropdownButtonFormField<String>(value: _codCat, dropdownColor: AppColors.surfaceElevated, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                        decoration: const InputDecoration(labelText: 'Categoria'),
                        items: cats.map((c) => DropdownMenuItem(value: c.codCategoria, child: Text(c.nome))).toList(),
                        onChanged: (v) => setState(() => _codCat = v)),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(value: _codForn, dropdownColor: AppColors.surfaceElevated, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                        decoration: const InputDecoration(labelText: 'Fornecedor Preferencial', prefixIcon: Icon(Icons.star_rounded, color: AppColors.primary, size: 18)),
                        items: forn.map((f) => DropdownMenuItem(value: f.codFornecedor, child: Text(f.nome))).toList(),
                        onChanged: (v) => setState(() => _codForn = v)),
                  ])
                else
                  Row(children: [
                    Expanded(child: DropdownButtonFormField<String>(value: _codCat, dropdownColor: AppColors.surfaceElevated, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                        decoration: const InputDecoration(labelText: 'Categoria'),
                        items: cats.map((c) => DropdownMenuItem(value: c.codCategoria, child: Text(c.nome))).toList(),
                        onChanged: (v) => setState(() => _codCat = v))),
                    const SizedBox(width: 12),
                    Expanded(child: DropdownButtonFormField<String>(value: _codForn, dropdownColor: AppColors.surfaceElevated, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                        decoration: const InputDecoration(labelText: 'Fornecedor Preferencial', prefixIcon: Icon(Icons.star_rounded, color: AppColors.primary, size: 18)),
                        items: forn.map((f) => DropdownMenuItem(value: f.codFornecedor, child: Text(f.nome))).toList(),
                        onChanged: (v) => setState(() => _codForn = v))),
                  ]),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (_nomeCtrl.text.isEmpty || _codCat == null || _codForn == null) ? null : () {
                      if (!isEdit) {
                        state.adicionarProduto(Produto(
                          codProduto: 'P${const Uuid().v4().substring(0, 6).toUpperCase()}',
                          codEmpresa: state.empresaAtual!.codEmpresa,
                          nome: _nomeCtrl.text.trim(),
                          unidade: _unidade,
                          codCategoria: _codCat!,
                          codFornecedor: _codForn!,
                          codigoBarras: _barrasCtrl.text.isNotEmpty ? _barrasCtrl.text.trim() : null,
                        ));
                      }
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: Text(isEdit ? 'Salvar' : 'Cadastrar'),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  USUÁRIOS / UNIDADES / EMPRESAS — cards simples
// ══════════════════════════════════════════════════════════════════

class _UsuariosTab extends StatelessWidget {
  final AppState state;
  const _UsuariosTab({required this.state});
  @override
  Widget build(BuildContext context) {
    final usuarios = state.usuarios.where((u) => u.codEmpresa == state.empresaAtual?.codEmpresa).toList();
    return _CardList(items: usuarios.map((u) {
      final unidade = state.unidades.firstWhere((un) => un.codUnidade == u.codUnidade, orElse: () => Unidade(codUnidade: '', codEmpresa: '', nome: '-', endereco: ''));
      return _CardItem(title: u.nome, subtitle: '${u.perfilLabel} · ${unidade.nome}', code: u.codUsuario, avatarLetter: u.nome.substring(0, 1));
    }).toList());
  }
}

class _UnidadesTab extends StatelessWidget {
  final AppState state;
  const _UnidadesTab({required this.state});
  @override
  Widget build(BuildContext context) {
    final unidades = state.unidades.where((u) => u.codEmpresa == state.empresaAtual?.codEmpresa).toList();
    return _CardList(items: unidades.map((u) => _CardItem(title: u.nome, subtitle: u.endereco, code: u.codUnidade)).toList());
  }
}

class _EmpresasTab extends StatelessWidget {
  final AppState state;
  const _EmpresasTab({required this.state});
  @override
  Widget build(BuildContext context) {
    return _CardList(items: state.empresas.map((e) => _CardItem(title: e.nome, subtitle: e.cnpj, code: e.codEmpresa)).toList());
  }
}

class _CardItem {
  final String title, subtitle, code;
  final String? avatarLetter;
  _CardItem({required this.title, required this.subtitle, required this.code, this.avatarLetter});
}

class _CardList extends StatelessWidget {
  final List<_CardItem> items;
  const _CardList({required this.items});
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const EmptyState(icon: Icons.table_rows_outlined, message: 'Nenhum registro');
    return ListView.builder(
      itemCount: items.length,
      padding: const EdgeInsets.only(bottom: 16),
      itemBuilder: (ctx, i) {
        final it = items[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
          child: Row(children: [
            if (it.avatarLetter != null) ...[
              CircleAvatar(radius: 18, backgroundColor: AppColors.primary.withOpacity(0.15),
                  child: Text(it.avatarLetter!, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700))),
              const SizedBox(width: 12),
            ] else ...[
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.business_rounded, color: AppColors.primary, size: 18)),
              const SizedBox(width: 12),
            ],
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(it.title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
              Text(it.subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11), overflow: TextOverflow.ellipsis),
            ])),
            Text(it.code, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ]),
        );
      },
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _Cell extends StatelessWidget {
  final String text;
  final int flex;
  final bool muted, secondary;
  const _Cell(this.text, {this.flex = 1, this.muted = false, this.secondary = false});
  @override
  Widget build(BuildContext context) => Expanded(flex: flex, child: Text(text, overflow: TextOverflow.ellipsis,
      style: TextStyle(color: muted ? AppColors.textMuted : secondary ? AppColors.textSecondary : AppColors.textPrimary, fontSize: 13, fontWeight: muted || secondary ? FontWeight.normal : FontWeight.w500)));
}
