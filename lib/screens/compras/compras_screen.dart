// lib/screens/compras/compras_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/app_state.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../../widgets/shared_widgets.dart';

class ComprasScreen extends StatefulWidget {
  const ComprasScreen({super.key});
  @override
  State<ComprasScreen> createState() => _ComprasScreenState();
}

class _ComprasScreenState extends State<ComprasScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); }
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
          // Header
          if (!mobile)
            Row(children: [
              const Icon(Icons.shopping_cart_rounded, color: AppColors.primary, size: 26),
              const SizedBox(width: 12),
              const Text('Gestão de Compras',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
              const Spacer(),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Novo Pedido'),
                onPressed: () => _novoPedido(context, state),
              ),
            ])
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Novo Pedido de Compra'),
                onPressed: () => _novoPedido(context, state),
              ),
            ),
          const SizedBox(height: 16),
          // Tabs
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: TabBar(
              controller: _tab,
              indicator: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withOpacity(0.4)),
              ),
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textMuted,
              dividerColor: Colors.transparent,
              labelStyle: TextStyle(fontSize: mobile ? 12 : 13, fontWeight: FontWeight.w600),
              tabs: const [Tab(text: 'Pedidos'), Tab(text: 'Fornecedores')],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(child: TabBarView(controller: _tab, children: [
            _PedidosTab(state: state),
            _FornecedoresTab(state: state),
          ])),
        ]),
      ),
    );
  }

  void _novoPedido(BuildContext context, AppState state) =>
      showDialog(context: context, builder: (_) => _NovoPedidoDialog(state: state));
}

// ══════════════════════════════════════════════════════════════════
//  PEDIDOS TAB
// ══════════════════════════════════════════════════════════════════

class _PedidosTab extends StatefulWidget {
  final AppState state;
  const _PedidosTab({required this.state});
  @override
  State<_PedidosTab> createState() => _PedidosTabState();
}

class _PedidosTabState extends State<_PedidosTab> {
  PedidoCompra? _selected;

