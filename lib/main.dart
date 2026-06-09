import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/controllers/auth_controller.dart';
import 'package:flutter_control_estoque/controllers/escolacontroller.dart';
import 'package:flutter_control_estoque/controllers/compracontroller.dart';
import 'package:flutter_control_estoque/controllers/movimentacoescontroller.dart';
import 'package:flutter_control_estoque/controllers/relatoriocontroller.dart';
import 'package:flutter_control_estoque/controllers/usuario_controller.dart';
import 'package:flutter_control_estoque/services/auth_service.dart';
import 'package:flutter_control_estoque/viwes/HomeViwes.dart';
import 'package:flutter_control_estoque/services/alimento_service.dart';
import 'package:flutter_control_estoque/services/compras_service.dart';
import 'package:flutter_control_estoque/services/escolas_service.dart';
import 'package:flutter_control_estoque/services/movimentacoes_service.dart';
import 'package:flutter_control_estoque/services/relatorios_service.dart';
import 'package:flutter_control_estoque/services/usuario_service.dart';
import 'package:flutter_control_estoque/viwes/auth/login_page.dart';
import 'package:flutter_control_estoque/viwes/auth/primeiro_acesso_page.dart'; // ← novo
import 'package:provider/provider.dart';

import 'package:flutter_control_estoque/controllers/estoquecontroller.dart';
import 'package:flutter_control_estoque/services/estoque_service.dart';
import 'package:flutter_control_estoque/core/network/api_client.dart';
import 'package:flutter_control_estoque/controllers/alimentoscontroller.dart';
import 'package:flutter_control_estoque/controllers/registro_alunoscontroller.dart';
import 'package:flutter_control_estoque/services/registro_alunos_service.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>(
          create: (_) => AuthController(AuthService(ApiClient())),
        ),
        ChangeNotifierProvider<EstoqueController>(
          create: (_) => EstoqueController(
            EstoqueService(ApiClient()),
          ),
        ),
        ChangeNotifierProvider<AlimentoController>(
          create: (_) => AlimentoController(
            AlimentoService(ApiClient()),
          ),
        ),
        ChangeNotifierProvider<MovimentacaoController>(
          create: (_) => MovimentacaoController(
            MovimentacaoService(ApiClient()),
          ),
        ),
        ChangeNotifierProvider<CompraController>(
          create: (_) => CompraController(
            CompraService(ApiClient()),
          ),
        ),
        ChangeNotifierProvider<RelatorioController>(
          create: (_) => RelatorioController(
            RelatorioService(ApiClient()),
          ),
        ),
        ChangeNotifierProvider<EscolaController>(
          create: (_) => EscolaController(
            EscolaService(ApiClient()),
          ),
        ),
        ChangeNotifierProvider<RegistroAlunosController>(
          create: (_) => RegistroAlunosController(
            RegistroAlunosService(ApiClient()),
          ),
        ),
        ChangeNotifierProvider<UsuarioController>(
          create: (_) => UsuarioController(
            UsuarioService(ApiClient()),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<AuthController>().verificarSessao();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    // Verificando sessão
    if (auth.isVerificando) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Já logado → HomeViews
    if (auth.isLogado) return const HomeViews();

    // Sistema não configurado → Primeiro acesso
    if (!auth.isSistemaConfigurado) return const PrimeiroAcessoPage();

    // Sistema configurado mas sem sessão → Login
    return const LoginPage();
  }
}