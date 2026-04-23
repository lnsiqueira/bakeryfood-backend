// lib/screens/estoque/estoque_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../data/app_state.dart';
import '../../models/estoque.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../../widgets/shared_widgets.dart';

class EstoqueScreen extends StatefulWidget {
  const EstoqueScreen({super.key});
  @override
  State<EstoqueScreen> createState() => _EstoqueScreenState();
}

class _EstoqueScreenState extends State<EstoqueScreen> {
  String _filtro = 'todos';
  String _busca  = '';

  @override
  Widget build(BuildContext context) {
    final state  = context.watch<AppState>();
    final mobile = R.isMobile(context);

    final lista = state.estoqueUnidadeAtual.where((e) {
      final prod = state.getProduto(e.codProduto);
      final nome = prod?.nome.toLowerCase() ?? '';
      final buscaOk  = _busca.isEmpty || nome.contains(_busca.toLowerCase());
      final filtroOk = _filtro == 'todos'
          || (_filtro == 'alerta'  && e.status == StatusEstoque.alerta)
          || (_filtro == 'critico' && e.status == StatusEstoque.critico)
          || (_filtro == 'normal'  && e.status == StatusEstoque.normal);
      return buscaOk && filtroOk;
    }).toList();

    final nC = state.estoqueUnidadeAtual.where((e) => e.status == StatusEstoque.critico).length;
    final nA = state.estoqueUnidadeAtual.where((e) => e.status == StatusEstoque.alerta).length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Padding(
        padding: R.pagePadding(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          if (!mobile) ...[
            Row(children: [
              const Icon(Icons.inventory_2_rounded, color: AppColors.primary, size: 26),
              const SizedBox(width: 12),
              const Text('Gestão de Estoque',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
              const Spacer(),
              _AlertChip(label: '$nC Crítico${nC != 1 ? 's' : ''}', color: AppColors.danger),
              const SizedBox(width: 8),
              _AlertChip(label: '$nA Alerta${nA != 1 ? 's' : ''}', color: AppColors.warning),
            ]),
            const SizedBox(height: 14),
          ] else ...[
            Row(children: [
              _AlertChip(label: '$nC Crít.', color: AppColors.danger),
              const SizedBox(width: 8),
              _AlertChip(label: '$nA Alert.', color: AppColors.warning),
            ]),
            const SizedBox(height: 10),
          ],

          // Legenda (só desktop)
          if (!mobile) ...[
            _FaixasLegenda(),
            const SizedBox(height: 14),
          ],

          // Busca + filtro
          Row(children: [
            Expanded(
              child: TextField(
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Buscar produto...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textMuted, size: 20),
                  contentPadding: EdgeInsets.symmetric(vertical: mobile ? 10 : 12),
                ),
                onChanged: (v) => setState(() => _busca = v),
              ),
            ),
            const SizedBox(width: 10),
            _FiltroDropdown(value: _filtro, onChanged: (v) => setState(() => _filtro = v!)),
          ]),
          const SizedBox(height: 14),

          // Conteúdo
          Expanded(
            child: mobile
                ? _MobileList(lista: lista, onEdit: _editMargens)
                : _DesktopTable(lista: lista, onEdit: _editMargens),
          ),
        ]),
      ),
    );
  }

  void _editMargens(BuildContext context, ItemEstoque item) {
    showDialog(context: context, builder: (_) => _EditMargensDialog(item: item, state: context.read<AppState>()));
  }
}

// ─── Lista mobile (cards) ────────────────────────────────────────────────────

