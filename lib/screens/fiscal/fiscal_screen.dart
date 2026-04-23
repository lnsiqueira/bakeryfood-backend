// lib/screens/fiscal/fiscal_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/app_state.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../../widgets/shared_widgets.dart';

class FiscalScreen extends StatefulWidget {
  const FiscalScreen({super.key});
  @override
  State<FiscalScreen> createState() => _FiscalScreenState();
}

class _FiscalScreenState extends State<FiscalScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); }
  @override
  void dispose()   { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state  = context.watch<AppState>();
    final cur    = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final mobile = R.isMobile(context);

    final vendasHoje = state.vendas.where((v) {
      final h = DateTime.now();
      return v.codUnidade == state.unidadeAtual?.codUnidade &&
          v.dataVenda.year == h.year && v.dataVenda.month == h.month && v.dataVenda.day == h.day;
    }).toList();

    final totalHoje    = vendasHoje.fold(0.0, (s, v) => s + v.total);
    final totalDinheiro = vendasHoje.where((v) => v.formaPagamento == 'dinheiro').fold(0.0, (s, v) => s + v.total);
    final totalPix      = vendasHoje.where((v) => v.formaPagamento == 'pix').fold(0.0, (s, v) => s + v.total);
    final totalCartao   = vendasHoje.where((v) => v.formaPagamento.startsWith('cartao')).fold(0.0, (s, v) => s + v.total);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Padding(
        padding: R.pagePadding(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Row(children: [
            if (!mobile) ...[
              const Icon(Icons.point_of_sale_rounded, color: AppColors.primary, size: 26),
              const SizedBox(width: 12),
              const Expanded(child: Text('Fiscal / Controle de Vendas',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w700))),
            ] else
              const Expanded(child: SizedBox()),
            ElevatedButton.icon(
              icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
              label: Text(mobile ? 'Venda' : 'Nova Venda'),
              onPressed: () => showDialog(context: context, builder: (_) => _NovaVendaDialog(state: state)),
            ),
          ]),
          SizedBox(height: mobile ? 12 : 20),

          // KPIs
          GridView.count(
            crossAxisCount: R.kpiCols(context),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12, mainAxisSpacing: 12,
            childAspectRatio: R.kpiAspect(context),
            children: [
              KpiCard(label: 'Total Hoje', value: cur.format(totalHoje), icon: Icons.attach_money_rounded, color: AppColors.success, subtitle: '${vendasHoje.length} vendas'),
              KpiCard(label: 'Dinheiro',   value: cur.format(totalDinheiro), icon: Icons.payments_rounded,   color: AppColors.primary),
              KpiCard(label: 'PIX',        value: cur.format(totalPix),      icon: Icons.qr_code_rounded,    color: AppColors.secondary),
              KpiCard(label: 'Cartão',     value: cur.format(totalCartao),   icon: Icons.credit_card_rounded, color: const Color(0xFF9C6FE4)),
            ],
          ),
          SizedBox(height: mobile ? 12 : 20),

          // Tabs
          Container(
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
            child: TabBar(
              controller: _tab,
              indicator: BoxDecoration(color: AppColors.primary.withOpacity(0.15), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.primary.withOpacity(0.4))),
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textMuted,
              dividerColor: Colors.transparent,
              labelStyle: TextStyle(fontSize: mobile ? 12 : 13, fontWeight: FontWeight.w600),
              tabs: const [Tab(text: 'Vendas do Dia'), Tab(text: 'Histórico')],
            ),
          ),
          const SizedBox(height: 14),

          Expanded(child: TabBarView(controller: _tab, children: [
            _VendasList(vendas: vendasHoje, state: state),
            _VendasList(
              vendas: state.vendas.where((v) => v.codUnidade == state.unidadeAtual?.codUnidade).toList()
                ..sort((a, b) => b.dataVenda.compareTo(a.dataVenda)),
              state: state,
            ),
          ])),
        ]),
      ),
    );
  }
}

class _VendasList extends StatelessWidget {
  final List<Venda> vendas;
  final AppState state;
  const _VendasList({required this.vendas, required this.state});

