// lib/screens/main_scaffold.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'dashboard/dashboard_screen.dart';
import 'estoque/estoque_screen.dart';
import 'requisicoes/requisicoes_screen.dart';
import 'compras/compras_screen.dart';
import 'fiscal/fiscal_screen.dart';
import 'cadastros/cadastros_screen.dart';

class _NavItem {
  final IconData icon;
  final String label;
  final String shortLabel;
  _NavItem(this.icon, this.label, [String? short])
      : shortLabel = short ?? label;
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});
  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  final _navItems = [
    _NavItem(Icons.dashboard_rounded, 'Dashboard', 'Home'),
    _NavItem(Icons.inventory_2_rounded, 'Estoque', 'Estoque'),
    _NavItem(Icons.assignment_rounded, 'Requisições', 'Req.'),
    _NavItem(Icons.shopping_cart_rounded, 'Compras', 'Compras'),
    _NavItem(Icons.point_of_sale_rounded, 'Fiscal / Vendas', 'Vendas'),
    _NavItem(Icons.settings_rounded, 'Cadastros', 'Config'),
  ];

  Widget _buildScreen(int i) {
    switch (i) {
      case 0:
        return const DashboardScreen();
      case 1:
        return const EstoqueScreen();
      case 2:
        return const RequisicoesScreen();
      case 3:
        return const ComprasScreen();
      case 4:
        return const FiscalScreen();
      case 5:
        return const CadastrosScreen();
      default:
        return const DashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);
    return mobile ? _buildMobile(context) : _buildDesktop(context);
  }

  // ═══════════════════════════════════════════════════════════════
  //  DESKTOP — sidebar lateral
  // ═══════════════════════════════════════════════════════════════
  Widget _buildDesktop(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.usuarioLogado!;
    final empresa = state.empresaAtual!;
    final unidade = state.unidadeAtual!;
    final alertas = state.itensAbaixoMinimo.length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Row(children: [
        // Sidebar
        Container(
          width: 240,
          color: AppColors.surface,
          child: Column(children: [
            // Logo
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.bakery_dining_rounded,
                      color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
                Text('BakeryFood',
                    style: GoogleFonts.playfairDisplay(
                        color: AppColors.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
              ]),
            ),
            // Empresa / Unidade
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(empresa.nome,
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(unidade.nome,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11),
                        overflow: TextOverflow.ellipsis),
                  ]),
            ),
            const SizedBox(height: 16),
            // Nav items
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _navItems.length,
                itemBuilder: (ctx, i) {
                  final item = _navItems[i];
                  final sel = _selectedIndex == i;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _selectedIndex = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppColors.primary.withOpacity(0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: sel
                                  ? AppColors.primary.withOpacity(0.3)
                                  : Colors.transparent),
                        ),
                        child: Row(children: [
                          Icon(item.icon,
                              color:
                                  sel ? AppColors.primary : AppColors.textMuted,
                              size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Text(item.label,
                                  style: TextStyle(
                                      color: sel
                                          ? AppColors.primary
                                          : AppColors.textSecondary,
                                      fontSize: 13,
                                      fontWeight: sel
                                          ? FontWeight.w600
                                          : FontWeight.normal))),
                          if (i == 1 && alertas > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                  color: AppColors.warning,
                                  borderRadius: BorderRadius.circular(10)),
                              child: Text('$alertas',
                                  style: const TextStyle(
                                      color: Colors.black87,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700)),
                            ),
                        ]),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Usuário + logout
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border))),
              child: Row(children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primary.withOpacity(0.2),
                  child: Text(user.nome.substring(0, 1),
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(user.nome.split(' ').first,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                      Text(user.perfilLabel,
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 11)),
                    ])),
                IconButton(
                  icon: const Icon(Icons.logout_rounded,
                      color: AppColors.textMuted, size: 18),
                  tooltip: 'Sair',
                  onPressed: state.logout,
                ),
              ]),
            ),
          ]),
        ),
        // Conteúdo
        Expanded(child: _buildScreen(_selectedIndex)),
      ]),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  MOBILE — bottom navigation bar + drawer de usuário
  // ═══════════════════════════════════════════════════════════════
  Widget _buildMobile(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.usuarioLogado!;
    final empresa = state.empresaAtual!;
    final unidade = state.unidadeAtual!;
    final alertas = state.itensAbaixoMinimo.length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.bakery_dining_rounded,
                color: AppColors.primary, size: 20),
          ),
        ),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_navItems[_selectedIndex].label,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
          Text('${empresa.nome} · ${unidade.nome}',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
              overflow: TextOverflow.ellipsis),
        ]),
        actions: [
          // Badge alertas
          if (alertas > 0)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.warning_amber_rounded,
                        color: AppColors.warning),
                    onPressed: () => setState(() => _selectedIndex = 1),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                          color: AppColors.danger, shape: BoxShape.circle),
                      child: Center(
                          child: Text('$alertas',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700))),
                    ),
                  ),
                ],
              ),
            ),
          // Avatar + menu
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => _showUserBottomSheet(context, state),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.primary.withOpacity(0.2),
                child: Text(user.nome.substring(0, 1),
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
              ),
            ),
          ),
        ],
      ),
      body: _buildScreen(_selectedIndex),
      // Bottom Navigation
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(_navItems.length, (i) {
                final item = _navItems[i];
                final sel = _selectedIndex == i;
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedIndex = i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(item.icon,
                                color: sel
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                                size: 22),
                            // badge estoque
                            if (i == 1 && alertas > 0)
                              Positioned(
                                top: -4,
                                right: -6,
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: const BoxDecoration(
                                      color: AppColors.warning,
                                      shape: BoxShape.circle),
                                  child: Center(
                                      child: Text('$alertas',
                                          style: const TextStyle(
                                              color: Colors.black87,
                                              fontSize: 8,
                                              fontWeight: FontWeight.w700))),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(item.shortLabel,
                            style: TextStyle(
                              color:
                                  sel ? AppColors.primary : AppColors.textMuted,
                              fontSize: 9,
                              fontWeight:
                                  sel ? FontWeight.w700 : FontWeight.normal,
                            )),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  void _showUserBottomSheet(BuildContext context, AppState state) {
    final user = state.usuarioLogado!;
    final empresa = state.empresaAtual!;
    final unidade = state.unidadeAtual!;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Handle
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          // Avatar + nome
          Row(children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withOpacity(0.2),
              child: Text(user.nome.substring(0, 1),
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 20)),
            ),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(user.nome,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
                  Text(user.perfilLabel,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 12)),
                ])),
          ]),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Icon(Icons.business_rounded,
                  color: AppColors.textMuted, size: 16),
              const SizedBox(width: 8),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(empresa.nome,
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    Text(unidade.nome,
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 11)),
                  ])),
            ]),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Sair do sistema'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(context);
                state.logout();
              },
            ),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}