class _MobileList extends StatelessWidget {
  final List<ItemEstoque> lista;
  final void Function(BuildContext, ItemEstoque) onEdit;
  const _MobileList({required this.lista, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (lista.isEmpty) return const EmptyState(icon: Icons.inventory_2_outlined, message: 'Nenhum item encontrado');

    return ListView.builder(
      itemCount: lista.length,
      padding: const EdgeInsets.only(bottom: 16),
      itemBuilder: (ctx, i) {
        final item = lista[i];
        final prod = state.getProduto(item.codProduto);
        final cat  = state.categorias.firstWhere((c) => c.codCategoria == prod?.codCategoria,
            orElse: () => Categoria(codCategoria: '', nome: '-'));
        final Color cor;
        final String slabel;
        switch (item.status) {
          case StatusEstoque.critico: cor = AppColors.danger;  slabel = 'Crítico'; break;
          case StatusEstoque.alerta:  cor = AppColors.warning; slabel = 'Alerta';  break;
          default:                    cor = AppColors.success; slabel = 'Normal';
        }
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: item.status != StatusEstoque.normal ? cor.withOpacity(0.35) : AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(prod?.nome ?? item.codProduto,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600))),
                StatusBadge(label: slabel, color: cor),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => onEdit(context, item),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: AppColors.surfaceElevated, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.tune_rounded, size: 16, color: AppColors.textMuted),
                  ),
                ),
              ]),
              const SizedBox(height: 4),
              Text(cat.nome, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              const SizedBox(height: 10),
              // Dados numéricos
              Row(children: [
                _DataPill(label: 'Atual', value: '${item.qtdeAtual} ${prod?.unidade ?? ''}', color: cor),
                const SizedBox(width: 8),
                _DataPill(label: 'Máx', value: '${item.qtdeMaxima}', color: AppColors.textMuted),
                const SizedBox(width: 8),
                _DataPill(label: '%', value: '${item.percentualPct.toStringAsFixed(0)}%', color: cor),
              ]),
              const SizedBox(height: 8),
              // Barra compacta
              _FaixaBarraCompacta(item: item),
              const SizedBox(height: 4),
              Text('C ≤${item.pctCritico.toStringAsFixed(0)}%  A ≤${item.pctAlerta.toStringAsFixed(0)}%',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
            ]),
          ),
        );
      },
    );
  }
}

class _DataPill extends StatelessWidget {
  final String label, value;
  final Color color;
  const _DataPill({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
    child: Column(children: [
      Text(label, style: TextStyle(color: color.withOpacity(0.7), fontSize: 9)),
      Text(value, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    ]),
  );
}

// ─── Tabela desktop ──────────────────────────────────────────────────────────

class _DesktopTable extends StatelessWidget {
  final List<ItemEstoque> lista;
  final void Function(BuildContext, ItemEstoque) onEdit;
  const _DesktopTable({required this.lista, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(bottom: BorderSide(color: AppColors.border))),
          child: Row(children: [
            _TH('Produto', flex: 3), _TH('Categoria', flex: 2),
            _TH('Atual', flex: 1, align: TextAlign.right),
            _TH('Máx',   flex: 1, align: TextAlign.right),
            _TH('% Atual', flex: 1, align: TextAlign.center),
            _TH('Faixas', flex: 3, align: TextAlign.center),
            _TH('Status', flex: 1, align: TextAlign.center),
            const SizedBox(width: 36),
          ]),
        ),
        Expanded(
          child: lista.isEmpty
              ? const EmptyState(icon: Icons.inventory_2_outlined, message: 'Nenhum item encontrado')
              : ListView.builder(
                  itemCount: lista.length,
                  itemBuilder: (ctx, i) => _DesktopRow(
                    item: lista[i], isLast: i == lista.length - 1,
                    onEdit: () => onEdit(ctx, lista[i]),
                  ),
                ),
        ),
      ]),
    );
  }
}

class _DesktopRow extends StatelessWidget {
  final ItemEstoque item;
  final bool isLast;
  final VoidCallback onEdit;
  const _DesktopRow({required this.item, required this.isLast, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final prod = state.getProduto(item.codProduto);
    final cat  = state.categorias.firstWhere((c) => c.codCategoria == prod?.codCategoria,
        orElse: () => Categoria(codCategoria: '', nome: '-'));
    final Color cor; final String sl;
    switch (item.status) {
      case StatusEstoque.critico: cor = AppColors.danger;  sl = 'Crítico'; break;
      case StatusEstoque.alerta:  cor = AppColors.warning; sl = 'Alerta';  break;
      default:                    cor = AppColors.success; sl = 'Normal';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      decoration: BoxDecoration(
        color: item.status != StatusEstoque.normal ? cor.withOpacity(0.03) : Colors.transparent,
        border: Border(bottom: BorderSide(color: AppColors.border, width: isLast ? 0 : 1))),
      child: Row(children: [
        Expanded(flex: 3, child: Text(prod?.nome ?? item.codProduto,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis)),
        Expanded(flex: 2, child: Text(cat.nome,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12), overflow: TextOverflow.ellipsis)),
        Expanded(flex: 1, child: Text('${item.qtdeAtual} ${prod?.unidade ?? ''}',
            style: TextStyle(color: cor, fontSize: 13, fontWeight: FontWeight.w600), textAlign: TextAlign.right)),
        Expanded(flex: 1, child: Text('${item.qtdeMaxima}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12), textAlign: TextAlign.right)),
        Expanded(flex: 1, child: Text('${item.percentualPct.toStringAsFixed(0)}%',
            style: TextStyle(color: cor, fontSize: 13, fontWeight: FontWeight.w700), textAlign: TextAlign.center)),
        Expanded(flex: 3, child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _FaixaBarraCompacta(item: item))),
        Expanded(flex: 1, child: Center(child: StatusBadge(label: sl, color: cor))),
        SizedBox(width: 36, child: IconButton(
            icon: const Icon(Icons.tune_rounded, size: 17),
            color: AppColors.textMuted, tooltip: 'Configurar faixas',
            onPressed: onEdit, padding: EdgeInsets.zero)),
      ]),
    );
  }
}

// ─── Barra de faixas compacta ────────────────────────────────────────────────

class _FaixaBarraCompacta extends StatelessWidget {
  final ItemEstoque item;
  const _FaixaBarraCompacta({required this.item});

