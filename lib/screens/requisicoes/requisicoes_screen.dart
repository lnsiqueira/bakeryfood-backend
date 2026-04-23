// lib/screens/requisicoes/requisicoes_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/app_state.dart';
import '../../models/empresa.dart';
import '../../models/estoque.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../../widgets/shared_widgets.dart';

class RequisicoesScreen extends StatefulWidget {
  const RequisicoesScreen({super.key});
  @override
  State<RequisicoesScreen> createState() => _RequisicoesScreenState();
}

class _RequisicoesScreenState extends State<RequisicoesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  Requisicao? _selected;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state  = context.watch<AppState>();
    final user   = state.usuarioLogado!;
    final mobile = R.isMobile(context);

    final pendentes = state.requisicoes
        .where((r) => r.codUnidade == state.unidadeAtual?.codUnidade && r.status == 'pendente')
        .toList()..sort((a, b) => b.dataSolicitacao.compareTo(a.dataSolicitacao));

    final historico = state.requisicoes
        .where((r) => r.codUnidade == state.unidadeAtual?.codUnidade && r.status != 'pendente')
        .toList()..sort((a, b) => b.dataSolicitacao.compareTo(a.dataSolicitacao));

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Padding(
        padding: R.pagePadding(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          if (!mobile) ...[
            Row(children: [
              const Icon(Icons.assignment_rounded, color: AppColors.primary, size: 26),
              const SizedBox(width: 12),
              const Text('Requisições de Estoque',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
              const Spacer(),
              if (user.perfil == 'confeiteiro' || user.perfil == 'gerente')
                ElevatedButton.icon(
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Nova Requisição'),
                  onPressed: () => _novaReq(context, state),
                ),
            ]),
            const SizedBox(height: 20),
          ] else ...[
            if (user.perfil == 'confeiteiro' || user.perfil == 'gerente')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Nova Requisição'),
                  onPressed: () => _novaReq(context, state),
                ),
              ),
            const SizedBox(height: 12),
          ],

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
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: 'Pendentes (${pendentes.length})'),
                Tab(text: 'Histórico (${historico.length})'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                mobile
                    ? _MobilePendentes(
                        reqs: pendentes,
                        selected: _selected,
                        onSelect: (r) => setState(() => _selected = r),
                        onBack: () => setState(() => _selected = null),
                      )
                    : _DesktopPendentes(
                        reqs: pendentes,
                        selected: _selected,
                        onSelect: (r) => setState(() => _selected = r),
                      ),
                _HistoricoPane(reqs: historico, state: state),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  void _novaReq(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (_) => _NovaRequisicaoDialog(state: state),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  MOBILE: lista de cards → detalhe em tela cheia
// ══════════════════════════════════════════════════════════════════

class _MobilePendentes extends StatelessWidget {
  final List<Requisicao> reqs;
  final Requisicao? selected;
  final ValueChanged<Requisicao> onSelect;
  final VoidCallback onBack;

  const _MobilePendentes({
    required this.reqs, required this.selected,
    required this.onSelect, required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    // Se há selecionada, mostra o painel de separação em tela cheia
    if (selected != null) {
      return Column(children: [
        // Botão voltar
        GestureDetector(
          onTap: onBack,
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
              Text('Voltar às requisições', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _SeparacaoPanel(
            key: ValueKey(selected!.codRequisicao),
            req: selected!,
          ),
        ),
      ]);
    }

    // Lista de cards
    if (reqs.isEmpty) {
      return const EmptyState(icon: Icons.assignment_outlined, message: 'Nenhuma requisição pendente');
    }
    final state = context.watch<AppState>();
    return ListView.builder(
      itemCount: reqs.length,
      padding: const EdgeInsets.only(bottom: 16),
      itemBuilder: (ctx, i) {
        final req = reqs[i];
        return GestureDetector(
          onTap: () => onSelect(req),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(req.codRequisicao,
                    style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14))),
                StatusBadge(label: req.statusLabel, color: statusReqColor(req.status)),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
              ]),
              const SizedBox(height: 6),
              Text(state.getNomeUsuario(req.codUsuarioSolicitante),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              Text(DateFormat('dd/MM/yyyy HH:mm').format(req.dataSolicitacao),
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              if (req.observacao.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(req.observacao,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.inventory_2_outlined, size: 13, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text('${req.itens.length} item(ns)',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ]),
            ]),
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  DESKTOP: lista lateral + detalhe
// ══════════════════════════════════════════════════════════════════

class _DesktopPendentes extends StatelessWidget {
  final List<Requisicao> reqs;
  final Requisicao? selected;
  final ValueChanged<Requisicao> onSelect;

  const _DesktopPendentes({required this.reqs, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Lista lateral
      SizedBox(
        width: 300,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: reqs.isEmpty
              ? const EmptyState(icon: Icons.assignment_outlined, message: 'Nenhuma requisição pendente')
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: reqs.length,
                  itemBuilder: (ctx, i) {
                    final req = reqs[i];
                    final sel = selected?.codRequisicao == req.codRequisicao;
                    return GestureDetector(
                      onTap: () => onSelect(req),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.primary.withOpacity(0.1) : AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: sel ? AppColors.primary.withOpacity(0.4) : AppColors.border),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Text(req.codRequisicao,
                                style: TextStyle(color: sel ? AppColors.primary : AppColors.textPrimary,
                                    fontWeight: FontWeight.w600, fontSize: 13)),
                            StatusBadge(label: req.statusLabel, color: statusReqColor(req.status)),
                          ]),
                          const SizedBox(height: 6),
                          Text(state.getNomeUsuario(req.codUsuarioSolicitante),
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          const SizedBox(height: 3),
                          Text(DateFormat('dd/MM/yyyy HH:mm').format(req.dataSolicitacao),
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                          if (req.observacao.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(req.observacao,
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ]),
                      ),
                    );
                  },
                ),
        ),
      ),
      const SizedBox(width: 20),
      // Detalhe
      Expanded(
        child: selected == null
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.touch_app_rounded, color: AppColors.textMuted, size: 48),
                const SizedBox(height: 12),
                const Text('Selecione uma requisição', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
              ]))
            : _SeparacaoPanel(key: ValueKey(selected!.codRequisicao), req: selected!),
      ),
    ]);
  }
}

