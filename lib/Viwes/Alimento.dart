import 'package:flutter/material.dart';
import '../Controllers/AlimentosController.dart';
import '../Models/AlimentosModel.dart';

class AlimentosScreen extends StatefulWidget {
  @override
  State<AlimentosScreen> createState() => _AlimentosScreenState();
}

class _AlimentosScreenState extends State<AlimentosScreen> {
  final AlimentosController _controller = AlimentosController();

  // Form
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _grupoController = TextEditingController();
  final TextEditingController _fonteController = TextEditingController();
  final TextEditingController _medidaController = TextEditingController();
  final TextEditingController _precoController = TextEditingController();

  // Busca
  final TextEditingController _pesquisaController = TextEditingController();

  Alimentos? _alimentoEditando;
  List<Alimentos> _alimentosFiltrados = [];

  // ===== Paleta (igual padronização anterior) =====
  static const Color bg = Color(0xFFF6F7F7);
  static const Color surface = Colors.white;
  static const Color primary = Color(0xFF1F8E4D);
  static const Color primarySoft = Color(0xFFE6F6EC);

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);

  @override
  void initState() {
    super.initState();
    _alimentosFiltrados = _controller.listarAlimentos();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _grupoController.dispose();
    _fonteController.dispose();
    _medidaController.dispose();
    _precoController.dispose();
    _pesquisaController.dispose();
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

  InputDecoration _searchDecoration() {
    return InputDecoration(
      hintText: 'Buscar alimento...',
      hintStyle:
          const TextStyle(color: textSecondary, fontWeight: FontWeight.w600),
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

  void _limparCampos() {
    _nomeController.clear();
    _grupoController.clear();
    _fonteController.clear();
    _medidaController.clear();
    _precoController.clear();

    setState(() {
      _alimentoEditando = null;
    });
  }

  void _filtrarLista(String query) {
    final q = query.trim().toLowerCase();
    final base = _controller.listarAlimentos();

    setState(() {
      _alimentosFiltrados = q.isEmpty
          ? base
          : base
              .where((a) =>
                  a.nome.toLowerCase().contains(q) ||
                  a.grupo.toLowerCase().contains(q) ||
                  a.fonteDeInformacoes.toLowerCase().contains(q))
              .toList();
    });
  }

  void _mostrarMensagemErro(String mensagem) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Erro'),
        content: Text(mensagem),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _confirmarRemocao(String nome) async {
    return showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir alimento?'),
        content: Text('Tem certeza que deseja excluir "$nome"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              _removerAlimento(nome);
              Navigator.of(context).pop();
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  // ===== CRUD =====

  void _removerAlimento(String nome) {
    final sucesso = _controller.removerAlimento(nome);
    if (sucesso) {
      setState(() {
        _alimentosFiltrados = _controller.listarAlimentos();
      });
    }
  }

  void _preencherCamposParaEdicao(Alimentos alimento) {
    setState(() {
      _alimentoEditando = alimento;
      _nomeController.text = alimento.nome;
      _grupoController.text = alimento.grupo;
      _fonteController.text = alimento.fonteDeInformacoes;
      _medidaController.text = alimento.medidaBase.toString();
      _precoController.text = alimento.preco.toString();
    });
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final alimento = Alimentos(
      nome: _nomeController.text.trim(),
      grupo: _grupoController.text.trim(),
      fonteDeInformacoes: _fonteController.text.trim(),
      medidaBase: double.tryParse(_medidaController.text.trim()) ?? 0.0,
      preco: double.tryParse(_precoController.text.trim()) ?? 0.0,
    );

    final bool isEdit = _alimentoEditando != null;

    if (!isEdit) {
      final sucesso = _controller.adicionarAlimento(alimento);
      if (!sucesso) {
        _mostrarMensagemErro('Alimento já existe.');
        return;
      }
    } else {
      final sucesso =
          _controller.atualizarAlimento(_alimentoEditando!.nome, alimento);
      if (!sucesso) {
        _mostrarMensagemErro('Erro ao atualizar alimento.');
        return;
      }
    }

    setState(() {
      _alimentosFiltrados = _controller.listarAlimentos();
    });

    Navigator.pop(context); // fecha modal
    _limparCampos();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text(isEdit ? 'Alimento atualizado!' : 'Alimento adicionado!')),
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
                              isEdit ? 'Editar alimento' : 'Cadastrar alimento',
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
                            child: const Text('Cancelar',
                                style: TextStyle(color: textSecondary)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _nomeController,
                        decoration: _fieldDecoration('Nome',
                            icon: Icons.fastfood_rounded),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nome não pode ser vazio'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _grupoController,
                        decoration: _fieldDecoration('Grupo',
                            icon: Icons.folder_rounded),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Grupo não pode ser vazio'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _fonteController,
                        decoration: _fieldDecoration('Fonte de informações',
                            icon: Icons.info_outline_rounded),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Fonte não pode ser vazia'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _medidaController,
                              keyboardType: TextInputType.number,
                              decoration: _fieldDecoration('Medida base',
                                  icon: Icons.straighten_rounded),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Obrigatório';
                                }
                                if (double.tryParse(v.trim()) == null) {
                                  return 'Número inválido';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _precoController,
                              keyboardType: TextInputType.number,
                              decoration: _fieldDecoration('Preço',
                                  icon: Icons.attach_money_rounded),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Obrigatório';
                                }
                                if (double.tryParse(v.trim()) == null) {
                                  return 'Número inválido';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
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
                          child: Text(
                            isEdit ? 'Salvar alterações' : 'Adicionar alimento',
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

  // ===== BUILD =====

  @override
  Widget build(BuildContext context) {
    final total = _controller.listarAlimentos().length;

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
        title: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Alimentos',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$total itens cadastrados',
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
                onChanged: _filtrarLista,
              ),
              const SizedBox(height: 16),

              if (_alimentosFiltrados.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: Text(
                    'Nenhum alimento encontrado.',
                    style: TextStyle(
                      color: textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                ..._alimentosFiltrados.map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _AlimentoListCard(
                      alimento: a,
                      onTap: () {
                        _preencherCamposParaEdicao(a);
                        _abrirModalCadastroEdicao(isEdit: true);
                      },
                      onDelete: () => _confirmarRemocao(a.nome),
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

class _AlimentoListCard extends StatelessWidget {
  const _AlimentoListCard({
    required this.alimento,
    required this.onTap,
    required this.onDelete,
    required this.primary,
    required this.primarySoft,
  });

  final Alimentos alimento;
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
              // Badge ícone
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.fastfood_rounded, color: primary, size: 22),
              ),
              const SizedBox(width: 12),

              // Conteúdo
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alimento.nome,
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
                        const Icon(Icons.folder_outlined,
                            size: 15, color: textSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            alimento.grupo,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.8,
                              fontWeight: FontWeight.w600,
                              color: textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.attach_money_rounded,
                            size: 15, color: textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          alimento.preco.toStringAsFixed(2),
                          style: const TextStyle(
                            fontSize: 12.8,
                            fontWeight: FontWeight.w800,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Ações
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                color: Colors.redAccent,
                tooltip: 'Excluir',
              ),
              Icon(Icons.chevron_right_rounded, color: primary, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}
