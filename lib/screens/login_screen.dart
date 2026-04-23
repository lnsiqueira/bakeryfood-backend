// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/app_state.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _codCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();
  bool _erro = false;
  bool _obscure = true;

  void _login() {
    final ok = context
        .read<AppState>()
        .login(_codCtrl.text.trim(), _senhaCtrl.text.trim());
    if (!ok) setState(() => _erro = true);
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cardWidth = w < 500 ? w * 0.97 : 420.0;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
            child: Center(
              child: Container(
                width: cardWidth,
                padding: EdgeInsets.all(w < 500 ? 24 : 40),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 40,
                        spreadRadius: -10)
                  ],
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  // Logo
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20)),
                    child: const Icon(Icons.bakery_dining_rounded,
                        color: AppColors.primary, size: 36),
                  ),
                  const SizedBox(height: 16),
                  Text('BakeryFood',
                      style: GoogleFonts.playfairDisplay(
                          color: AppColors.primary,
                          fontSize: 26,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  const Text('Sistema de Gestão de Padarias',
                      style:
                          TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  const SizedBox(height: 28),

                  // Campos
                  TextField(
                    controller: _codCtrl,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Código do Usuário',
                      prefixIcon: Icon(Icons.person_outline,
                          color: AppColors.textMuted),
                      hintText: 'Ex: USR001',
                    ),
                    onSubmitted: (_) => _login(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _senhaCtrl,
                    obscureText: _obscure,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Senha',
                      prefixIcon: const Icon(Icons.lock_outline,
                          color: AppColors.textMuted),
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscure ? Icons.visibility_off : Icons.visibility,
                            color: AppColors.textMuted),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    onSubmitted: (_) => _login(),
                  ),

                  // Erro
                  if (_erro) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                          color: AppColors.danger.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.danger.withOpacity(0.3))),
                      child: const Row(children: [
                        Icon(Icons.error_outline,
                            color: AppColors.danger, size: 16),
                        SizedBox(width: 8),
                        Text('Usuário ou senha inválidos.',
                            style: TextStyle(
                                color: AppColors.danger, fontSize: 13)),
                      ]),
                    ),
                  ],
                  const SizedBox(height: 20),

                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                          onPressed: _login, child: const Text('Entrar'))),
                  const SizedBox(height: 16),

                  // Hint usuários
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(10)),
                    child: Column(children: [
                      const Text('Usuários de teste:',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 11)),
                      const SizedBox(height: 6),
                      for (final u in [
                        'USR001 — Confeiteiro',
                        'USR002 — Estoquista',
                        'USR003 — Gerente',
                        'USR004 — Compras'
                      ])
                        Text(u,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11)),
                      const SizedBox(height: 4),
                      const Text('Senha: 1234',
                          style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