  @override
  Widget build(BuildContext context) {
    final pctC = item.pctCritico / 100;
    final pctA = item.pctAlerta  / 100;

    return Column(mainAxisSize: MainAxisSize.min, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: SizedBox(
          height: 9,
          child: Stack(children: [
            // faixas
            Row(children: [
              Flexible(flex: (pctC * 1000).round(), child: Container(color: AppColors.danger.withOpacity(0.35))),
              Container(width: 1.5, color: AppColors.bg),
              Flexible(flex: ((pctA - pctC) * 1000).round().clamp(1, 1000), child: Container(color: AppColors.warning.withOpacity(0.35))),
              Container(width: 1.5, color: AppColors.bg),
              Flexible(flex: ((1 - pctA) * 1000).round().clamp(1, 1000), child: Container(color: AppColors.success.withOpacity(0.35))),
            ]),
            // marcador
            FractionallySizedBox(
              widthFactor: item.percentual.clamp(0.02, 0.98),
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 4, height: 9,
                  decoration: BoxDecoration(color: _cor(), borderRadius: BorderRadius.circular(2)),
                ),
              ),
            ),
          ]),
        ),
      ),
    ]);
  }

  Color _cor() {
    switch (item.status) {
      case StatusEstoque.critico: return AppColors.danger;
      case StatusEstoque.alerta:  return AppColors.warning;
      case StatusEstoque.normal:  return AppColors.success;
    }
  }
}

// ─── Dialog editar margens ───────────────────────────────────────────────────

class _EditMargensDialog extends StatefulWidget {
  final ItemEstoque item;
  final AppState state;
  const _EditMargensDialog({required this.item, required this.state});
  @override
  State<_EditMargensDialog> createState() => _EditMargensDialogState();
}

class _EditMargensDialogState extends State<_EditMargensDialog> {
  late double _pctC, _pctA;
  late TextEditingController _ctrlC, _ctrlA;

  @override
  void initState() {
    super.initState();
    _pctC = widget.item.pctCritico;
    _pctA = widget.item.pctAlerta;
    _ctrlC = TextEditingController(text: _pctC.toStringAsFixed(0));
    _ctrlA = TextEditingController(text: _pctA.toStringAsFixed(0));
  }

  @override
  void dispose() { _ctrlC.dispose(); _ctrlA.dispose(); super.dispose(); }

  void _setC(double v) { setState(() { _pctC = v.clamp(1, _pctA - 1); _ctrlC.text = _pctC.toStringAsFixed(0); }); }
  void _setA(double v) { setState(() { _pctA = v.clamp(_pctC + 1, 99); _ctrlA.text = _pctA.toStringAsFixed(0); }); }

