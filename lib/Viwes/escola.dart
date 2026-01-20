import 'package:flutter/material.dart';
import '../Controllers/EscolaController.dart';
import '../Models/EscolaModel.dart';

class EscolaView extends StatefulWidget {
  @override
  State<EscolaView> createState() => _EscolaViewState();
}

class _EscolaViewState extends State<EscolaView> {
  final EscolaController _controller = EscolaController();

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _enderecoController = TextEditingController();
  final TextEditingController _telefoneController = TextEditingController();
  final TextEditingController _capacidadeController = TextEditingController();
  final TextEditingController _faixaIdadeController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();
  final TextEditingController _pesquisaController = TextEditingController();

  String? _periodoSelecionado;
  String? _modalidadeSelecionada;
  String? _referencialNutricionalSelecionado;
  int? _nRefeicoesSelecionado;

  int? _idEscolaAtualizar;

  final List<String> _periodos = ['Manhã', 'Tarde', 'Integral', 'Parcial'];
  final List<String> _modalidades = [
    'Creche',
    'Pré-escola',
    'Ensino Fundamental',
    'EJA'
  ];
  final List<String> _referenciaisNutricionais = ['20%', '25%', '30%', '35%'];
  final List<int> _nRefeicoes = [1, 2, 3, 4];

  // Cores (seguindo a imagem)
  static const Color bg = Color(0xFFF6F7F7);
  static const Color surface = Colors.white;
  static const Color primary = Color(0xFF1F8E4D);
  static const Color primarySoft = Color(0xFFE6F6EC);

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);

  @override
  void dispose() {
    _nomeController.dispose();
    _enderecoController.dispose();
    _telefoneController.dispose();
    _capacidadeController.dispose();
    _faixaIdadeController.dispose();
    _descricaoController.dispose();
    _pesquisaController.dispose();
    super.dispose();
  }

  // ======= CRUD =======

  void _limparCampos() {
    setState(() {
      _nomeController.clear();
      _enderecoController.clear();
      _telefoneController.clear();
      _capacidadeController.clear();
      _faixaIdadeController.clear();
      _descricaoController.clear();
      _periodoSelecionado = null;
      _modalidadeSelecionada = null;
      _referencialNutricionalSelecionado = null;
      _nRefeicoesSelecionado = null;
      _idEscolaAtualizar = null;
    });
  }

  void _editarEscola(Escola escola) {
    setState(() {
      _idEscolaAtualizar = escola.id;
      _nomeController.text = escola.nome;
      _enderecoController.text = escola.endereco;
      _telefoneController.text = escola.telefone;
      _capacidadeController.text = escola.capacidadeAlunos.toString();
      _faixaIdadeController.text = escola.faixaIdade;
      _periodoSelecionado = escola.periodo;
      _modalidadeSelecionada = escola.modalidade;
      _referencialNutricionalSelecionado = escola.referencialNutricional;
      _nRefeicoesSelecionado = escola.nRefeicoesOfertados;
      _descricaoController.text = escola.descricao;
    });
    _abrirModalCadastroEdicao(isEdit: true);
  }

  void _adicionarOuAtualizarEscola() {
    if (_formKey.currentState!.validate()) {
      final escola = Escola(
        id: _idEscolaAtualizar ?? DateTime.now().millisecondsSinceEpoch,
        nome: _nomeController.text.trim(),
        endereco: _enderecoController.text.trim(),
        telefone: _telefoneController.text.trim(),
        capacidadeAlunos: int.parse(_capacidadeController.text.trim()),
        faixaIdade: _faixaIdadeController.text.trim(),
        periodo: _periodoSelecionado!,
        nRefeicoesOfertados: _nRefeicoesSelecionado!,
        modalidade: _modalidadeSelecionada!,
        descricao: _descricaoController.text.trim(),
        referencialNutricional: _referencialNutricionalSelecionado!,
      );

      final bool isUpdate = _idEscolaAtualizar != null;

      if (isUpdate) {
        _controller.atualizarEscola(_idEscolaAtualizar!, escola);
      } else {
        _controller.adicionarEscola(escola);
      }

      Navigator.pop(context); // fecha o modal

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUpdate
                ? 'Escola atualizada com sucesso!'
                : 'Escola adicionada com sucesso!',
          ),
        ),
      );

      setState(() {
        _idEscolaAtualizar = null;
      });
      _limparCampos();
    }
  }

  void _removerEscola(int id) {
    _controller.removerEscola(id);
    setState(() {});
  }

  Future<void> _confirmarRemocao(int id) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return AlertDialog(
          title: const Text('Excluir escola?'),
          content: const Text('Essa ação não pode ser desfeita.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                _removerEscola(id);
                Navigator.pop(context);
              },
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
  }

  // ======= UI Helpers =======

  InputDecoration _searchDecoration() {
    return InputDecoration(
      hintText: 'Buscar escola...',
      hintStyle:
          const TextStyle(color: textSecondary, fontWeight: FontWeight.w500),
      prefixIcon: const Icon(Icons.search_rounded, color: textSecondary),
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border, width: 1.2),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: textSecondary),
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

  void _abrirModalCadastroEdicao({required bool isEdit}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 14,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: _constrainedBody(
              child: _sectionCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isEdit ? 'Editar escola' : 'Cadastrar escola',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _limparCampos();
                            },
                            child: const Text(
                              'Cancelar',
                              style: TextStyle(color: textSecondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _nomeController,
                        decoration: _fieldDecoration('Nome',
                            icon: Icons.home_work_rounded),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Campo obrigatório'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _enderecoController,
                        decoration: _fieldDecoration('Endereço',
                            icon: Icons.location_on_rounded),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Campo obrigatório'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _telefoneController,
                        decoration: _fieldDecoration('Telefone',
                            icon: Icons.phone_rounded),
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Campo obrigatório';
                          }
                          if (!RegExp(r'^\d{10,11}$').hasMatch(value.trim())) {
                            return 'Telefone inválido (10–11 dígitos)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _capacidadeController,
                              decoration: _fieldDecoration('Capacidade',
                                  icon: Icons.people_alt_rounded),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Campo obrigatório';
                                }
                                if (int.tryParse(v.trim()) == null) {
                                  return 'Capacidade inválida';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _faixaIdadeController,
                              decoration: _fieldDecoration('Faixa de idade',
                                  icon: Icons.cake_rounded),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Campo obrigatório'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _periodoSelecionado,
                        items: _periodos
                            .map((p) =>
                                DropdownMenuItem(value: p, child: Text(p)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _periodoSelecionado = v),
                        decoration: _fieldDecoration('Período',
                            icon: Icons.schedule_rounded),
                        validator: (v) =>
                            v == null ? 'Campo obrigatório' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _modalidadeSelecionada,
                        items: _modalidades
                            .map((m) =>
                                DropdownMenuItem(value: m, child: Text(m)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _modalidadeSelecionada = v),
                        decoration: _fieldDecoration('Modalidade',
                            icon: Icons.class_rounded),
                        validator: (v) =>
                            v == null ? 'Campo obrigatório' : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _referencialNutricionalSelecionado,
                              items: _referenciaisNutricionais
                                  .map((r) => DropdownMenuItem(
                                      value: r, child: Text(r)))
                                  .toList(),
                              onChanged: (v) => setState(
                                  () => _referencialNutricionalSelecionado = v),
                              decoration: _fieldDecoration('Referencial',
                                  icon: Icons.percent_rounded),
                              validator: (v) =>
                                  v == null ? 'Obrigatório' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _nRefeicoesSelecionado,
                              items: _nRefeicoes
                                  .map((n) => DropdownMenuItem(
                                      value: n, child: Text('$n')))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _nRefeicoesSelecionado = v),
                              decoration: _fieldDecoration('Nº refeições',
                                  icon: Icons.restaurant_rounded),
                              validator: (v) =>
                                  v == null ? 'Obrigatório' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descricaoController,
                        decoration: _fieldDecoration('Descrição',
                            icon: Icons.notes_rounded),
                        maxLines: 2,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Campo obrigatório'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _adicionarOuAtualizarEscola,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            isEdit ? 'Salvar alterações' : 'Adicionar escola',
                            style: const TextStyle(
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
            ),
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

  // ======= BUILD =======

  @override
  Widget build(BuildContext context) {
    final query = _pesquisaController.text.trim().toLowerCase();

    final escolas = _controller
        .listarEscolas()
        .where((e) => e.nome.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        toolbarHeight: 76,
        automaticallyImplyLeading: false,
        leadingWidth: 56, // garante “bem pra esquerda”
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: textPrimary),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Voltar',
          ),
        ),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Escolas',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${escolas.length} instituições cadastradas',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: _AddButton(
              onPressed: () {
                _limparCampos();
                _abrirModalCadastroEdicao(isEdit: false);
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _constrainedBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            children: [
              // Busca
              TextField(
                controller: _pesquisaController,
                decoration: _searchDecoration(),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              if (escolas.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: Text(
                    'Nenhuma escola encontrada.',
                    style: TextStyle(
                        color: textSecondary, fontWeight: FontWeight.w600),
                  ),
                )
              else
                ...escolas.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _EscolaListCard(
                      escola: e,
                      onTap: () => _editarEscola(e),
                      onDelete: () => _confirmarRemocao(e.id),
                      primary: primary,
                      primarySoft: primarySoft,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});
  final VoidCallback onPressed;

  static const Color primary = Color(0xFF1F8E4D);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          padding: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
      ),
    );
  }
}

class _EscolaListCard extends StatelessWidget {
  const _EscolaListCard({
    required this.escola,
    required this.onTap,
    required this.onDelete,
    required this.primary,
    required this.primarySoft,
  });

  final Escola escola;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  final Color primary;
  final Color primarySoft;

  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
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
          child: Row(
            children: [
              // Badge do ícone
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.home_work_rounded, color: primary, size: 22),
              ),
              const SizedBox(width: 12),

              // Textos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      escola.nome,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 15, color: textSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            escola.endereco,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.8,
                              fontWeight: FontWeight.w600,
                              color: textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.groups_2_outlined,
                            size: 15, color: textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          '${escola.capacidadeAlunos}',
                          style: const TextStyle(
                            fontSize: 12.8,
                            fontWeight: FontWeight.w700,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Chevron
              Icon(Icons.chevron_right_rounded, color: primary, size: 26),

              // (opcional) remover - no mock não aparece, mas deixei acessível no long press
            ],
          ),
        ),
      ),
    );
  }
}
