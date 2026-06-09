import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_control_estoque/controllers/escolacontroller.dart';
import 'package:flutter_control_estoque/controllers/registro_alunoscontroller.dart';
import 'package:flutter_control_estoque/models/escolas_model.dart';

class EscolaPage extends StatefulWidget {
  const EscolaPage({super.key});

  @override
  State<EscolaPage> createState() => _EscolaPageState();
}

class _EscolaPageState extends State<EscolaPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<EscolaController>().carregarEscolas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EscolaController>();
    final temEscola = controller.escolas.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Escola')),
      body: _buildBody(controller),
      floatingActionButton: temEscola
          ? null
          : FloatingActionButton(
              onPressed: () => _abrirFormulario(context),
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget _buildBody(EscolaController controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.erro != null) {
      return Center(child: Text(controller.erro!));
    }

    if (controller.escolas.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.school_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Nenhuma escola cadastrada.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _abrirFormulario(context),
              icon: const Icon(Icons.add),
              label: const Text('Cadastrar escola'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: controller.escolas.length,
      itemBuilder: (context, index) {
        final escola = controller.escolas[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.school_outlined, color: Colors.blue),
            ),
            title: Text(
              escola.nome,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(escola.endereco),
            // ← clique abre os registros de alunos
            onTap: () => _abrirRegistros(escola),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _abrirFormulario(context, escola: escola),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmarDelecao(context, escola),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Abre os registros de alunos da escola
  void _abrirRegistros(EscolaModel escola) async {
    final registroController = context.read<RegistroAlunosController>();
    await registroController.carregarRegistros(escola.id);

    if (!mounted) return;

    showModalBottomSheet(
      context: this.context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(16),
          child: Consumer<RegistroAlunosController>(
            builder: (context, controller, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            escola.nome,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            escola.endereco,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    // Botão adicionar registro
                    IconButton(
                      onPressed: () => _abrirFormularioRegistro(
                        context,
                        escola,
                        controller,
                      ),
                      icon: const Icon(Icons.add_circle_outline),
                      tooltip: 'Novo registro',
                    ),
                  ],
                ),
                const Divider(height: 24),
                const Text(
                  'Registro de Alunos por Mês',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                if (controller.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (controller.registros.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Nenhum registro encontrado.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: controller.registros.length,
                      itemBuilder: (_, i) {
                        final registro = controller.registros[i];
                        return ListTile(
                          leading: const Icon(
                            Icons.people_outline,
                            color: Colors.blue,
                          ),
                          title: Text(
                            '${controller.nomeMes(registro.mes)} / ${registro.ano}',
                          ),
                          trailing: Text(
                            '${registro.quantidadeAlunos} alunos',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Formulário de novo registro de alunos
  void _abrirFormularioRegistro(
    BuildContext context,
    EscolaModel escola,
    RegistroAlunosController registroController,
  ) {
    final quantidadeController = TextEditingController();
    int mesSelecionado = DateTime.now().month;
    int anoSelecionado = DateTime.now().year;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Registrar Alunos'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Seletor de mês
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Mês'),
                value: mesSelecionado,
                items: List.generate(12, (i) => i + 1).map((mes) {
                  return DropdownMenuItem(
                    value: mes,
                    child: Text(registroController.nomeMes(mes)),
                  );
                }).toList(),
                onChanged: (v) =>
                    setDialogState(() => mesSelecionado = v ?? mesSelecionado),
              ),
              const SizedBox(height: 12),

              // Seletor de ano
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Ano'),
                value: anoSelecionado,
                items: [2024, 2025, 2026, 2027].map((ano) {
                  return DropdownMenuItem(
                    value: ano,
                    child: Text(ano.toString()),
                  );
                }).toList(),
                onChanged: (v) =>
                    setDialogState(() => anoSelecionado = v ?? anoSelecionado),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: quantidadeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantidade de alunos',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () async {
                final quantidade =
                    int.tryParse(quantidadeController.text) ?? 0;

                final sucesso = await registroController.salvar(
                  escolaId:         escola.id,
                  mes:              mesSelecionado,
                  ano:              anoSelecionado,
                  quantidadeAlunos: quantidade,
                );

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(sucesso
                          ? 'Registro salvo!'
                          : registroController.erro ?? 'Erro ao salvar.'),
                      backgroundColor: sucesso ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  // Formulário de criar/editar escola
  void _abrirFormulario(BuildContext context, {EscolaModel? escola}) {
  final nomeController = TextEditingController(text: escola?.nome ?? '');
  final enderecoController = TextEditingController(
    text: escola?.endereco ?? '',
  );
  final controller = context.read<EscolaController>();
  final isEdicao = escola != null;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isEdicao ? 'Editar Escola' : 'Nova Escola',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: nomeController,
            decoration: const InputDecoration(labelText: 'Nome da escola'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: enderecoController,
            decoration: const InputDecoration(labelText: 'Endereço'),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              final nova = EscolaModel(
                id:        escola?.id ?? '',
                nome:      nomeController.text,
                endereco:  enderecoController.text,
                createdAt: escola?.createdAt ?? DateTime.now(),
              );

              bool sucesso;
              if (isEdicao) {
                sucesso = await controller.editar(escola.id, nova);
              } else {
                sucesso = await controller.criar(nova);
              }

              if (!mounted) return;
              Navigator.pop(this.context);

              if (sucesso) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isEdicao ? 'Escola atualizada!' : 'Escola cadastrada!',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );

                // ← após criar, abre automaticamente o registro de alunos
                if (!isEdicao) {
                  final novaEscola = controller.escolas.last;
                  _abrirRegistros(novaEscola);
                }

              } else {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(controller.erro ?? 'Erro ao salvar.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text(isEdicao ? 'Salvar alterações' : 'Cadastrar'),
          ),
        ],
      ),
    ),
  );
}

  // Confirmação de exclusão
  void _confirmarDelecao(BuildContext context, EscolaModel escola) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text('Deseja excluir "${escola.nome}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final controller = context.read<EscolaController>();
              final sucesso = await controller.deletar(escola.id);
              if (mounted) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(sucesso
                        ? 'Escola excluída!'
                        : controller.erro ?? 'Erro ao excluir.'),
                    backgroundColor: sucesso ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'Excluir',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}