  StatusEstoque get _simStatus {
    final p = widget.item.percentualPct;
    if (p <= _pctC) return StatusEstoque.critico;
    if (p <= _pctA) return StatusEstoque.alerta;
    return StatusEstoque.normal;
  }
  Color get _simCor {
    switch (_simStatus) {
      case StatusEstoque.critico: return AppColors.danger;
      case StatusEstoque.alerta:  return AppColors.warning;
      case StatusEstoque.normal:  return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final prod    = widget.state.getProduto(widget.item.codProduto);
    final pctAtual = widget.item.percentualPct;
    final mobile  = R.isMobile(context);

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: mobile ? 8 : 60, vertical: mobile ? 24 : 60),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        child: Container(
          width: R.dialogWidth(context),
          padding: EdgeInsets.all(mobile ? 20 : 28),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Título
            Row(children: [
              const Icon(Icons.tune_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Faixas de Status', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
                Text(prod?.nome ?? widget.item.codProduto, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ])),
              IconButton(icon: const Icon(Icons.close, color: AppColors.textMuted), onPressed: () => Navigator.pop(context)),
            ]),
            const SizedBox(height: 16),

            // Info resumida
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.surfaceElevated, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                Expanded(child: _IC(label: 'Qtde Atual', value: '${widget.item.qtdeAtual} ${prod?.unidade ?? ''}', color: _simCor)),
                Expanded(child: _IC(label: '% Atual',   value: '${pctAtual.toStringAsFixed(1)}%', color: _simCor)),
                Expanded(child: _IC(label: 'Máximo',    value: '${widget.item.qtdeMaxima}')),
                Expanded(child: Column(children: [
                  const Text('Status', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                  const SizedBox(height: 4),
                  StatusBadge(label: _simStatus == StatusEstoque.critico ? 'Crítico' : _simStatus == StatusEstoque.alerta ? 'Alerta' : 'Normal', color: _simCor),
                ])),
              ]),
            ),
            const SizedBox(height: 20),

            // Slider crítico
            _SliderRow(
              label: 'Crítico ≤', color: AppColors.danger,
              value: _pctC, min: 1, max: _pctA - 1,
              ctrl: _ctrlC,
              desc: '≤ ${_pctC.toStringAsFixed(0)}%  =  ${(widget.item.qtdeMaxima * _pctC / 100).toStringAsFixed(1)} ${prod?.unidade ?? ''}',
              onChanged: _setC, onSubmit: (s) => _setC(double.tryParse(s) ?? _pctC),
            ),
            const SizedBox(height: 18),

            // Slider alerta
            _SliderRow(
              label: 'Alerta ≤', color: AppColors.warning,
              value: _pctA, min: _pctC + 1, max: 99,
              ctrl: _ctrlA,
              desc: '${_pctC.toStringAsFixed(0)}%–${_pctA.toStringAsFixed(0)}% = alerta  |  >${_pctA.toStringAsFixed(0)}% = normal',
              onChanged: _setA, onSubmit: (s) => _setA(double.tryParse(s) ?? _pctA),
            ),
            const SizedBox(height: 20),

            // Preview
            const Text('Preview', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _PreviewBarra(pctC: _pctC, pctA: _pctA, pctAtual: pctAtual),
            const SizedBox(height: 20),

            // Botões
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: AppColors.textMuted))),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.save_rounded, size: 16),
                label: const Text('Salvar'),
                onPressed: () {
                  widget.state.atualizarMargensEstoque(widget.item.codEstoque, pctCritico: _pctC, pctAlerta: _pctA);
                  Navigator.pop(context);
                },
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _IC extends StatelessWidget {
  final String label, value;
  final Color? color;
  const _IC({required this.label, required this.value, this.color});
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
    const SizedBox(height: 3),
    Text(value, style: TextStyle(color: color ?? AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700)),
  ]);
}

class _SliderRow extends StatelessWidget {
  final String label, desc;
  final Color color;
  final double value, min, max;
  final TextEditingController ctrl;
  final ValueChanged<double> onChanged;
  final ValueChanged<String> onSubmit;
  const _SliderRow({required this.label, required this.color, required this.value,
      required this.min, required this.max, required this.ctrl, required this.desc,
      required this.onChanged, required this.onSubmit});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 8),
      Text(label, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700)),
      const Spacer(),
      SizedBox(
        width: 64,
        child: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 14),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            suffix: const Text('%', style: TextStyle(fontSize: 12)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: color.withOpacity(0.4))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: color, width: 2)),
          ),
          onSubmitted: onSubmit,
        ),
      ),
    ]),
    SliderTheme(
      data: SliderThemeData(
        activeTrackColor: color, inactiveTrackColor: color.withOpacity(0.15),
        thumbColor: color, overlayColor: color.withOpacity(0.1),
        trackHeight: 4, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),
      child: Slider(value: value.clamp(min, max), min: min, max: max,
          divisions: (max - min).round().clamp(1, 100), onChanged: onChanged),
    ),
    Text(desc, style: TextStyle(color: color.withOpacity(0.7), fontSize: 11)),
  ]);
}

class _PreviewBarra extends StatelessWidget {
  final double pctC, pctA, pctAtual;
  const _PreviewBarra({required this.pctC, required this.pctA, required this.pctAtual});

