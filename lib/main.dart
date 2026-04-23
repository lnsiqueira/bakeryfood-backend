// lib/main.dart
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'data/app_state.dart';
import 'screens/login_screen.dart';
import 'screens/main_scaffold.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR', null);
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..carregarDados(),
      child: const PadariaSysApp(),
    ),
  );
}

class PadariaSysApp extends StatelessWidget {
  const PadariaSysApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BakeryFood',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const _AppRoot(),
    );
  }
}

class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (!state.carregado) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F1117),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bakery_dining_rounded,
                  color: Color(0xFFE8A838), size: 56),
              SizedBox(height: 20),
              CircularProgressIndicator(color: Color(0xFFE8A838)),
              SizedBox(height: 16),
              Text('Carregando PadariaSys...',
                  style: TextStyle(color: Color(0xFF9499B2), fontSize: 14)),
            ],
          ),
        ),
      );
    }

    if (state.usuarioLogado == null) {
      return const LoginScreen();
    }

    return const MainScaffold();
  }
}