// ══════════════════════════════════════════════════════════════════
//  PAINEL DE SEPARAÇÃO (shared mobile/desktop)
// ══════════════════════════════════════════════════════════════════

class _SeparacaoPanel extends StatefulWidget {
  final Requisicao req;
  const _SeparacaoPanel({super.key, required this.req});
  @override
  State<_SeparacaoPanel> createState() => _SeparacaoPanelState();
}

class _SeparacaoPanelState extends State<_SeparacaoPanel> {
  final _barrasFocus = FocusNode();
  final _barrasCtrl  = TextEditingController();
  String? _msgBarras;
  bool    _barrasOk  = false;
  final Map<String, TextEditingController> _qtdeCtrls = {};

  @override
  void initState() {
    super.initState();
    for (final item in widget.req.itens) {
      _qtdeCtrls[item.codProduto] =
          TextEditingController(text: item.qtdeSolicitada.toString());
    }
  }

  @override
  void dispose() {
    _barrasCtrl.dispose();
    _barrasFocus.dispose();
    for (final c in _qtdeCtrls.values) c.dispose();
    super.dispose();
  }

  void _lerBarras(AppState state) {
    final code = _barrasCtrl.text.trim();
    if (code.isEmpty) return;
    final prod = state.getProdutoPorBarras(code);
    if (prod == null) {
      setState(() { _msgBarras = '❌  Código $code não encontrado.'; _barrasOk = false; });
    } else {
      final item = widget.req.itens.firstWhere(
        (i) => i.codProduto == prod.codProduto,
        orElse: () => ItemRequisicao(codProduto: '', qtdeSolicitada: 0, qtdeEntregue: -1),
      );
      if (item.qtdeEntregue == -1) {
        setState(() { _msgBarras = '⚠️  ${prod.nome} não está nesta requisição.'; _barrasOk = false; });
      } else if (item.qtdeEntregue >= item.qtdeSolicitada) {
        setState(() { _msgBarras = '✓  ${prod.nome} já separado.'; _barrasOk = true; });
      } else {
        setState(() { _msgBarras = '📦  ${prod.nome} — informe a quantidade.'; _barrasOk = true; });
      }
    }
    _barrasCtrl.clear();
    _barrasFocus.requestFocus();
  }

