import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/controllers/escolacontroller.dart';
import 'package:flutter_control_estoque/models/escolas_model.dart';
import 'package:provider/provider.dart';
import 'package:flutter_control_estoque/controllers/auth_controller.dart';
import 'package:flutter_control_estoque/controllers/usuario_controller.dart';
import 'package:flutter_control_estoque/viwes/HomeViwes.dart';

class PrimeiroAcessoPage extends StatefulWidget {
  const PrimeiroAcessoPage({super.key});

  @override
  State<PrimeiroAcessoPage> createState() => _PrimeiroAcessoPageState();
}

class _PrimeiroAcessoPageState extends State<PrimeiroAcessoPage> {
  final _pageController = PageController();
  int _paginaAtual = 0;

  // Campos escola
  final _nomeEscolaController = TextEditingController();
  final _enderecoEscolaController = TextEditingController();

  // Campos admin
  final _nomeAdminController = TextEditingController();
  final _emailAdminController = TextEditingController();
  final _senhaAdminController = TextEditingController();
  bool _senhaVisivel = false;

  String? _escolaId;
  bool _isLoading = false;
  String? _erro;

  @override
  void dispose() {
    _pageController.dispose();
    _nomeEscolaController.dispose();
    _enderecoEscolaController.dispose();
    _nomeAdminController.dispose();
    _emailAdminController.dispose();
    _senhaAdminController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F7),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.eco_rounded,
                    size: 48,
                    color: Color(0xFF1F8E4D),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Configuração Inicial',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _paginaAtual == 0
                        ? 'Passo 1 de 2 — Dados da escola'
                        : 'Passo 2 de 2 — Dados do administrador',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Indicador de progresso
                  LinearProgressIndicator(
                    value: _paginaAtual == 0 ? 0.5 : 1.0,
                    backgroundColor: Colors.grey.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation(
                      Color(0xFF1F8E4D),
                    ),
                    borderRadius: BorderRadius.circular(8),
                    minHeight: 6,
                  ),
                ],
              ),
            ),

            // Páginas
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _paginaAtual = i),
                children: [
                  _buildPaginaEscola(),
                  _buildPaginaAdmin(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Passo 1 — Escola
  Widget _buildPaginaEscola() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Cadastre a escola',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Essa será a escola principal do sistema.',
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 24),

          TextField(
            controller: _nomeEscolaController,
            decoration: InputDecoration(
              labelText: 'Nome da escola',
              prefixIcon: const Icon(Icons.school_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _enderecoEscolaController,
            decoration: InputDecoration(
              labelText: 'Endereço',
              prefixIcon: const Icon(Icons.location_on_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 32),

          if (_erro != null)
            _buildErro(),

          SizedBox(
            height: 48,
            child: ElevatedButton(
              style: _buttonStyle(),
              onPressed: _isLoading ? null : _criarEscola,
              child: _isLoading
                  ? _loadingIndicator()
                  : const Text(
                      'Próximo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // Passo 2 — Admin
  Widget _buildPaginaAdmin() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Crie o administrador',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Esse será o primeiro usuário do sistema.',
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 24),

          TextField(
            controller: _nomeAdminController,
            decoration: InputDecoration(
              labelText: 'Nome completo',
              prefixIcon: const Icon(Icons.person_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _emailAdminController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _senhaAdminController,
            obscureText: !_senhaVisivel,
            decoration: InputDecoration(
              labelText: 'Senha',
              prefixIcon: const Icon(Icons.lock_outlined),
              suffixIcon: IconButton(
                icon: Icon(
                  _senhaVisivel ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () =>
                    setState(() => _senhaVisivel = !_senhaVisivel),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 32),

          if (_erro != null)
            _buildErro(),

          SizedBox(
            height: 48,
            child: ElevatedButton(
              style: _buttonStyle(),
              onPressed: _isLoading ? null : _criarAdminEFazerLogin,
              child: _isLoading
                  ? _loadingIndicator()
                  : const Text(
                      'Concluir configuração',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),

          TextButton(
            onPressed: _isLoading
                ? null
                : () {
                    setState(() => _erro = null);
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
            child: const Text('Voltar'),
          ),
        ],
      ),
    );
  }

  // Cria escola e avança para passo 2
  Future<void> _criarEscola() async {
    if (_nomeEscolaController.text.isEmpty ||
        _enderecoEscolaController.text.isEmpty) {
      setState(() => _erro = 'Preencha todos os campos.');
      return;
    }

    setState(() { _isLoading = true; _erro = null; });

    try {
      final escolaController = context.read<EscolaController>();
      final nova = EscolaModel(
        id:        '',
        nome:      _nomeEscolaController.text,
        endereco:  _enderecoEscolaController.text,
        createdAt: DateTime.now(),
      );

      final sucesso = await escolaController.criar(nova);

      if (!sucesso) {
        setState(() => _erro = escolaController.erro ?? 'Erro ao criar escola.');
        return;
      }

      // Salva o ID da escola criada
      _escolaId = escolaController.escolas.last.id;

      // Avança para o passo 2
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Cria admin e faz login automático
  Future<void> _criarAdminEFazerLogin() async {
    if (_nomeAdminController.text.isEmpty ||
        _emailAdminController.text.isEmpty ||
        _senhaAdminController.text.isEmpty) {
      setState(() => _erro = 'Preencha todos os campos.');
      return;
    }

    if (_escolaId == null) {
      setState(() => _erro = 'Erro interno. Volte e cadastre a escola.');
      return;
    }

    setState(() { _isLoading = true; _erro = null; });

    try {
      final usuarioController = context.read<UsuarioController>();
      final authController = context.read<AuthController>();

      // Cria o admin vinculado à escola
      final sucesso = await usuarioController.criar(
        nome:      _nomeAdminController.text,
        email:     _emailAdminController.text,
        senha:     _senhaAdminController.text,
        tipo:      'admin',
        escolaId:  _escolaId!,
      );

      if (!sucesso) {
        setState(() => _erro = usuarioController.erro ?? 'Erro ao criar usuário.');
        return;
      }

      // Login automático
      final logado = await authController.login(
        _emailAdminController.text.trim(),
        _senhaAdminController.text,
      );

      if (!logado) {
        setState(() => _erro = authController.erro ?? 'Erro ao fazer login.');
        return;
      }

      // Vai para HomeViews
      if (mounted) {
        Navigator.of(this.context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeViews()),
        );
      }

    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildErro() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          _erro!,
          style: const TextStyle(color: Colors.red),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF1F8E4D),
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _loadingIndicator() {
    return const SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: Colors.white,
      ),
    );
  }
}