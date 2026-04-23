// lib/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/app_state.dart';
import '../../models/estoque.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../../widgets/shared_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state  = context.watch<AppState>();
    final cur    = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final mobile = R.isMobile(context);
    final alertas       = state.itensAbaixoMinimo;
    final reqPendentes  = state.requisicoesPendentes;
    final pedidosAbertos= state.pedidosEmAberto;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SingleChildScrollView(
        padding: R.pagePadding(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header (só desktop — mobile tem AppBar)
          if (!mobile) ...[
            Row(children: [
              const Icon(Icons.dashboard_rounded, color: AppColors.primary, size: 26),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Dashboard', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
                Text(DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(DateTime.now()),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
              ]),
            ]),
            const SizedBox(height: 28),
          ] else ...[
            Text(DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(DateTime.now()),
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            const SizedBox(height: 14),
          ],

          // KPIs
          GridView.count(
            crossAxisCount: R.kpiCols(context),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: R.kpiAspect(context),
            children: [
              KpiCard(label: 'Vendas Hoje', value: cur.format(state.totalVendasHoje),
                  icon: Icons.trending_up_rounded, color: AppColors.success,
                  subtitle: '+${state.vendas.length} vendas'),
              KpiCard(label: 'Alertas Estoque', value: '${alertas.length}',
                  icon: Icons.warning_amber_rounded,
                  color: alertas.isEmpty ? AppColors.success : AppColors.warning,
                  subtitle: alertas.isEmpty ? 'Tudo ok' : 'Atenção'),
              KpiCard(label: 'Req. Pendentes', value: '${reqPendentes.length}',
                  icon: Icons.assignment_late_rounded,
                  color: reqPendentes.isEmpty ? AppColors.success : AppColors.secondary),
              KpiCard(label: 'Pedidos Abertos', value: '${pedidosAbertos.length}',
                  icon: Icons.shopping_cart_checkout_rounded, color: AppColors.primary),
            ],
          ),
          SizedBox(height: mobile ? 20 : 32),

          // Alertas de estoque
          if (alertas.isNotEmpty) ...[
            SectionHeader(
              title: '⚠️  Itens em Alerta',
              action: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: AppColors.warning.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                child: Text('${alertas.length} itens', style: const TextStyle(color: AppColors.warning, fontSize: 12)),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.warning.withOpacity(0.3)),
              ),
              child: Column(
                children: alertas.map((item) {
                  final prod = state.getProduto(item.codProduto);
                  final cor = item.status == StatusEstoque.critico ? AppColors.danger : AppColors.warning;
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: mobile ? 14 : 20, vertical: 13),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppColors.border, width: alertas.last == item ? 0 : 1)),
                    ),
                    child: mobile
                        // Mobile: layout em coluna
                        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Icon(item.status == StatusEstoque.critico ? Icons.error_rounded : Icons.warning_rounded, color: cor, size: 18),
                              const SizedBox(width: 8),
                              Expanded(child: Text(prod?.nome ?? item.codProduto,
                                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600))),
                              StatusBadge(label: item.status == StatusEstoque.critico ? 'Crítico' : 'Alerta', color: cor),
                            ]),
                            const SizedBox(height: 6),
                            Text(
                              'Atual: ${item.qtdeAtual} ${prod?.unidade ?? ''}  •  Alerta ≤${item.pctAlerta.toStringAsFixed(0)}%  Crítico ≤${item.pctCritico.toStringAsFixed(0)}%',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(value: item.percentual, backgroundColor: AppColors.border,
                                  valueColor: AlwaysStoppedAnimation(cor), minHeight: 5),
                            ),
                          ])
                        // Desktop: layout em linha
                        : Row(children: [
                            Icon(item.status == StatusEstoque.critico ? Icons.error_rounded : Icons.warning_rounded, color: cor, size: 20),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(prod?.nome ?? item.codProduto,
                                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
                              Text('Atual: ${item.qtdeAtual} ${prod?.unidade ?? ''}  •  Alerta ≤${item.pctAlerta.toStringAsFixed(0)}%  Crítico ≤${item.pctCritico.toStringAsFixed(0)}%',
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                            ])),
                            StatusBadge(label: item.status == StatusEstoque.critico ? 'Crítico' : 'Alerta', color: cor),
                            const SizedBox(width: 12),
                            SizedBox(width: 120, child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(value: item.percentual, backgroundColor: AppColors.border,
                                  valueColor: AlwaysStoppedAnimation(cor), minHeight: 6),
                            )),
                          ]),
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: mobile ? 20 : 32),
          ],

          // Últimas vendas
          const SectionHeader(title: 'Últimas Vendas'),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: state.vendas.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: EmptyState(icon: Icons.receipt_long_rounded, message: 'Sem vendas registradas'))
                : Column(
                    children: state.vendas.reversed.take(5).map((v) => Container(
                      padding: EdgeInsets.symmetric(horizontal: mobile ? 14 : 20, vertical: 13),
                      decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.border, width: state.vendas.first == v ? 0 : 1))),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.receipt_rounded, color: AppColors.success, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(v.codVenda, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 13)),
                          Text('${v.formaPagamentoLabel} · ${DateFormat('HH:mm').format(v.dataVenda)}',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ])),
                        Text(NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(v.total),
                            style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w600, fontSize: 15)),
                      ]),
                    )).toList(),
                  ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}