  void _confirmar(AppState state, String codProduto) {
    final qtde = double.tryParse(_qtdeCtrls[codProduto]?.text ?? '') ?? 0;
    if (qtde <= 0) return;
    state.confirmarEntregaItem(widget.req.codRequisicao, codProduto, qtde);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state       = context.watch<AppState>();
    final user        = state.usuarioLogado!;
    final isEstoq     = user.perfil == 'estoquista' || user.perfil == 'gerente';
    final req         = widget.req;
    final mobile      = R.isMobile(context);
    final entregues   = req.itens.where((i) => i.qtdeEntregue > 0).length;
    final total       = req.itens.length;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Container(
          padding: EdgeInsets.all(mobile ? 14 : 20),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(req.codRequisicao,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700))),
              StatusBadge(label: req.statusLabel, color: statusReqColor(req.status)),
            ]),
            const SizedBox(height: 4),
            if (req.observacao.isNotEmpty)
              Text(req.observacao, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 2),
            Text(
              'Por ${state.getNomeUsuario(req.codUsuarioSolicitante)} · ${DateFormat('dd/MM HH:mm').format(req.dataSolicitacao)}',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
            const SizedBox(height: 8),
            // Barra progresso
            Row(children: [
              Expanded(child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: total > 0 ? entregues / total : 0,
                  backgroundColor: AppColors.border,
                  valueColor: const AlwaysStoppedAnimation(AppColors.success),
                  minHeight: 5,
                ),
              )),
              const SizedBox(width: 10),
              Text('$entregues/$total', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ]),
          ]),
        ),

        // Campo código de barras (estoquista)
        if (isEstoq && req.status == 'pendente')
          Container(
            padding: EdgeInsets.symmetric(horizontal: mobile ? 14 : 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _barrasCtrl,
                    focusNode: _barrasFocus,
                    autofocus: !mobile,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Bipe ou digite o código...',
                      prefixIcon: const Icon(Icons.barcode_reader, color: AppColors.textMuted, size: 18),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      suffixIcon: _msgBarras != null
                          ? Icon(_barrasOk ? Icons.check_circle_rounded : Icons.warning_rounded,
                              color: _barrasOk ? AppColors.success : AppColors.warning, size: 18)
                          : null,
                    ),
                    onSubmitted: (_) => _lerBarras(state),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _lerBarras(state),
                  style: ElevatedButton.styleFrom(minimumSize: const Size(44, 44), padding: EdgeInsets.zero),
                  child: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                ),
              ]),
              if (_msgBarras != null) ...[
                const SizedBox(height: 6),
                Text(_msgBarras!,
                    style: TextStyle(color: _barrasOk ? AppColors.success : AppColors.warning, fontSize: 11)),
              ],
            ]),
          ),

        // Itens
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(mobile ? 12 : 16),
            itemCount: req.itens.length,
            itemBuilder: (ctx, i) {
              final item    = req.itens[i];
              final prod    = state.getProduto(item.codProduto);
              final entregue = item.qtdeEntregue >= item.qtdeSolicitada;
              final parcial  = item.qtdeEntregue > 0 && !entregue;
              final cor      = entregue ? AppColors.success : parcial ? AppColors.warning : AppColors.border;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: EdgeInsets.all(mobile ? 12 : 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cor.withOpacity(entregue || parcial ? 0.5 : 1)),
                ),
                child: mobile
                    // Mobile: coluna
                    ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Icon(
                            entregue ? Icons.check_circle_rounded : parcial ? Icons.pending_rounded : Icons.radio_button_unchecked_rounded,
                            color: entregue ? AppColors.success : parcial ? AppColors.warning : AppColors.textMuted, size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(prod?.nome ?? item.codProduto,
                              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13))),
                          if (entregue) const StatusBadge(label: 'OK', color: AppColors.success),
                          if (parcial)  const StatusBadge(label: 'Parcial', color: AppColors.warning),
                        ]),
                        const SizedBox(height: 4),
                        Text('Solicitado: ${item.qtdeSolicitada} ${prod?.unidade ?? ''}  •  Entregue: ${item.qtdeEntregue}',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                        if (isEstoq && req.status == 'pendente' && !entregue) ...[
                          const SizedBox(height: 10),
                          Row(children: [
                            Expanded(
                              child: TextField(
                                controller: _qtdeCtrls[item.codProduto],
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
                                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                                decoration: InputDecoration(
                                  labelText: 'Qtde entregue',
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  suffix: Text(prod?.unidade ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () => _confirmar(state, item.codProduto),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              ),
                              child: const Text('OK'),
                            ),
                          ]),
                        ],
                      ])
                    // Desktop: linha
                    : Row(children: [
                        Icon(
                          entregue ? Icons.check_circle_rounded : parcial ? Icons.pending_rounded : Icons.radio_button_unchecked_rounded,
                          color: entregue ? AppColors.success : parcial ? AppColors.warning : AppColors.textMuted, size: 22,
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(prod?.nome ?? item.codProduto,
                              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 13)),
                          const SizedBox(height: 3),
                          Text('Solicitado: ${item.qtdeSolicitada}  •  Entregue: ${item.qtdeEntregue} ${prod?.unidade ?? ''}',
                              style: TextStyle(
                                color: entregue ? AppColors.success : parcial ? AppColors.warning : AppColors.textSecondary,
                                fontSize: 12,
                              )),
                          if (prod?.codigoBarras != null)
                            Text('Cód: ${prod!.codigoBarras}', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                        ])),
                        if (isEstoq && req.status == 'pendente' && !entregue) ...[
                          SizedBox(
                            width: 100,
                            child: TextField(
                              controller: _qtdeCtrls[item.codProduto],
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
                              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                labelText: 'Qtde',
                                labelStyle: const TextStyle(fontSize: 11),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                suffix: Text(prod?.unidade ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.qr_code_scanner_rounded, size: 14),
                            label: const Text('OK', style: TextStyle(fontSize: 12)),
                            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                            onPressed: () => _confirmar(state, item.codProduto),
                          ),
                        ],
                        if (entregue) const Padding(padding: EdgeInsets.only(left: 8), child: StatusBadge(label: 'Entregue', color: AppColors.success)),
                        if (parcial)  const Padding(padding: EdgeInsets.only(left: 8), child: StatusBadge(label: 'Parcial',  color: AppColors.warning)),
                      ]),
              );
            },
          ),
        ),

        // Footer — liberar
        if (isEstoq && req.status == 'pendente')
          Container(
            padding: EdgeInsets.all(mobile ? 12 : 16),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: const Text('Liberar Requisição'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  context.read<AppState>().liberarRequisicao(req.codRequisicao);
                },
              ),
            ),
          ),

        // Footer — já liberado
        if (req.status == 'entregue' && req.dataLiberacao != null)
          Container(
            padding: EdgeInsets.all(mobile ? 12 : 16),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.05),
              border: Border(top: BorderSide(color: AppColors.success.withOpacity(0.2))),
            ),
            child: Row(children: [
              const Icon(Icons.verified_rounded, color: AppColors.success, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(
                'Liberado por ${state.getNomeUsuario(req.codUsuarioLiberacao ?? '')} em ${DateFormat('dd/MM/yyyy HH:mm').format(req.dataLiberacao!)}',
                style: const TextStyle(color: AppColors.success, fontSize: 11),
              )),
            ]),
          ),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  HISTÓRICO
