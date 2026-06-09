import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/controllers/alimentoscontroller.dart';
import 'package:provider/provider.dart';
import 'package:flutter_control_estoque/controllers/movimentacoescontroller.dart';
import 'package:flutter_control_estoque/models/movimentacoes_model.dart';
import 'package:flutter_control_estoque/config/app_config.dart';

class MovimentacaoPage extends StatefulWidget {
  const MovimentacaoPage({super.key});

  @override
  State<MovimentacaoPage> createState() => _MovimentacaoPageState();
}

class _MovimentacaoPageState extends State<MovimentacaoPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    Future.microtask(() {
      context.read<MovimentacaoController>().carregarMovimentacoes();
      context.read<AlimentoController>().carregarAlimentos();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MovimentacaoController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimentações'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Todas'),
            Tab(text: 'Entradas'),
            Tab(text: 'Saídas'),
          ],
        ),
      ),
      body: _buildBody(controller),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(MovimentacaoController controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.erro != null) {
      return Center(child: Text(controller.erro!));
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildLista(controller.movimentacoes),
        _buildLista(controller.entradas),
        _buildLista(controller.saidas),
      ],
    );
  }

  Widget _buildLista(List<MovimentacaoModel> lista) {
    if (lista.isEmpty) {
      return const Center(child: Text('Nenhuma movimentação encontrada.'));
    }

    return ListView.builder(
      itemCount: lista.length,
      itemBuilder: (context, index) {
        final item = lista[index];
        final isEntrada = item.tipo == 'entrada';

        return ListTile(
          leading: Icon(
            isEntrada ? Icons.arrow_downward : Icons.arrow_upward,
            color: isEntrada ? Colors.green : Colors.red,
          ),
          title: Text(item.alimentoNome),
          subtitle: Text(
            '${item.categoria} · '
            '${_formatarNumero(item.quantidade)} ${item.unidade}\n'
            '${item.usuarioNome} · ${_formatarData(item.data)}',
          ),
          isThreeLine: true,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isEntrada ? Colors.green[50] : Colors.red[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isEntrada ? Colors.green : Colors.red,
              ),
            ),
            child: Text(
              isEntrada ? 'Entrada' : 'Saída',
              style: TextStyle(
                color: isEntrada ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  // Formulário de nova movimentação
  void _abrirFormulario(BuildContext context) {
    final controller = context.read<MovimentacaoController>();
    final alimentoController = context.read<AlimentoController>();

    String tipoSelecionado = 'entrada';
    String? alimentoSelecionadoId;
    String? alimentoSelecionadoNome;
    final quantidadeController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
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
              const Text(
                'Nova Movimentação',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Tipo — entrada ou saída
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'entrada',
                    label: Text('Entrada'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                  ButtonSegment(
                    value: 'saida',
                    label: Text('Saída'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                ],
                selected: {tipoSelecionado},
                onSelectionChanged: (valor) {
                  setModalState(() => tipoSelecionado = valor.first);
                },
              ),
              const SizedBox(height: 16),

              // Dropdown de alimentos
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Alimento'),
                value: alimentoSelecionadoId,
                items: alimentoController.alimentos.map((a) {
                  return DropdownMenuItem(
                    value: a.id,
                    child: Text('${a.nome} (${a.unidade})'),
                  );
                }).toList(),
                onChanged: (id) {
                  setModalState(() {
                    alimentoSelecionadoId = id;
                    alimentoSelecionadoNome = alimentoController.alimentos
                        .firstWhere((a) => a.id == id)
                        .nome;
                  });
                },
              ),
              const SizedBox(height: 12),

              // Quantidade
              TextField(
                controller: quantidadeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantidade'),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: alimentoSelecionadoId == null
                    ? null // ← desabilita se não selecionou alimento
                    : () async {
                        final nova = MovimentacaoModel(
                          id: '',
                          tipo: tipoSelecionado,
                          escolaId: AppConfig.escolaId,
                          escolaNome: '',
                          alimentoId: alimentoSelecionadoId!,
                          alimentoNome: alimentoSelecionadoNome ?? '',
                          categoria: '',
                          unidade: '',
                          quantidade:
                              double.tryParse(quantidadeController.text) ?? 0,
                          data: DateTime.now(),
                          usuarioId: AppConfig.usuarioId,
                          usuarioNome: '',
                          createdAt: DateTime.now(),
                        );

                        final sucesso = await controller.registrar(nova);

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(sucesso
                                  ? 'Movimentação registrada!'
                                  : controller.erro ?? 'Erro ao registrar.'),
                              backgroundColor:
                                  sucesso ? Colors.green : Colors.red,
                            ),
                          );
                        }
                      },
                child: const Text('Registrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatarNumero(double valor) {
    return valor == valor.truncateToDouble()
        ? valor.toInt().toString()
        : valor.toString();
  }

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }
}