  @override
  Widget build(BuildContext context) {
    final cur    = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final mobile = R.isMobile(context);
    if (vendas.isEmpty) return const EmptyState(icon: Icons.receipt_long_outlined, message: 'Nenhuma venda registrada');

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: vendas.length,
      itemBuilder: (ctx, i) {
        final v = vendas[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
          child: ExpansionTile(
            tilePadding: EdgeInsets.symmetric(horizontal: mobile ? 14 : 18, vertical: 2),
            iconColor: AppColors.textMuted,
            collapsedIconColor: AppColors.textMuted,
            title: Row(children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.receipt_rounded, color: AppColors.success, size: 18)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(v.codVenda, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                Text('${v.formaPagamentoLabel} · ${DateFormat(mobile ? 'dd/MM HH:mm' : 'dd/MM/yyyy HH:mm').format(v.dataVenda)}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ])),
              Text(cur.format(v.total), style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700, fontSize: 15)),
            ]),
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(mobile ? 14 : 18, 0, mobile ? 14 : 18, 14),
                child: Column(children: v.itens.map((item) {
                  final prod = state.produtosVenda.firstWhere(
                    (p) => p.codProdutoVenda == item.codProdutoVenda,
                    orElse: () => ProdutoVenda(codProdutoVenda: '', codEmpresa: '', nome: item.codProdutoVenda, preco: 0, categoria: '', ativo: true),
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(children: [
                      Text('${item.qtde}×', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      const SizedBox(width: 6),
                      Expanded(child: Text(prod.nome, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
                      Text(cur.format(item.subtotal), style: const TextStyle(color: AppColors.textPrimary, fontSize: 12)),
                    ]),
                  );
                }).toList()),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  NOVA VENDA DIALOG — PDV
// ══════════════════════════════════════════════════════════════════

class _NovaVendaDialog extends StatefulWidget {
  final AppState state;
  const _NovaVendaDialog({required this.state});
  @override
  State<_NovaVendaDialog> createState() => _NovaVendaDialogState();
}

class _NovaVendaDialogState extends State<_NovaVendaDialog> {
  String _pagamento = 'dinheiro';
  final List<_CartItem> _carrinho = [];

  @override
  Widget build(BuildContext context) {
    final state  = widget.state;
    final cur    = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final mobile = R.isMobile(context);
    final produtos = state.produtosVenda.where((p) => p.codEmpresa == state.empresaAtual?.codEmpresa && p.ativo).toList();
    final total = _carrinho.fold(0.0, (s, c) => s + c.produto.preco * c.qtde);

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: mobile ? 0 : 40, vertical: mobile ? 0 : 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(mobile ? 0 : 20)),
      child: Container(
        width: R.dialogWidth(context),
        height: R.dialogMaxHeight(context),
        child: Column(children: [
          // Header
          Container(
            padding: EdgeInsets.symmetric(horizontal: mobile ? 16 : 24, vertical: 14),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
            child: Row(children: [
              const Icon(Icons.add_shopping_cart_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              const Expanded(child: Text('Nova Venda', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700))),
              Text(cur.format(total), style: const TextStyle(color: AppColors.primary, fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              IconButton(icon: const Icon(Icons.close, color: AppColors.textMuted), onPressed: () => Navigator.pop(context)),
            ]),
          ),

          // Grid de produtos
          Container(
            height: mobile ? 200 : 220,
            padding: EdgeInsets.all(mobile ? 12 : 16),
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: mobile ? 3 : 4,
                crossAxisSpacing: 8, mainAxisSpacing: 8,
                childAspectRatio: mobile ? 1.1 : 1.3,
              ),
              itemCount: produtos.length,
              itemBuilder: (ctx, i) {
                final p = produtos[i];
                final no = _carrinho.any((c) => c.produto.codProdutoVenda == p.codProdutoVenda);
                return GestureDetector(
                  onTap: () => setState(() {
                    final idx = _carrinho.indexWhere((c) => c.produto.codProdutoVenda == p.codProdutoVenda);
                    if (idx >= 0) _carrinho[idx].qtde++; else _carrinho.add(_CartItem(p, 1));
                  }),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: no ? AppColors.primary.withOpacity(0.15) : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: no ? AppColors.primary.withOpacity(0.5) : AppColors.border),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(p.nome, style: TextStyle(color: no ? AppColors.primary : AppColors.textPrimary, fontSize: 10, fontWeight: FontWeight.w600), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 3),
                      Text(cur.format(p.preco), style: TextStyle(color: no ? AppColors.primary : AppColors.textMuted, fontSize: 10)),
                    ]),
                  ),
                );
              },
            ),
          ),

          const Divider(color: AppColors.border, height: 1),

          // Carrinho
          Expanded(
            child: _carrinho.isEmpty
                ? const Center(child: Text('Toque nos produtos para adicionar', style: TextStyle(color: AppColors.textMuted, fontSize: 12)))
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: mobile ? 14 : 20, vertical: 8),
                    itemCount: _carrinho.length,
                    itemBuilder: (ctx, i) {
                      final c = _carrinho[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(children: [
                          Expanded(child: Text(c.produto.nome, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13))),
                          IconButton(icon: const Icon(Icons.remove_circle_outline, color: AppColors.textMuted, size: 20), padding: EdgeInsets.zero,
                              onPressed: () => setState(() { if (c.qtde > 1) c.qtde--; else _carrinho.removeAt(i); })),
                          Text('${c.qtde}', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
                          IconButton(icon: const Icon(Icons.add_circle_outline, color: AppColors.primary, size: 20), padding: EdgeInsets.zero,
                              onPressed: () => setState(() => c.qtde++)),
                          SizedBox(width: 80, child: Text(cur.format(c.produto.preco * c.qtde),
                              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13), textAlign: TextAlign.right)),
                        ]),
                      );
                    },
                  ),
          ),

          const Divider(color: AppColors.border, height: 1),

          // Footer
          Container(
            padding: EdgeInsets.all(mobile ? 14 : 18),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // Forma pagamento
              DropdownButtonFormField<String>(
                value: _pagamento,
                dropdownColor: AppColors.surfaceElevated,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                decoration: const InputDecoration(labelText: 'Forma de Pagamento', contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
                items: const [
                  DropdownMenuItem(value: 'dinheiro',      child: Text('Dinheiro')),
                  DropdownMenuItem(value: 'pix',           child: Text('PIX')),
                  DropdownMenuItem(value: 'cartao_debito', child: Text('Cartão Débito')),
                  DropdownMenuItem(value: 'cartao_credito',child: Text('Cartão Crédito')),
                ],
                onChanged: (v) => setState(() => _pagamento = v!),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _carrinho.isEmpty ? null : () {
                    state.novaVenda(Venda(
                      codVenda: 'V${const Uuid().v4().substring(0, 6).toUpperCase()}',
                      codEmpresa: state.empresaAtual!.codEmpresa,
                      codUnidade: state.unidadeAtual!.codUnidade,
                      dataVenda: DateTime.now(),
                      formaPagamento: _pagamento,
                      status: 'finalizado',
                      itens: _carrinho.map((c) => ItemVenda(codProdutoVenda: c.produto.codProdutoVenda, qtde: c.qtde, precoUnitario: c.produto.preco)).toList(),
                    ));
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: Text('Finalizar ${cur.format(total)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _CartItem {
  final ProdutoVenda produto;
  int qtde;
  _CartItem(this.produto, this.qtde);
}
