import 'package:flutter/material.dart';

class UsuarioScreen extends StatefulWidget {
  const UsuarioScreen({super.key});

  @override
  State<UsuarioScreen> createState() => _UsuarioScreenState();
}

class _UsuarioScreenState extends State<UsuarioScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nomeController = TextEditingController();
  final TextEditingController usuarioController = TextEditingController();
  final TextEditingController cpfController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController telefoneController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();
  final TextEditingController confirmarSenhaController =
      TextEditingController();

  String? profissaoSelecionada;
  String? escolaSelecionada;

  final List<String> profissoes = const [
    'Cozinheira',
    'Nutricionista',
    'Gestora'
  ];
  final List<String> escolas = const [
    'Escola A',
    'Escola B',
    'Escola C',
    'Escola D',
    'Escola E'
  ];

  // ===== Paleta (mesma do app) =====
  static const Color bg = Color(0xFFF6F7F7);
  static const Color surface = Colors.white;
  static const Color primary = Color(0xFF1F8E4D);
  static const Color primarySoft = Color(0xFFE6F6EC);

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);

  @override
  void dispose() {
    nomeController.dispose();
    usuarioController.dispose();
    cpfController.dispose();
    emailController.dispose();
    telefoneController.dispose();
    senhaController.dispose();
    confirmarSenhaController.dispose();
    super.dispose();
  }

  // ===== Helpers =====
  Widget _constrainedBody({required Widget child}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth >= 900 ? 980 : 99999;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: child,
          ),
        );
      },
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: child,
    );
  }

  InputDecoration _fieldDecoration(String label,
      {IconData? icon, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle:
          const TextStyle(color: textSecondary, fontWeight: FontWeight.w500),
      prefixIcon: icon == null ? null : Icon(icon, color: primary),
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primary, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
      ),
    );
  }

  String? _required(String? v) {
    if (v == null || v.trim().isEmpty) return 'Campo obrigatório';
    return null;
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    if (senhaController.text.trim() != confirmarSenhaController.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('As senhas não conferem.')),
      );
      return;
    }
    if (profissaoSelecionada == null || escolaSelecionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione profissão e escola.')),
      );
      return;
    }

    // TODO: sua lógica de salvar aqui
    // Ex.: u.cadastro(...)

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Usuário salvo com sucesso!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        toolbarHeight: 76,
        automaticallyImplyLeading: false,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: textPrimary),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Voltar',
          ),
        ),
        titleSpacing: 0,
        title: const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            'Usuários',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: textPrimary,
              letterSpacing: -0.2,
            ),
          ),
        ),
        actions: const [
          _SystemStatus(),
          SizedBox(width: 14),
        ],
      ),
      body: SafeArea(
        child: _constrainedBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            children: [
              const Text(
                'Cadastro de Usuário',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Preencha os dados para criar uma nova conta.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.35,
                  color: textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),
              _sectionCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dados pessoais',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: nomeController,
                        decoration:
                            _fieldDecoration('Nome', icon: Icons.badge_rounded),
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: usuarioController,
                        decoration: _fieldDecoration('Nome de usuário',
                            icon: Icons.person_rounded),
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: cpfController,
                              decoration: _fieldDecoration('CPF',
                                  icon: Icons.credit_card_rounded,
                                  hint: 'Somente números'),
                              keyboardType: TextInputType.number,
                              validator: _required,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: telefoneController,
                              decoration: _fieldDecoration('Telefone',
                                  icon: Icons.phone_rounded,
                                  hint: 'DDD + número'),
                              keyboardType: TextInputType.phone,
                              validator: _required,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: emailController,
                        decoration: _fieldDecoration('Email',
                            icon: Icons.email_rounded),
                        keyboardType: TextInputType.emailAddress,
                        validator: _required,
                      ),
                      const SizedBox(height: 18),
                      const Divider(height: 1, color: border),
                      const SizedBox(height: 18),
                      const Text(
                        'Acesso',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: senhaController,
                              decoration: _fieldDecoration('Senha',
                                  icon: Icons.lock_rounded),
                              obscureText: true,
                              validator: _required,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: confirmarSenhaController,
                              decoration: _fieldDecoration('Confirmar senha',
                                  icon: Icons.lock_outline_rounded),
                              obscureText: true,
                              validator: _required,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Divider(height: 1, color: border),
                      const SizedBox(height: 18),
                      const Text(
                        'Vínculo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: profissaoSelecionada,
                        decoration: _fieldDecoration('Profissão',
                            icon: Icons.work_rounded),
                        items: profissoes
                            .map((p) =>
                                DropdownMenuItem(value: p, child: Text(p)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => profissaoSelecionada = v),
                        validator: (v) =>
                            v == null ? 'Campo obrigatório' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: escolaSelecionada,
                        decoration: _fieldDecoration('Escola onde trabalha',
                            icon: Icons.home_work_rounded),
                        items: escolas
                            .map((e) =>
                                DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (v) => setState(() => escolaSelecionada = v),
                        validator: (v) =>
                            v == null ? 'Campo obrigatório' : null,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _salvar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Salvar',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Desenvolvido para uma alimentação escolar saudável e equilibrada',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SystemStatus extends StatelessWidget {
  const _SystemStatus();

  static const Color textSecondary = Color(0xFF6B7280);
  static const Color ok = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        children: const [
          SizedBox(width: 6),
          _StatusDot(color: ok),
          SizedBox(width: 8),
          Text(
            'Sistema ativo',
            style: TextStyle(
              fontSize: 12.5,
              color: textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 6),
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