  Color get _cor {
    if (pctAtual <= pctC) return AppColors.danger;
    if (pctAtual <= pctA) return AppColors.warning;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (ctx, bc) {
    final w = bc.maxWidth;
    final pos = (pctAtual / 100).clamp(0.02, 0.97);
    return Column(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(height: 18, child: Row(children: [
          Flexible(flex: (pctC * 100).round(), child: Container(
            alignment: Alignment.center, color: AppColors.danger.withOpacity(0.4),
            child: pctC > 6 ? Text('C', style: const TextStyle(color: AppColors.danger, fontSize: 9, fontWeight: FontWeight.w700)) : null)),
          Container(width: 2, color: AppColors.bg),
          Flexible(flex: ((pctA - pctC) * 100).round().clamp(1, 9999), child: Container(
            alignment: Alignment.center, color: AppColors.warning.withOpacity(0.4),
            child: (pctA - pctC) > 6 ? Text('A', style: const TextStyle(color: AppColors.warning, fontSize: 9, fontWeight: FontWeight.w700)) : null)),
          Container(width: 2, color: AppColors.bg),
          Flexible(flex: ((100 - pctA) * 100).round().clamp(1, 9999), child: Container(
            alignment: Alignment.center, color: AppColors.success.withOpacity(0.4),
            child: (100 - pctA) > 6 ? Text('N', style: const TextStyle(color: AppColors.success, fontSize: 9, fontWeight: FontWeight.w700)) : null)),
        ])),
      ),
      const SizedBox(height: 4),
      Stack(children: [
        Container(height: 16, color: Colors.transparent),
        Positioned(left: (pos * (w - 10)).clamp(0, w - 10), child: Column(children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(
            color: _cor, shape: BoxShape.circle,
            border: Border.all(color: AppColors.bg, width: 2),
            boxShadow: [BoxShadow(color: _cor.withOpacity(0.4), blurRadius: 4)],
          )),
        ])),
        Positioned(left: (pos * (w - 60)).clamp(0, w - 60), top: 12,
          child: Text('${pctAtual.toStringAsFixed(1)}%',
              style: TextStyle(color: _cor, fontSize: 10, fontWeight: FontWeight.w700))),
      ]),
      const SizedBox(height: 12),
    ]);
  });
}

// ─── Widgets auxiliares ──────────────────────────────────────────────────────

class _FaixasLegenda extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
    decoration: BoxDecoration(color: AppColors.surfaceElevated, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
    child: Row(children: [
      const Icon(Icons.info_outline_rounded, color: AppColors.textMuted, size: 14),
      const SizedBox(width: 8),
      _LI(color: AppColors.danger,  label: 'Crítico', desc: '≤ % crítico'),
      const SizedBox(width: 16),
      _LI(color: AppColors.warning, label: 'Alerta',  desc: '≤ % alerta'),
      const SizedBox(width: 16),
      _LI(color: AppColors.success, label: 'Normal',  desc: '> % alerta'),
      const Spacer(),
      const Icon(Icons.tune_rounded, color: AppColors.textMuted, size: 13),
      const SizedBox(width: 4),
      const Text('para configurar por item', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
    ]),
  );
}

class _LI extends StatelessWidget {
  final Color color; final String label, desc;
  const _LI({required this.color, required this.label, required this.desc});
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 9, height: 9, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
    const SizedBox(width: 5),
    Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    const SizedBox(width: 3),
    Text(desc, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
  ]);
}

class _TH extends StatelessWidget {
  final String text; final int flex; final TextAlign align;
  const _TH(this.text, {this.flex = 1, this.align = TextAlign.left});
  @override
  Widget build(BuildContext context) => Expanded(flex: flex,
    child: Text(text, textAlign: align,
        style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5)));
}

class _AlertChip extends StatelessWidget {
  final String label; final Color color;
  const _AlertChip({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.3))),
    child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)));
}

class _FiltroDropdown extends StatelessWidget {
  final String value; final ValueChanged<String?> onChanged;
  const _FiltroDropdown({required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: AppColors.surfaceElevated, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
    child: DropdownButton<String>(
      value: value, underline: const SizedBox(),
      dropdownColor: AppColors.surfaceElevated,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
      items: const [
        DropdownMenuItem(value: 'todos',   child: Text('Todos')),
        DropdownMenuItem(value: 'normal',  child: Text('Normal')),
        DropdownMenuItem(value: 'alerta',  child: Text('Alerta')),
        DropdownMenuItem(value: 'critico', child: Text('Crítico')),
      ],
      onChanged: onChanged),
  );
}