// ══════════════════════════════════════════════════════════════════

class _HistoricoPane extends StatelessWidget {
  final List<Requisicao> reqs;
  final AppState state;
  const _HistoricoPane({required this.reqs, required this.state});

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);
    if (reqs.isEmpty) return const EmptyState(icon: Icons.history_rounded, message: 'Nenhuma requisição no histórico');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: mobile ? _HistoricoMobile(reqs: reqs, state: state) : _HistoricoDesktop(reqs: reqs, state: state),
    );
  }
}

class _HistoricoMobile extends StatelessWidget {
  final List<Requisicao> reqs;
  final AppState state;
  const _HistoricoMobile({required this.reqs, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: reqs.length,
      itemBuilder: (ctx, i) {
        final req = reqs[i];
        final entregues = req.itens.where((it) => it.qtdeEntregue > 0).length;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            iconColor: AppColors.textMuted,
            collapsedIconColor: AppColors.textMuted,
            title: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(req.codRequisicao, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                Text(state.getNomeUsuario(req.codUsuarioSolicitante),
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                Text(DateFormat('dd/MM/yy HH:mm').format(req.dataSolicitacao),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
              ])),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                StatusBadge(label: req.statusLabel, color: statusReqColor(req.status)),
                const SizedBox(height: 4),
                Text('$entregues/${req.itens.length} itens', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
              ]),
            ]),
            children: [_HistoricoExpansion(req: req, state: state)],
          ),
        );
      },
    );
  }
}