  @override
  Widget build(BuildContext context) {
    final state  = widget.state;
    final mobile = R.isMobile(context);
    final cur    = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final pedidos = state.pedidosCompra
        .where((p) => p.codUnidade == state.unidadeAtual?.codUnidade)
        .toList()..sort((a, b) => b.dataPedido.compareTo(a.dataPedido));

    // Mobile com detalhe aberto → tela cheia
    if (mobile && _selected != null) {
      return Column(children: [
        GestureDetector(
          onTap: () => setState(() => _selected = null),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(children: [
              Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary, size: 18),
              SizedBox(width: 8),
              Text('Voltar aos pedidos', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(child: _PedidoDetalhe(
          key: ValueKey(_selected!.codPedido),
          pedido: _selected!,
          state: state,
          onUpdate: () => setState(() {}),
        )),
      ]);
    }

    if (pedidos.isEmpty) return const EmptyState(icon: Icons.shopping_cart_outlined, message: 'Nenhum pedido cadastrado');

    // Lista de cards (mobile) ou layout 2 colunas (desktop)
    if (mobile) {
      return ListView.builder(
        itemCount: pedidos.length,
        padding: const EdgeInsets.only(bottom: 16),
        itemBuilder: (ctx, i) {
          final p = pedidos[i];
          final forn = state.getFornecedor(p.codFornecedor);
          final late = p.status == 'enviado' && p.dataPrevisao.isBefore(DateTime.now());
          return GestureDetector(
            onTap: () => setState(() => _selected = p),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: late ? AppColors.danger.withOpacity(0.4) : AppColors.border),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(p.codPedido, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14))),
                  StatusBadge(label: p.statusLabel, color: statusCompraColor(p.status)),
                  if (late) ...[const SizedBox(width: 6), const StatusBadge(label: 'Atrasado', color: AppColors.danger)],
                  const SizedBox(width: 6),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
                ]),
                const SizedBox(height: 4),
                Text(forn?.nome ?? p.codFornecedor, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('Por ${state.getNomeUsuario(p.codUsuario)} · ${DateFormat('dd/MM/yy HH:mm').format(p.dataPedido)}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                const SizedBox(height: 6),
                Row(children: [
                  Icon(late ? Icons.warning_rounded : Icons.calendar_today_rounded,
                      color: late ? AppColors.danger : AppColors.textMuted, size: 12),
                  const SizedBox(width: 4),
                  Text('Prev. ${DateFormat('dd/MM/yyyy').format(p.dataPrevisao)}',
                      style: TextStyle(color: late ? AppColors.danger : AppColors.textMuted, fontSize: 11)),
                  const Spacer(),
                  Text(cur.format(p.valorTotal), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 14)),
                ]),
              ]),
            ),
          );
        },
      );
    }

    // Desktop — 2 colunas
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        width: 340,
        child: Container(
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
          child: ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: pedidos.length,
            itemBuilder: (ctx, i) {
              final p = pedidos[i];
              final forn = state.getFornecedor(p.codFornecedor);
              final late = p.status == 'enviado' && p.dataPrevisao.isBefore(DateTime.now());
              final sel  = _selected?.codPedido == p.codPedido;
              return GestureDetector(
                onTap: () => setState(() => _selected = p),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.primary.withOpacity(0.1) : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: sel ? AppColors.primary.withOpacity(0.4) : late ? AppColors.danger.withOpacity(0.3) : AppColors.border),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(p.codPedido, style: TextStyle(color: sel ? AppColors.primary : AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                      StatusBadge(label: p.statusLabel, color: statusCompraColor(p.status)),
                    ]),
                    const SizedBox(height: 4),
                    Text(forn?.nome ?? p.codFornecedor, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12), overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('Por ${state.getNomeUsuario(p.codUsuario)} · ${DateFormat('dd/MM/yy HH:mm').format(p.dataPedido)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                    const SizedBox(height: 6),
                    Row(children: [
                      Icon(late ? Icons.warning_rounded : Icons.calendar_today_rounded, color: late ? AppColors.danger : AppColors.textMuted, size: 12),
                      const SizedBox(width: 4),
                      Text('Prev. ${DateFormat('dd/MM').format(p.dataPrevisao)}', style: TextStyle(color: late ? AppColors.danger : AppColors.textMuted, fontSize: 11)),
                      const Spacer(),
                      Text(cur.format(p.valorTotal), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
                    ]),
                  ]),
                ),
              );
            },
          ),
        ),
      ),
      const SizedBox(width: 20),
      Expanded(
        child: _selected == null
            ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.receipt_long_rounded, color: AppColors.textMuted, size: 48),
                SizedBox(height: 12),
                Text('Selecione um pedido', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
              ]))
            : _PedidoDetalhe(key: ValueKey(_selected!.codPedido), pedido: _selected!, state: state, onUpdate: () => setState(() {})),
      ),
    ]);
  }
}

// ─── Detalhe do pedido ────────────────────────────────────────────────────────

