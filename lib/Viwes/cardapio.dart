import 'package:flutter/material.dart';
import '../controllers/CardapioController.dart';
import '../models/CardapioModel.dart';

class CadastrarCardapio extends StatefulWidget {
  const CadastrarCardapio({super.key});

  @override
  State<CadastrarCardapio> createState() => _CadastrarCardapioState();
}

class _CadastrarCardapioState extends State<CadastrarCardapio> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nomeController = TextEditingController();
  final TextEditingController descricaoController = TextEditingController();
  final TextEditingController itemController = TextEditingController();
  final TextEditingController unidadeMedidaController = TextEditingController();
  final TextEditingController periodoController = TextEditingController();
  final TextEditingController pesquisaController = TextEditingController();

  final CardapioController cardapioController = CardapioController();

  Map<String, bool> diasSelecionados = {
    "Seg": false,
    "Ter": false,
    "Qua": false,
    "Qui": false,
    "Sex": false,
    "Sáb": false,
  };

  String? _escolaSelecionada;
  String? _modalidadeSelecionada;
  String? _tipoRefeicaoSelecionado;
  String? _tipoItemSelecionado;

  DateTimeRange? _selectedDateRange;

  List<Cardapio> cardapiosCadastrados = [];
  List<Cardapio> cardapiosVisiveis = [];

  Cardapio? _cardapioEditando;

  // ===== Paleta =====
  static const Color bg = Color(0xFFF6F7F7);
  static const Color surface = Colors.white;
  static const Color primary = Color(0xFF1F8E4D);
  static const Color primarySoft = Color(0xFFE6F6EC);

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);

  // ===== Listas base (Dropdown) =====
  final List<String> _escolas = <String>{
    'Escola Municipal Sol Nascente',
    'Escola São José',
    'Creche Pequeno Futuro',
    'Escola A',
    'Escola B',
    'Escola C',
  }.toList();

  final List<String> _modalidades = <String>{
    'Creche',
    'Pré-escola',
    'Fundamental',
    'EJA',
  }.toList();

  final List<String> _tiposRefeicao = <String>{
    'Desjejum',
    'Almoço',
    'Jantar',
    'Lanche',
    'Reforço',
  }.toList();

  final List<String> _tiposItem = <String>{
    'Alimento',
    'Preparação',
  }.toList();

  @override
  void initState() {
    super.initState();

    cardapiosCadastrados =
        List<Cardapio>.from(cardapioController.listarCardapios());
    cardapiosVisiveis = List<Cardapio>.from(cardapiosCadastrados);

    _sanitizarDropdowns();
  }

  void _sanitizarDropdowns() {
    _escolaSelecionada =
        _escolas.contains(_escolaSelecionada) ? _escolaSelecionada : null;
    _modalidadeSelecionada =
        _modalidades.contains(_modalidadeSelecionada) ? _modalidadeSelecionada : null;
    _tipoRefeicaoSelecionado =
        _tiposRefeicao.contains(_tipoRefeicaoSelecionado) ? _tipoRefeicaoSelecionado : null;
    _tipoItemSelecionado =
        _tiposItem.contains(_tipoItemSelecionado) ? _tipoItemSelecionado : null;
  }

  @override
  void dispose() {
    nomeController.dispose();
    descricaoController.dispose();
    itemController.dispose();
    unidadeMedidaController.dispose();
    periodoController.dispose();
    pesquisaController.dispose();
    super.dispose();
  }

  // ===== Layout helpers =====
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

  // ===== UI helpers =====
  InputDecoration _searchDecoration() {
    return InputDecoration(
      hintText: 'Buscar cardápio...',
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

  List<DropdownMenuItem<String>> _dropdownItems(List<String> values) {
    final unique = values.toSet().toList();
    return unique
        .map((v) => DropdownMenuItem<String>(value: v, child: Text(v)))
        .toList();
  }

  String? _safeValue(String? value, List<String> options) {
    if (value == null) return null;
    return options.toSet().contains(value) ? value : null;
  }

  // ===== Ações =====
  void _limparCampos() {
    nomeController.clear();
    descricaoController.clear();
    itemController.clear();
    unidadeMedidaController.clear();
    periodoController.clear();

    setState(() {
      diasSelecionados.updateAll((key, value) => false);
      _escolaSelecionada = null;
      _modalidadeSelecionada = null;
      _tipoRefeicaoSelecionado = null;
      _tipoItemSelecionado = null;
      _selectedDateRange = null;
      _cardapioEditando = null;
      _sanitizarDropdowns();
    });
  }

  void _iniciarEdicao(Cardapio cardapio) {
    setState(() {
      _cardapioEditando = cardapio;
      nomeController.text = cardapio.nome;
      descricaoController.text = cardapio.descricao;
      _escolaSelecionada = cardapio.escola;
      _modalidadeSelecionada = cardapio.modalidade;
      periodoController.text = cardapio.periodo;
      _tipoRefeicaoSelecionado = cardapio.tipoRefeicao;
      _tipoItemSelecionado = cardapio.tipoItem;
      itemController.text = cardapio.item;
      unidadeMedidaController.text = cardapio.unidadeMedida;
      diasSelecionados.updateAll(
        (key, value) => cardapio.diasSemana.contains(key),
      );

      _sanitizarDropdowns();
    });

    _abrirModalCadastroEdicao(isEdit: true);
  }

  void _filtrarLista(String query) {
    final q = query.trim().toLowerCase();
    final base = cardapiosCadastrados;

    setState(() {
      cardapiosVisiveis = q.isEmpty
          ? List.from(base)
          : base.where((c) => c.nome.toLowerCase().contains(q)).toList();
    });
  }

  Future<void> _confirmarExclusao(Cardapio cardapio) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        title: const Text('Excluir cardápio?'),
        content: Text('Tem certeza que deseja excluir "${cardapio.nome}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                cardapioController.removerCardapio(cardapio.nome);
                cardapiosCadastrados =
                    List.from(cardapioController.listarCardapios());
                cardapiosVisiveis = List.from(cardapiosCadastrados);
              });
              Navigator.pop(context);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  // ===== DateRange =====
  Future<void> _selecionarPeriodo(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialDateRange: _selectedDateRange ??
          DateTimeRange(
            start: DateTime.now(),
            end: DateTime.now().add(const Duration(days: 7)),
          ),
    );

    if (picked != null && picked.start != picked.end) {
      setState(() {
        _selectedDateRange = picked;
        periodoController.text =
            "${_formatarData(picked.start)} - ${_formatarData(picked.end)}";
      });
      _atualizarDiasSelecionados(picked);
    }
  }

  String _formatarData(DateTime data) => "${data.day}/${data.month}/${data.year}";

  void _atualizarDiasSelecionados(DateTimeRange range) {
    diasSelecionados.updateAll((key, value) => false);

    for (DateTime date = range.start;
        date.isBefore(range.end.add(const Duration(days: 1)));
        date = date.add(const Duration(days: 1))) {
      final diaSemana = _obterDiaSemana(date.weekday);
      if (diasSelecionados.containsKey(diaSemana)) {
        setState(() => diasSelecionados[diaSemana] = true);
      }
    }
  }

  String _obterDiaSemana(int weekday) {
    switch (weekday) {
      case 1:
        return "Seg";
      case 2:
        return "Ter";
      case 3:
        return "Qua";
      case 4:
        return "Qui";
      case 5:
        return "Sex";
      case 6:
        return "Sáb";
      case 7:
        return "Dom";
      default:
        return "";
    }
  }

  // ===== Salvar =====
  void _salvarCardapio() {
    final nome = nomeController.text.trim();
    final descricao = descricaoController.text.trim();
    final escola = _escolaSelecionada;
    final modalidade = _modalidadeSelecionada;
    final periodo = periodoController.text.trim();
    final tipoRefeicao = _tipoRefeicaoSelecionado;
    final tipoItem = _tipoItemSelecionado;
    final item = itemController.text.trim();
    final unidadeMedida = unidadeMedidaController.text.trim();

    String erro = '';
    if (nome.isEmpty) erro += '• O nome do cardápio não pode estar vazio.\n';
    if (descricao.isEmpty) erro += '• A descrição não pode estar vazia.\n';
    if (escola == null) erro += '• A escola deve ser selecionada.\n';
    if (modalidade == null) erro += '• A modalidade deve ser selecionada.\n';
    if (tipoRefeicao == null) erro += '• O tipo de refeição deve ser selecionado.\n';
    if (tipoItem == null) erro += '• O tipo de item deve ser selecionado.\n';
    if (item.isEmpty) erro += '• O item não pode estar vazio.\n';
    if (unidadeMedida.isEmpty) erro += '• A unidade de medida não pode estar vazia.\n';
    if (!diasSelecionados.containsValue(true)) {
      erro += '• Selecione pelo menos um dia da semana.\n';
    }

    if (erro.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
      return;
    }

    final diasAtivos = diasSelecionados.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    final cardapio = Cardapio(
      nome: nome,
      descricao: descricao,
      escola: escola!,
      modalidade: modalidade!,
      periodo: periodo,
      tipoRefeicao: tipoRefeicao!,
      tipoItem: tipoItem!,
      item: item,
      unidadeMedida: unidadeMedida,
      diasSemana: diasAtivos,
    );

    final wasEditing = _cardapioEditando != null;

    setState(() {
      if (wasEditing) {
        cardapioController.atualizarCardapio(_cardapioEditando!.nome, cardapio);
      } else {
        cardapioController.adicionarCardapio(cardapio);
      }

      cardapiosCadastrados = List.from(cardapioController.listarCardapios());
      cardapiosVisiveis = List.from(cardapiosCadastrados);
    });

    Navigator.pop(context);
    _limparCampos();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Cardápio ${cardapio.nome} ${wasEditing ? 'editado' : 'adicionado'} com sucesso!',
        ),
      ),
    );
  }

  // ===== BottomSheet (CORRIGIDO: COM SCROLL) =====
  void _abrirModalCadastroEdicao({required bool isEdit}) {
    _sanitizarDropdowns();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        final media = MediaQuery.of(context);

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 14,
              bottom: media.viewInsets.bottom + 16,
            ),
            child: _constrainedBody(
              child: _sectionCard(
                // ✅ LIMITA ALTURA + SCROLL => some o overflow
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: media.size.height * 0.85,
                  ),
                  child: SingleChildScrollView(
                    // ✅ deixa o scroll mais natural no bottomsheet
                    physics: const BouncingScrollPhysics(),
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
                                  isEdit ? 'Editar cardápio' : 'Cadastrar cardápio',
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
                            controller: nomeController,
                            decoration: _fieldDecoration(
                              'Nome do cardápio',
                              icon: Icons.menu_book_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: descricaoController,
                            decoration: _fieldDecoration(
                              'Descrição',
                              icon: Icons.notes_rounded,
                            ),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(
                            value: _safeValue(_escolaSelecionada, _escolas),
                            items: _dropdownItems(_escolas),
                            onChanged: (v) => setState(() => _escolaSelecionada = v),
                            decoration: _fieldDecoration(
                              'Escola',
                              icon: Icons.school_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(
                            value: _safeValue(_modalidadeSelecionada, _modalidades),
                            items: _dropdownItems(_modalidades),
                            onChanged: (v) =>
                                setState(() => _modalidadeSelecionada = v),
                            decoration: _fieldDecoration(
                              'Modalidade',
                              icon: Icons.class_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _safeValue(
                                    _tipoRefeicaoSelecionado,
                                    _tiposRefeicao,
                                  ),
                                  items: _dropdownItems(_tiposRefeicao),
                                  onChanged: (v) =>
                                      setState(() => _tipoRefeicaoSelecionado = v),
                                  decoration: _fieldDecoration(
                                    'Tipo de refeição',
                                    icon: Icons.restaurant_rounded,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _safeValue(_tipoItemSelecionado, _tiposItem),
                                  items: _dropdownItems(_tiposItem),
                                  onChanged: (v) =>
                                      setState(() => _tipoItemSelecionado = v),
                                  decoration: _fieldDecoration(
                                    'Tipo de item',
                                    icon: Icons.category_rounded,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          TextFormField(
                            controller: itemController,
                            decoration: _fieldDecoration(
                              'Item',
                              icon: Icons.fastfood_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextFormField(
                            controller: unidadeMedidaController,
                            decoration: _fieldDecoration(
                              'Unidade de medida',
                              icon: Icons.straighten_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),

                          GestureDetector(
                            onTap: () => _selecionarPeriodo(context),
                            child: AbsorbPointer(
                              child: TextFormField(
                                controller: periodoController,
                                decoration: _fieldDecoration(
                                  'Período',
                                  icon: Icons.date_range_rounded,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          const Text(
                            'Dias da semana',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: diasSelecionados.keys.map((dia) {
                              final selected = diasSelecionados[dia]!;
                              return ChoiceChip(
                                label: Text(dia),
                                selected: selected,
                                onSelected: (v) =>
                                    setState(() => diasSelecionados[dia] = v),
                                selectedColor: primary.withOpacity(0.15),
                                labelStyle: TextStyle(
                                  color: selected ? primary : textPrimary,
                                  fontWeight: FontWeight.w800,
                                ),
                                side: const BorderSide(color: border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                backgroundColor: surface,
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _salvarCardapio,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                isEdit ? 'Salvar alterações' : 'Adicionar cardápio',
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
            ),
          ),
        );
      },
    );
  }

  // ===== BUILD =====
  @override
  Widget build(BuildContext context) {
    final total = cardapiosCadastrados.length;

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
                'Cardápios',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$total cardápios cadastrados',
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
              TextField(
                controller: pesquisaController,
                decoration: _searchDecoration(),
                onChanged: _filtrarLista,
              ),
              const SizedBox(height: 16),
              if (cardapiosVisiveis.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: Text(
                    'Nenhum cardápio encontrado.',
                    style: TextStyle(
                      color: textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                ...cardapiosVisiveis.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _CardapioListCard(
                      cardapio: c,
                      primary: primary,
                      primarySoft: primarySoft,
                      onTap: () => _iniciarEdicao(c),
                      onDelete: () => _confirmarExclusao(c),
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

class _CardapioListCard extends StatelessWidget {
  const _CardapioListCard({
    required this.cardapio,
    required this.primary,
    required this.primarySoft,
    required this.onTap,
    required this.onDelete,
  });

  final Cardapio cardapio;
  final Color primary;
  final Color primarySoft;
  final VoidCallback onTap;
  final VoidCallback onDelete;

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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.restaurant_menu_rounded,
                  color: primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cardapio.nome,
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
                        const Icon(Icons.school_outlined,
                            size: 15, color: textSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            cardapio.escola,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.8,
                              fontWeight: FontWeight.w600,
                              color: textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.event_note_outlined,
                            size: 15, color: textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          '${cardapio.diasSemana.length} dias',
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
