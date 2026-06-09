import 'package:flutter/material.dart';
import '../controllers/RefeicaoController.dart';
import '../Models/RefeicaoModel.dart';

class RefeicoesPage extends StatefulWidget {
  const RefeicoesPage({super.key});

  @override
  State<RefeicoesPage> createState() => _RefeicoesPageState();
}

class _RefeicoesPageState extends State<RefeicoesPage> {
  final RefeicaoController controller = RefeicaoController();

  // Busca
  final TextEditingController pesquisaController = TextEditingController();
  String tipoPesquisa = 'Nome';

  // ===== Paleta (igual EscolaView) =====
  static const Color bg = Color(0xFFF6F7F7);
  static const Color surface = Colors.white;
  static const Color primary = Color(0xFF1F8E4D);
  static const Color primarySoft = Color(0xFFE6F6EC);

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);

  @override
  void dispose() {
    pesquisaController.dispose();
    super.dispose();
  }

  // ===== UI Helpers (replicando Escola/Preparação) =====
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

  InputDecoration _searchDecoration() {
    return InputDecoration(
      hintText: 'Buscar refeição...',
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

  InputDecoration _fieldDecoration(String label,
      {IconData? icon, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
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

  // ===== Horário helpers =====
  DateTime? _parseHorarioHHmm(String hhmm) {
    try {
      final parts = hhmm.trim().split(':');
      if (parts.length != 2) return null;
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      if (h < 0 || h > 23 || m < 0 || m > 59) return null;
      return DateTime.now().copyWith(
        hour: h,
        minute: m,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      );
    } catch (_) {
      return null;
    }
  }

  String _formatHHmm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  List<Refeicao> _getListaFiltrada() {
    var refeicoes = controller.listarRefeicoes();
    final pesquisa = pesquisaController.text.trim();

    if (pesquisa.isNotEmpty) {
      if (tipoPesquisa == 'Nome') {
        refeicoes = refeicoes
            .where((r) => r.nome.toLowerCase().contains(pesquisa.toLowerCase()))
            .toList();
      } else if (tipoPesquisa == 'Descrição') {
        refeicoes = controller.filtrarPorDescricao(pesquisa);
      } else if (tipoPesquisa == 'Data') {
        try {
          final data = DateTime.parse(pesquisa); // yyyy-MM-dd
          refeicoes = controller.filtrarPorData(data);
        } catch (_) {}
      }
    }
    return refeicoes;
  }

  Future<void> _confirmarRemocao(Refeicao refeicao) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return AlertDialog(
          title: const Text('Excluir refeição?'),
          content: const Text('Essa ação não pode ser desfeita.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                setState(() => controller.removerRefeicao(refeicao.nome));
                Navigator.pop(context);
              },
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
  }

  // ===== BottomSheet (Add/Edit) — padrão EscolaView =====
  void _abrirForm({Refeicao? editar}) {
    final nomeCtrl = TextEditingController(text: editar?.nome ?? '');
    final descCtrl = TextEditingController(text: editar?.descricao ?? '');
    final horarioCtrl = TextEditingController(
      text: editar == null ? '' : _formatHHmm(editar.horario),
    );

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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            editar == null
                                ? 'Cadastrar refeição'
                                : 'Editar refeição',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancelar',
                              style: TextStyle(color: textSecondary)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: nomeCtrl,
                      decoration: _fieldDecoration('Nome',
                          icon: Icons.restaurant_rounded),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      decoration: _fieldDecoration('Descrição',
                          icon: Icons.notes_rounded),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: horarioCtrl,
                      keyboardType: TextInputType.datetime,
                      decoration: _fieldDecoration(
                        'Horário',
                        icon: Icons.schedule_rounded,
                        hint: 'HH:mm',
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          final nome = nomeCtrl.text.trim();
                          final desc = descCtrl.text.trim();
                          final horarioTxt = horarioCtrl.text.trim();

                          if (nome.isEmpty ||
                              desc.isEmpty ||
                              horarioTxt.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Preencha nome, descrição e horário.')),
                            );
                            return;
                          }

                          final dt = _parseHorarioHHmm(horarioTxt);
                          if (dt == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Horário inválido. Use HH:mm (ex.: 07:30).')),
                            );
                            return;
                          }

                          final nova = Refeicao(
                              nome: nome, descricao: desc, horario: dt);

                          setState(() {
                            if (editar == null) {
                              controller.adicionarRefeicao(nova);
                            } else {
                              controller.atualizarRefeicao(editar.nome, nova);
                            }
                          });

                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(editar == null
                                  ? 'Refeição cadastrada!'
                                  : 'Alterações salvas!'),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(
                          editar == null ? 'Cadastrar' : 'Salvar alterações',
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final refeicoes = _getListaFiltrada();
    final total = controller.listarRefeicoes().length;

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
                'Refeições',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$total refeições cadastradas',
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
            child: _AddButton(onPressed: () => _abrirForm()),
          ),
        ],
      ),
      body: SafeArea(
        child: _constrainedBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            children: [
              // Busca (exatamente como Escola/Preparação: chip + campo)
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
                      value: tipoPesquisa,
                      underline: const SizedBox.shrink(),
                      onChanged: (value) =>
                          setState(() => tipoPesquisa = value ?? 'Nome'),
                      items: const ['Nome', 'Descrição', 'Data']
                          .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: pesquisaController,
                      decoration: _searchDecoration(),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              if (tipoPesquisa == 'Data')
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Para Data, use formato: yyyy-MM-dd',
                    style: TextStyle(
                        fontSize: 12.5,
                        color: textSecondary,
                        fontWeight: FontWeight.w500),
                  ),
                ),

              const SizedBox(height: 16),

              // Lista (mesmo padrão: sem “sectionCard” extra, cards direto)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Refeições (${refeicoes.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                    ),
                  ),
                  if (refeicoes.isNotEmpty)
                    const Text(
                      'Toque para editar',
                      style: TextStyle(
                          fontSize: 13,
                          color: textSecondary,
                          fontWeight: FontWeight.w500),
                    ),
                ],
              ),
              const SizedBox(height: 10),

              if (refeicoes.isEmpty)
                const Text(
                  'Nenhuma refeição encontrada.',
                  style: TextStyle(
                      color: textSecondary, fontWeight: FontWeight.w600),
                )
              else
                ...refeicoes.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _RefeicaoListCard(
                      refeicao: r,
                      primary: primary,
                      primarySoft: primarySoft,
                      formatHHmm: _formatHHmm,
                      onTap: () => _abrirForm(editar: r),
                      onDelete: () => _confirmarRemocao(r),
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
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
      ),
    );
  }
}

class _RefeicaoListCard extends StatelessWidget {
  const _RefeicaoListCard({
    required this.refeicao,
    required this.primary,
    required this.primarySoft,
    required this.formatHHmm,
    required this.onTap,
    required this.onDelete,
  });

  final Refeicao refeicao;
  final Color primary;
  final Color primarySoft;
  final String Function(DateTime) formatHHmm;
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
        onLongPress:
            onDelete, // igual ao padrão “acessível” da Escola/Preparação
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
                child: Icon(Icons.restaurant_rounded, color: primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      refeicao.nome,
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
                        const Icon(Icons.schedule_rounded,
                            size: 15, color: textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          formatHHmm(refeicao.horario),
                          style: const TextStyle(
                            fontSize: 12.8,
                            fontWeight: FontWeight.w800,
                            color: textSecondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.notes_outlined,
                            size: 15, color: textSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            refeicao.descricao,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.8,
                              fontWeight: FontWeight.w600,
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