class _PedidoDetalhe extends StatelessWidget {
  final PedidoCompra pedido;
  final AppState state;
  final VoidCallback onUpdate;
  const _PedidoDetalhe({super.key, required this.pedido, required this.state, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    final cur    = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final forn   = state.getFornecedor(pedido.codFornecedor);
    final late   = pedido.status == 'enviado' && pedido.dataPrevisao.isBefore(DateTime.now());
    final mobile = R.isMobile(context);

    return Container(
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Container(
          padding: EdgeInsets.all(mobile ? 14 : 20),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(pedido.codPedido, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700))),
              StatusBadge(label: pedido.statusLabel, color: statusCompraColor(pedido.status)),
              if (late) ...[const SizedBox(width: 6), const StatusBadge(label: 'Atrasado', color: AppColors.danger)],
            ]),
            const SizedBox(height: 4),
            Text(forn?.nome ?? pedido.codFornecedor, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 2),
            Text('Criado por ${state.getNomeUsuario(pedido.codUsuario)} em ${DateFormat('dd/MM/yyyy HH:mm').format(pedido.dataPedido)}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            Text('Previsão: ${DateFormat('dd/MM/yyyy').format(pedido.dataPrevisao)}',
                style: TextStyle(color: late ? AppColors.danger : AppColors.textMuted, fontSize: 11)),
            const SizedBox(height: 8),
            Text(cur.format(pedido.valorTotal), style: const TextStyle(color: AppColors.primary, fontSize: 20, fontWeight: FontWeight.w700)),
          ]),
        ),

        // Recebimento info
        if (pedido.status == 'recebido' && pedido.dataRecebimento != null)
          Container(
            margin: EdgeInsets.all(mobile ? 12 : 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.success.withOpacity(0.25)),
            ),
            child: Row(children: [
              const Icon(Icons.verified_rounded, color: AppColors.success, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Recebido por ${state.getNomeUsuario(pedido.codUsuarioRecebimento ?? '')} em ${DateFormat('dd/MM/yyyy HH:mm').format(pedido.dataRecebimento!)}',
                    style: const TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.w600)),
                if (pedido.observacaoRecebimento?.isNotEmpty == true)
                  Text(pedido.observacaoRecebimento!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ])),
            ]),
          ),

        // Itens
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(mobile ? 12 : 16),
            itemCount: pedido.itens.length,
            itemBuilder: (ctx, i) {
              final item = pedido.itens[i];
              final prod = state.getProduto(item.codProduto);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: item.qtdeRecebida > 0 ? AppColors.success.withOpacity(0.3) : AppColors.border),
                ),
                child: Row(children: [
                  const Icon(Icons.inventory_rounded, color: AppColors.primary, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(prod?.nome ?? item.codProduto, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 13)),
                    Text('${item.qtde} ${prod?.unidade ?? ''} × ${cur.format(item.precoUnitario)}',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                    if (item.qtdeRecebida > 0)
                      Text('Recebido: ${item.qtdeRecebida}', style: const TextStyle(color: AppColors.success, fontSize: 11)),
                  ])),
                  Text(cur.format(item.total), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
                ]),
              );
            },
          ),
        ),

        // Footer
        Container(
          padding: EdgeInsets.all(mobile ? 12 : 16),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
          child: SizedBox(
            width: double.infinity,
            child: pedido.status == 'enviado'
                ? ElevatedButton.icon(
                    icon: const Icon(Icons.local_shipping_rounded, size: 18),
                    label: const Text('Registrar Recebimento'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: () => showDialog(
                      context: context,
                      builder: (_) => _RecebimentoDialog(pedido: pedido, state: state, onConfirm: onUpdate),
                    ),
                  )
                : Text(
                    'Total: ${cur.format(pedido.valorTotal)}',
                    style: const TextStyle(color: AppColors.primary, fontSize: 18, fontWeight: FontWeight.w700),
                    textAlign: TextAlign.right,
                  ),
          ),
        ),
      ]),
    );
  }
}

// ─── Dialog Recebimento ───────────────────────────────────────────────────────

class _RecebimentoDialog extends StatefulWidget {
  final PedidoCompra pedido;
  final AppState state;
  final VoidCallback onConfirm;
  const _RecebimentoDialog({required this.pedido, required this.state, required this.onConfirm});
  @override
  State<_RecebimentoDialog> createState() => _RecebimentoDialogState();
}

class _RecebimentoDialogState extends State<_RecebimentoDialog> {
  final _obsCtrl = TextEditingController();
  bool _darEntrada = true;
  late final Map<String, TextEditingController> _qtdeCtrls;

