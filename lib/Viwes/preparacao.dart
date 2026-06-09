import 'package:flutter/material.dart';
import '../controllers/PreparacaoController.dart';
import '../Models/PreparacaoModel.dart';

class PreparacaoView extends StatefulWidget {
  const PreparacaoView({super.key});

  @override
  State<PreparacaoView> createState() => _PreparacaoViewState();
}

class _PreparacaoViewState extends State<PreparacaoView> {
  final PreparacaoController _controller = PreparacaoController();
  final _formKey = GlobalKey<FormState>();

  // ===== Paleta (igual EscolaView) =====
  static const Color bg = Color(0xFFF6F7F7);
  static const Color surface = Colors.white;
  static const Color primary = Color(0xFF1F8E4D);
  static const Color primarySoft = Color(0xFFE6F6EC);

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);

  // ===== Controllers =====
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _pcLiquidoController = TextEditingController();
  final TextEditingController _pcBrutoController = TextEditingController();
  final TextEditingController _fcController = TextEditingController();
  final TextEditingController _fonteController = TextEditingController();
  final TextEditingController _grupoController = TextEditingController();
  final TextEditingController _pesquisaController = TextEditingController();

  // Dropdowns / filtros
  String? _itemSelecionado;
  String? _medidaSelecionada;
  String _tipoFiltro = 'Nome';

  // ✅ Itens / medidas (pode trocar depois por dados reais)
  // ⚠️ Importante: sem duplicados e com valores compatíveis com a edição
  final List<String> _itens = const ['Item 1', 'Item 2', 'Item 3', 'Batata'];
  final List<String> _medidas = const ['g', 'kg', 'ml', 'un'];

  List<Preparacao> _preparacoesFiltradas = [];

  @override
  void initState() {
    super.initState();
    _preparacoesFiltradas = _controller.listarPreparacoes();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _pcLiquidoController.dispose();
    _pcBrutoController.dispose();
    _fcController.dispose();
    _fonteController.dispose();
    _grupoController.dispose();
    _pesquisaController.dispose();
    super.dispose();
  }

  // ======= UI Helpers (replicando EscolaView) =======

  InputDecoration _searchDecoration() {
    return InputDecoration(
      hintText: 'Buscar preparação...',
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

  // ======= filtros =======

  void _filtrarPreparacoes(String query) {
    var filtradas = _controller.listarPreparacoes();
    final q = query.trim().toLowerCase();

    if (q.isNotEmpty) {
      if (_tipoFiltro == 'Nome') {
        filtradas =
            filtradas.where((p) => p.nome.toLowerCase().contains(q)).toList();
      } else if (_tipoFiltro == 'Grupo') {
        filtradas =
            filtradas.where((p) => p.grupo.toLowerCase().contains(q)).toList();
      } else if (_tipoFiltro == 'Item') {
        filtradas =
            filtradas.where((p) => p.item.toLowerCase().contains(q)).toList();
      }
    }

    setState(() => _preparacoesFiltradas = filtradas);
  }

  // ======= CRUD =======

  void _limparCampos() {
    setState(() {
      _nomeController.clear();
      _pcLiquidoController.clear();
      _pcBrutoController.clear();
      _fcController.clear();
      _fonteController.clear();
      _grupoController.clear();
      _pesquisaController.clear();
      _itemSelecionado = null;
      _medidaSelecionada = null;
      _tipoFiltro = 'Nome';
      _preparacoesFiltradas = _controller.listarPreparacoes();
    });
  }

  void _adicionarPreparacao() {
    if (!_formKey.currentState!.validate()) return;
    if (_itemSelecionado == null || _medidaSelecionada == null) return;

    final preparacao = Preparacao(
      nome: _nomeController.text.trim(),
      medida: _medidaSelecionada!,
      pcLiquido: double.parse(_pcLiquidoController.text.trim()),
      pcBruto: double.parse(_pcBrutoController.text.trim()),
      fc: int.parse(_fcController.text.trim()),
      fonteDeInformacoes: _fonteController.text.trim(),
      grupo: _grupoController.text.trim(),
      item: _itemSelecionado!,
    );

    final sucesso = _controller.adicionarPreparacao(preparacao);
    if (sucesso) {
      setState(() => _preparacoesFiltradas = _controller.listarPreparacoes());
      Navigator.pop(context); // fecha o modal
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preparação adicionada com sucesso!')),
      );
      _limparCampos();
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Erro"),
        content: const Text("Já existe uma preparação com esse nome."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarRemocao(Preparacao preparacao) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return AlertDialog(
          title: const Text('Excluir preparação?'),
          content: const Text('Essa ação não pode ser desfeita.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                _controller.removerPreparacao(preparacao.nome);
                setState(() =>
                    _preparacoesFiltradas = _controller.listarPreparacoes());
                Navigator.pop(context);
              },
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
  }

  // ✅ Correção: ao editar, garante setState e garante value válido no dropdown
  void _editarPreparacao(Preparacao p) {
    setState(() {
      _nomeController.text = p.nome;
      _pcLiquidoController.text = p.pcLiquido.toString();
      _pcBrutoController.text = p.pcBruto.toString();
      _fcController.text = p.fc.toString();
      _fonteController.text = p.fonteDeInformacoes;
      _grupoController.text = p.grupo;

      // Se o valor não existir na lista, zera (evita crash)
      final itensUnicos = _itens.toSet().toList();
      final medidasUnicas = _medidas.toSet().toList();

      _itemSelecionado = itensUnicos.contains(p.item) ? p.item : null;
      _medidaSelecionada = medidasUnicas.contains(p.medida) ? p.medida : null;
    });

    _abrirModalCadastroEdicao(isEdit: true, originalName: p.nome);
  }

  void _salvarEdicao(String originalName) {
    if (!_formKey.currentState!.validate()) return;
    if (_itemSelecionado == null || _medidaSelecionada == null) return;

    final nova = Preparacao(
      nome: _nomeController.text.trim(),
      medida: _medidaSelecionada!,
      pcLiquido: double.parse(_pcLiquidoController.text.trim()),
      pcBruto: double.parse(_pcBrutoController.text.trim()),
      fc: int.parse(_fcController.text.trim()),
      fonteDeInformacoes: _fonteController.text.trim(),
      grupo: _grupoController.text.trim(),
      item: _itemSelecionado!,
    );

    _controller.atualizarPreparacao(originalName, nova);
    setState(() => _preparacoesFiltradas = _controller.listarPreparacoes());
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alterações salvas!')),
    );
    _limparCampos();
  }

  // ======= Modal (igual padrão EscolaView) =======

  void _abrirModalCadastroEdicao({required bool isEdit, String? originalName}) {
    // ✅ Correção: garante listas sem duplicados
    final itensUnicos = _itens.toSet().toList();
    final medidasUnicas = _medidas.toSet().toList();

    // ✅ Correção: garante que value exista no items (senão null)
    final String? itemValue =
        (_itemSelecionado != null && itensUnicos.contains(_itemSelecionado))
            ? _itemSelecionado
            : null;

    final String? medidaValue =
        (_medidaSelecionada != null && medidasUnicas.contains(_medidaSelecionada))
            ? _medidaSelecionada
            : null;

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
                              isEdit ? 'Editar preparação' : 'Cadastrar preparação',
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
                        decoration: _fieldDecoration('Nome', icon: Icons.badge_rounded),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Campo obrigatório'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      // ✅ Dropdown Item - corrigido
                      DropdownButtonFormField<String>(
                        value: itemValue,
                        items: itensUnicos
                            .map((i) =>
                                DropdownMenuItem(value: i, child: Text(i)))
                            .toList(),
                        onChanged: (v) => setState(() => _itemSelecionado = v),
                        decoration:
                            _fieldDecoration('Item', icon: Icons.inventory_2_rounded),
                        validator: (v) => v == null ? 'Campo obrigatório' : null,
                      ),
                      const SizedBox(height: 12),

                      // ✅ Dropdown Medida - corrigido
                      DropdownButtonFormField<String>(
                        value: medidaValue,
                        items: medidasUnicas
                            .map((m) =>
                                DropdownMenuItem(value: m, child: Text(m)))
                            .toList(),
                        onChanged: (v) => setState(() => _medidaSelecionada = v),
                        decoration: _fieldDecoration('Medida',
                            icon: Icons.straighten_rounded),
                        validator: (v) => v == null ? 'Campo obrigatório' : null,
                      ),

                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _pcLiquidoController,
                              decoration: _fieldDecoration('PC Líquido',
                                  icon: Icons.water_drop_rounded),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Campo obrigatório';
                                if (double.tryParse(v.trim()) == null) return 'Valor inválido';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _pcBrutoController,
                              decoration: _fieldDecoration('PC Bruto',
                                  icon: Icons.scale_rounded),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Campo obrigatório';
                                if (double.tryParse(v.trim()) == null) return 'Valor inválido';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _fcController,
                        decoration: _fieldDecoration('FC',
                            icon: Icons.calculate_rounded),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Campo obrigatório';
                          if (int.tryParse(v.trim()) == null) return 'Valor inválido';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _fonteController,
                        decoration: _fieldDecoration('Fonte de Informações',
                            icon: Icons.info_outline_rounded),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Campo obrigatório'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _grupoController,
                        decoration:
                            _fieldDecoration('Grupo', icon: Icons.folder_rounded),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Campo obrigatório'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            if (isEdit) {
                              _salvarEdicao(originalName!);
                            } else {
                              _adicionarPreparacao();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            isEdit ? 'Salvar alterações' : 'Adicionar preparação',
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

  // ======= BUILD (replicando EscolaView) =======

  @override
  Widget build(BuildContext context) {
    final query = _pesquisaController.text.trim().toLowerCase();

    final preparacoes = _controller.listarPreparacoes().where((p) {
      if (query.isEmpty) return true;
      if (_tipoFiltro == 'Nome') return p.nome.toLowerCase().contains(query);
      if (_tipoFiltro == 'Grupo') return p.grupo.toLowerCase().contains(query);
      return p.item.toLowerCase().contains(query);
    }).toList();

    _preparacoesFiltradas = preparacoes;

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
                'Preparações',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${_preparacoesFiltradas.length} preparações cadastradas',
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: border),
                    ),
                    child: DropdownButton<String>(
                      value: _tipoFiltro,
                      underline: const SizedBox.shrink(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _tipoFiltro = value);
                      },
                      items: const ['Nome', 'Grupo', 'Item']
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _pesquisaController,
                      decoration: _searchDecoration(),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_preparacoesFiltradas.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: Text(
                    'Nenhuma preparação encontrada.',
                    style: TextStyle(
                        color: textSecondary, fontWeight: FontWeight.w600),
                  ),
                )
              else
                ..._preparacoesFiltradas.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _PreparacaoListCard(
                      preparacao: p,
                      onTap: () => _editarPreparacao(p),
                      onDelete: () => _confirmarRemocao(p),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
      ),
    );
  }
}

class _PreparacaoListCard extends StatelessWidget {
  const _PreparacaoListCard({
    required this.preparacao,
    required this.onTap,
    required this.onDelete,
    required this.primary,
    required this.primarySoft,
  });

  final Preparacao preparacao;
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
        onLongPress: onDelete,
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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.kitchen_rounded, color: primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      preparacao.nome,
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
                        const Icon(Icons.inventory_2_outlined,
                            size: 15, color: textSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            preparacao.item,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.8,
                              fontWeight: FontWeight.w600,
                              color: textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.folder_outlined,
                            size: 15, color: textSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            preparacao.grupo,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.8,
                              fontWeight: FontWeight.w700,
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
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