class _HistoricoDesktop extends StatelessWidget {
  final List<Requisicao> reqs;
  final AppState state;
  const _HistoricoDesktop({required this.reqs, required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: const Row(children: [
          Expanded(flex: 1, child: _TH('Nº')),
          Expanded(flex: 2, child: _TH('Solicitante')),
          Expanded(flex: 2, child: _TH('Data Solicitação')),
          Expanded(flex: 2, child: _TH('Liberado por')),
          Expanded(flex: 2, child: _TH('Data Liberação')),
          Expanded(flex: 1, child: _TH('Itens')),
          Expanded(flex: 1, child: _TH('Status')),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: reqs.length,
          itemBuilder: (ctx, i) {
            final req = reqs[i];
            final entregues = req.itens.where((it) => it.qtdeEntregue > 0).length;
            return ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 20),
              iconColor: AppColors.textMuted,
              collapsedIconColor: AppColors.textMuted,
              title: Row(children: [
                Expanded(flex: 1, child: Text(req.codRequisicao, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600))),
                Expanded(flex: 2, child: Text(state.getNomeUsuario(req.codUsuarioSolicitante), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
                Expanded(flex: 2, child: Text(DateFormat('dd/MM/yyyy HH:mm').format(req.dataSolicitacao), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
                Expanded(flex: 2, child: Text(req.codUsuarioLiberacao != null ? state.getNomeUsuario(req.codUsuarioLiberacao!) : '—', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
                Expanded(flex: 2, child: Text(req.dataLiberacao != null ? DateFormat('dd/MM/yyyy HH:mm').format(req.dataLiberacao!) : '—', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
                Expanded(flex: 1, child: Text('$entregues/${req.itens.length}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12))),
                Expanded(flex: 1, child: StatusBadge(label: req.statusLabel, color: statusReqColor(req.status))),
              ]),
              children: [_HistoricoExpansion(req: req, state: state)],
            );
          },
        ),
      ),
    ]);
  }
}

class _HistoricoExpansion extends StatelessWidget {
  final Requisicao req;
  final AppState state;
  const _HistoricoExpansion({required this.req, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      color: AppColors.surfaceElevated.withOpacity(0.4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (req.observacao.isNotEmpty)
          Padding(padding: const EdgeInsets.only(bottom: 6),
              child: Text('Obs: ${req.observacao}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11))),
        ...req.itens.map((item) {
          final prod = state.getProduto(item.codProduto);
          final ok     = item.qtdeEntregue >= item.qtdeSolicitada;
          final parcial = item.qtdeEntregue > 0 && !ok;
          return Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(children: [
              Icon(ok ? Icons.check_circle_rounded : parcial ? Icons.pending_rounded : Icons.cancel_rounded,
                  color: ok ? AppColors.success : parcial ? AppColors.warning : AppColors.danger, size: 15),
              const SizedBox(width: 8),
              Expanded(child: Text(prod?.nome ?? item.codProduto, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12))),
              Text('${item.qtdeSolicitada} → ${item.qtdeEntregue} ${prod?.unidade ?? ''}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ]),
          );
        }),
      ]),
    );
  }
}

class _TH extends StatelessWidget {
  final String text;
  const _TH(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600));
}

// ══════════════════════════════════════════════════════════════════
//  NOVA REQUISIÇÃO DIALOG
// ══════════════════════════════════════════════════════════════════

class _NovaRequisicaoDialog extends StatefulWidget {
  final AppState state;
  const _NovaRequisicaoDialog({required this.state});
  @override
  State<_NovaRequisicaoDialog> createState() => _NovaRequisicaoDialogState();
}

class _NovaRequisicaoDialogState extends State<_NovaRequisicaoDialog> {
  final _obsCtrl  = TextEditingController();
  final _qtdeCtrl = TextEditingController(text: '1');
  final List<_IT> _itens = [];
  String? _prodSel;

  @override
  Widget build(BuildContext context) {
    final state    = widget.state;
    final mobile   = R.isMobile(context);
    final produtos = state.produtos.where((p) => p.codEmpresa == state.empresaAtual?.codEmpresa).toList();

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: mobile ? 8 : 40, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: R.dialogWidth(context),
        constraints: BoxConstraints(maxHeight: R.dialogMaxHeight(context)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Header fixo
          Padding(
            padding: EdgeInsets.fromLTRB(mobile ? 18 : 28, mobile ? 18 : 24, mobile ? 18 : 28, 0),
            child: Row(children: [
              const Expanded(child: Text('Nova Requisição',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700))),
              IconButton(icon: const Icon(Icons.close, color: AppColors.textMuted), onPressed: () => Navigator.pop(context)),
            ]),
          ),
          // Corpo com scroll
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(mobile ? 18 : 24),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextField(
                  controller: _obsCtrl,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(labelText: 'Finalidade / Observação'),
                ),
                const SizedBox(height: 14),
                // Adicionar item
                Row(children: [
                  Expanded(flex: 3, child: DropdownButtonFormField<String>(
                    value: _prodSel,
                    dropdownColor: AppColors.surfaceElevated,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                    decoration: const InputDecoration(labelText: 'Produto'),
                    items: produtos.map((p) => DropdownMenuItem(value: p.codProduto, child: Text(p.nome, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) => setState(() => _prodSel = v),
                  )),
                  const SizedBox(width: 8),
                  SizedBox(width: 80, child: TextField(
                    controller: _qtdeCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(labelText: 'Qtde'),
                  )),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (_prodSel != null && _qtdeCtrl.text.isNotEmpty) {
                        final qtde = double.tryParse(_qtdeCtrl.text) ?? 0;
                        setState(() {
                          final idx = _itens.indexWhere((it) => it.codProduto == _prodSel);
                          if (idx >= 0) _itens[idx] = _IT(_prodSel!, qtde);
                          else _itens.add(_IT(_prodSel!, qtde));
                          _qtdeCtrl.text = '1';
                          _prodSel = null;
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(minimumSize: const Size(44, 48), padding: EdgeInsets.zero),
                    child: const Icon(Icons.add, size: 18),
                  ),
                ]),
                if (_itens.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(children: _itens.map((it) {
                      final prod = state.getProduto(it.codProduto);
                      final est = state.estoqueUnidadeAtual.firstWhere(
                        (e) => e.codProduto == it.codProduto,
                        orElse: () => ItemEstoque(codEstoque: '', codProduto: '', codUnidade: '', qtdeAtual: 0, qtdeMinima: 0, qtdeMaxima: 0, custoMedio: 0),
                      );
                      return ListTile(
                        dense: true,
                        title: Text(prod?.nome ?? it.codProduto, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                        subtitle: est.codEstoque.isNotEmpty
                            ? Text('Estoque: ${est.qtdeAtual} ${prod?.unidade ?? ''}',
                                style: TextStyle(color: est.qtdeAtual >= it.qtde ? AppColors.success : AppColors.warning, fontSize: 11))
                            : null,
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text('${it.qtde} ${prod?.unidade ?? ''}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                          IconButton(icon: const Icon(Icons.close, color: AppColors.danger, size: 16), onPressed: () => setState(() => _itens.remove(it))),
                        ]),
                      );
                    }).toList()),
                  ),
                ],
              ]),
            ),
          ),
          // Footer fixo
          Container(
            padding: EdgeInsets.all(mobile ? 16 : 20),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: AppColors.textMuted))),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _itens.isEmpty ? null : () {
                  state.novaRequisicao(Requisicao(
                    codRequisicao: 'REQ${const Uuid().v4().substring(0, 6).toUpperCase()}',
                    codEmpresa: state.empresaAtual!.codEmpresa,
                    codUnidade: state.unidadeAtual!.codUnidade,
                    codUsuarioSolicitante: state.usuarioLogado!.codUsuario,
                    dataSolicitacao: DateTime.now(),
                    status: 'pendente',
                    observacao: _obsCtrl.text,
                    itens: _itens.map((it) => ItemRequisicao(codProduto: it.codProduto, qtdeSolicitada: it.qtde, qtdeEntregue: 0)).toList(),
                  ));
                  Navigator.pop(context);
                },
                child: const Text('Criar Requisição'),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _IT {
  final String codProduto;
  final double qtde;
  _IT(this.codProduto, this.qtde);
}