  @override
  void initState() {
    super.initState();
    _qtdeCtrls = {for (final item in widget.pedido.itens) item.codProduto: TextEditingController(text: item.qtde.toString())};
  }
  @override
  void dispose() { _obsCtrl.dispose(); for (final c in _qtdeCtrls.values) c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cur    = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final mobile = R.isMobile(context);
    final forn   = widget.state.getFornecedor(widget.pedido.codFornecedor);

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: mobile ? 8 : 40, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: R.dialogWidth(context),
        constraints: BoxConstraints(maxHeight: R.dialogMaxHeight(context)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Header
          Padding(
            padding: EdgeInsets.fromLTRB(mobile ? 18 : 24, mobile ? 18 : 24, mobile ? 18 : 24, 0),
            child: Row(children: [
              const Icon(Icons.local_shipping_rounded, color: AppColors.success, size: 22),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Registrar Recebimento', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
                Text('${widget.pedido.codPedido} · ${forn?.nome ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ])),
              IconButton(icon: const Icon(Icons.close, color: AppColors.textMuted), onPressed: () => Navigator.pop(context)),
            ]),
          ),
          // Corpo scrollável
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(mobile ? 16 : 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Itens com qtde
                Container(
                  decoration: BoxDecoration(color: AppColors.surfaceElevated, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                  child: Column(children: widget.pedido.itens.map((item) {
                    final prod = widget.state.getProduto(item.codProduto);
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(prod?.nome ?? item.codProduto, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                          Text('Pedido: ${item.qtde} ${prod?.unidade ?? ''} · ${cur.format(item.precoUnitario)}',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                        ])),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 90,
                          child: TextField(
                            controller: _qtdeCtrls[item.codProduto],
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              labelText: 'Recebido',
                              labelStyle: const TextStyle(fontSize: 10),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              suffix: Text(prod?.unidade ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                            ),
                          ),
                        ),
                      ]),
                    );
                  }).toList()),
                ),
                const SizedBox(height: 14),
                // Opção entrada estoque
                GestureDetector(
                  onTap: () => setState(() => _darEntrada = !_darEntrada),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _darEntrada ? AppColors.success.withOpacity(0.08) : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _darEntrada ? AppColors.success.withOpacity(0.4) : AppColors.border),
                    ),
                    child: Row(children: [
                      Icon(_darEntrada ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                          color: _darEntrada ? AppColors.success : AppColors.textMuted, size: 22),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Dar entrada no estoque', style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                        const Text('Atualiza estoque e custo médio automaticamente.',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                      ])),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _obsCtrl,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(labelText: 'Observação (opcional)'),
                ),
              ]),
            ),
          ),
          // Footer
          Container(
            padding: EdgeInsets.all(mobile ? 14 : 18),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: const Text('Confirmar Recebimento'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () {
                  widget.state.receberPedido(
                    codPedido: widget.pedido.codPedido,
                    qtdesRecebidas: {for (final item in widget.pedido.itens) item.codProduto: double.tryParse(_qtdeCtrls[item.codProduto]?.text ?? '') ?? item.qtde},
                    darEntradaEstoque: _darEntrada,
                    observacao: _obsCtrl.text.isNotEmpty ? _obsCtrl.text : null,
                  );
                  widget.onConfirm();
                  Navigator.pop(context);
                },
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  FORNECEDORES TAB
// ══════════════════════════════════════════════════════════════════

class _FornecedoresTab extends StatelessWidget {
  final AppState state;
  const _FornecedoresTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final fornecedores = state.fornecedores.where((f) => f.codEmpresa == state.empresaAtual?.codEmpresa).toList();
    if (fornecedores.isEmpty) return const EmptyState(icon: Icons.people_outline_rounded, message: 'Nenhum fornecedor');
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: fornecedores.length,
      itemBuilder: (ctx, i) {
        final f = fornecedores[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
          child: Row(children: [
            Container(width: 42, height: 42,
              decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.local_shipping_rounded, color: AppColors.secondary, size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.nome, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
              Text(f.cnpj, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(f.contato, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11), overflow: TextOverflow.ellipsis),
              Text(f.telefone, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ]),
          ]),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  NOVO PEDIDO DIALOG
// ══════════════════════════════════════════════════════════════════

class _NovoPedidoDialog extends StatefulWidget {
  final AppState state;
  const _NovoPedidoDialog({required this.state});
  @override
  State<_NovoPedidoDialog> createState() => _NovoPedidoDialogState();
}

class _NovoPedidoDialogState extends State<_NovoPedidoDialog> {
  String? _fornecedor;
  DateTime _previsao = DateTime.now().add(const Duration(days: 3));
  final List<_IT> _itens = [];
  String? _prodSel;
  final _qtdeCtrl  = TextEditingController();
  final _precoCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final state  = widget.state;
    final cur    = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final mobile = R.isMobile(context);
    final fornecedores = state.fornecedores.where((f) => f.codEmpresa == state.empresaAtual?.codEmpresa).toList();
    final produtos     = state.produtos.where((p) => p.codEmpresa == state.empresaAtual?.codEmpresa).toList();

    void onProdSel(String? cod) {
      setState(() => _prodSel = cod);
      if (cod != null) {
        final p = state.getProduto(cod);
        if (p?.ultimoValorCompra != null) _precoCtrl.text = p!.ultimoValorCompra!.toStringAsFixed(2);
      }
    }

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: mobile ? 8 : 40, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: R.dialogWidth(context),
        constraints: BoxConstraints(maxHeight: R.dialogMaxHeight(context)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: EdgeInsets.fromLTRB(mobile ? 18 : 24, mobile ? 18 : 24, mobile ? 18 : 24, 0),
            child: Row(children: [
              const Expanded(child: Text('Novo Pedido de Compra', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700))),
              IconButton(icon: const Icon(Icons.close, color: AppColors.textMuted), onPressed: () => Navigator.pop(context)),
            ]),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(mobile ? 16 : 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Fornecedor + data
                if (mobile)
                  Column(children: [
                    DropdownButtonFormField<String>(
                      value: _fornecedor, dropdownColor: AppColors.surfaceElevated,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Fornecedor'),
                      items: fornecedores.map((f) => DropdownMenuItem(value: f.codFornecedor, child: Text(f.nome))).toList(),
                      onChanged: (v) => setState(() => _fornecedor = v),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () async {
                        final d = await showDatePicker(context: context, initialDate: _previsao, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 90)));
                        if (d != null) setState(() => _previsao = d);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Previsão de Entrega', prefixIcon: Icon(Icons.calendar_today_rounded, color: AppColors.textMuted, size: 18)),
                        child: Text(DateFormat('dd/MM/yyyy').format(_previsao), style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                      ),
                    ),
                  ])
                else
                  Row(children: [
                    Expanded(child: DropdownButtonFormField<String>(
                      value: _fornecedor, dropdownColor: AppColors.surfaceElevated,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Fornecedor'),
                      items: fornecedores.map((f) => DropdownMenuItem(value: f.codFornecedor, child: Text(f.nome))).toList(),
                      onChanged: (v) => setState(() => _fornecedor = v),
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: InkWell(
                      onTap: () async {
                        final d = await showDatePicker(context: context, initialDate: _previsao, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 90)));
                        if (d != null) setState(() => _previsao = d);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Previsão', prefixIcon: Icon(Icons.calendar_today_rounded, color: AppColors.textMuted, size: 18)),
                        child: Text(DateFormat('dd/MM/yyyy').format(_previsao), style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                      ),
                    )),
                  ]),
                const SizedBox(height: 14),
                // Adicionar item
                if (mobile)
                  Column(children: [
                    DropdownButtonFormField<String>(
                      value: _prodSel, dropdownColor: AppColors.surfaceElevated,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Produto'),
                      items: produtos.map((p) => DropdownMenuItem(value: p.codProduto, child: Text(p.nome, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: onProdSel,
                    ),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(child: TextField(controller: _qtdeCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
                          style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(labelText: 'Qtde'))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: _precoCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
                          style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(labelText: 'Preço Unit.', prefixText: 'R\$ ', prefixStyle: TextStyle(color: AppColors.textMuted, fontSize: 12)))),
                      const SizedBox(width: 8),
                      ElevatedButton(onPressed: _addItem, style: ElevatedButton.styleFrom(minimumSize: const Size(44, 48), padding: EdgeInsets.zero), child: const Icon(Icons.add, size: 18)),
                    ]),
                  ])
                else
                  Row(children: [
                    Expanded(flex: 3, child: DropdownButtonFormField<String>(
                      value: _prodSel, dropdownColor: AppColors.surfaceElevated,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Produto'),
                      items: produtos.map((p) => DropdownMenuItem(value: p.codProduto, child: Text(p.nome))).toList(),
                      onChanged: onProdSel,
                    )),
                    const SizedBox(width: 8),
                    SizedBox(width: 80, child: TextField(controller: _qtdeCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))], style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(labelText: 'Qtde'))),
                    const SizedBox(width: 8),
                    SizedBox(width: 100, child: TextField(controller: _precoCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))], style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(labelText: 'Preço', prefixText: 'R\$ ', prefixStyle: TextStyle(color: AppColors.textMuted, fontSize: 12)))),
                    const SizedBox(width: 8),
                    ElevatedButton(onPressed: _addItem, child: const Icon(Icons.add, size: 18)),
                  ]),
                if (_itens.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(color: AppColors.surfaceElevated, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: Column(children: _itens.map((it) {
                      final prod = state.getProduto(it.codProduto);
                      return ListTile(dense: true,
                        title: Text(prod?.nome ?? it.codProduto, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                        subtitle: Text('${it.qtde} ${prod?.unidade ?? ''} × ${cur.format(it.preco)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(cur.format(it.qtde * it.preco), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                          IconButton(icon: const Icon(Icons.close, color: AppColors.danger, size: 16), onPressed: () => setState(() => _itens.remove(it))),
                        ]),
                      );
                    }).toList()),
                  ),
                  const SizedBox(height: 8),
                  Text('Total: ${cur.format(_itens.fold(0.0, (s, i) => s + i.qtde * i.preco))}',
                      style: const TextStyle(color: AppColors.primary, fontSize: 15, fontWeight: FontWeight.w700)),
                ],
              ]),
            ),
          ),
          Container(
            padding: EdgeInsets.all(mobile ? 14 : 18),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_fornecedor == null || _itens.isEmpty) ? null : () {
                  state.novoPedidoCompra(PedidoCompra(
                    codPedido: 'PC${const Uuid().v4().substring(0, 6).toUpperCase()}',
                    codEmpresa: state.empresaAtual!.codEmpresa,
                    codUnidade: state.unidadeAtual!.codUnidade,
                    codFornecedor: _fornecedor!,
                    codUsuario: state.usuarioLogado!.codUsuario,
                    dataPedido: DateTime.now(),
                    dataPrevisao: _previsao,
                    status: 'enviado',
                    itens: _itens.map((it) => ItemPedidoCompra(codProduto: it.codProduto, qtde: it.qtde, precoUnitario: it.preco)).toList(),
                  ));
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                child: const Text('Criar Pedido'),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  void _addItem() {
    if (_prodSel != null && _qtdeCtrl.text.isNotEmpty && _precoCtrl.text.isNotEmpty) {
      setState(() {
        final it = _IT(_prodSel!, double.tryParse(_qtdeCtrl.text) ?? 0, double.tryParse(_precoCtrl.text) ?? 0);
        final idx = _itens.indexWhere((i) => i.codProduto == _prodSel);
        if (idx >= 0) _itens[idx] = it; else _itens.add(it);
        _qtdeCtrl.clear(); _precoCtrl.clear(); _prodSel = null;
      });
    }
  }
}

class _IT {
  final String codProduto;
  final double qtde, preco;
  _IT(this.codProduto, this.qtde, [this.preco = 0]);
}
