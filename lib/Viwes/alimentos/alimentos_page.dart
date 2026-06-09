import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_control_estoque/controllers/alimentoscontroller.dart';
import 'package:flutter_control_estoque/models/alimentos_model.dart';

class AlimentoPage extends StatefulWidget {
  const AlimentoPage({super.key});

  @override
  State<AlimentoPage> createState() => _AlimentoPageState();
}

class _AlimentoPageState extends State<AlimentoPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<AlimentoController>().carregarAlimentos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AlimentoController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Alimentos')),
      body: _buildBody(controller),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(AlimentoController controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.erro != null) {
      return Center(child: Text(controller.erro!));
    }

    if (controller.alimentos.isEmpty) {
      return const Center(child: Text('Nenhum alimento cadastrado.'));
    }

    return ListView.builder(
      itemCount: controller.alimentos.length,
      itemBuilder: (context, index) {
        final alimento = controller.alimentos[index];
        return ListTile(
          leading: const Icon(Icons.food_bank_outlined),
          title: Text(alimento.nome),
          subtitle: Text('${alimento.categoria} · ${alimento.unidade}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () => _abrirFormulario(context, alimento: alimento),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _confirmarDelecao(context, alimento),
              ),
            ],
          ),
        );
      },
    );
  }

  // Formulário de criar/editar
  void _abrirFormulario(BuildContext context, {AlimentosModel? alimento}) {
    final nomeController = TextEditingController(text: alimento?.nome ?? '');
    final unidadeController = TextEditingController(text: alimento?.unidade ?? '');
    final categoriaController = TextEditingController(text: alimento?.categoria ?? '');
    final controller = context.read<AlimentoController>();
    final isEdicao = alimento != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16, right: 16, top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEdicao ? 'Editar Alimento' : 'Novo Alimento',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nomeController,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: categoriaController,
              decoration: const InputDecoration(labelText: 'Categoria'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: unidadeController,
              decoration: const InputDecoration(labelText: 'Unidade (ex: KG, L, UN)'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final novo = AlimentosModel(
                  id:        alimento?.id ?? '',
                  nome:      nomeController.text,
                  unidade:   unidadeController.text,
                  categoria: categoriaController.text,
                  createdAt: alimento?.createdAt ?? DateTime.now(),
                );

                bool sucesso;
                if (isEdicao) {
                  sucesso = await controller.editar(alimento.id, novo);
                } else {
                  sucesso = await controller.criar(novo);
                }

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(sucesso
                          ? isEdicao ? 'Alimento atualizado!' : 'Alimento criado!'
                          : controller.erro ?? 'Erro ao salvar.'),
                      backgroundColor: sucesso ? Colors.green : Colors.red,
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
  void _confirmarDelecao(BuildContext context, AlimentosModel alimento) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text('Deseja excluir "${alimento.nome}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final controller = context.read<AlimentoController>();
              final sucesso = await controller.deletar(alimento.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(sucesso
                        ? 'Alimento excluído!'
                        : controller.erro ?? 'Erro ao excluir.'),
                    backgroundColor: sucesso ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}