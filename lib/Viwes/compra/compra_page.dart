import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_control_estoque/controllers/compracontroller.dart';
import 'package:flutter_control_estoque/controllers/alimentoscontroller.dart';
import 'package:flutter_control_estoque/models/compras_model.dart';

class CompraPage extends StatefulWidget {
  const CompraPage({super.key});

  @override
  State<CompraPage> createState() => _CompraPageState();
}

class _CompraPageState extends State<CompraPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<CompraController>().carregarCompras();
      context.read<AlimentoController>().carregarAlimentos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CompraController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Compras')),
      body: _buildBody(controller),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(CompraController controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.erro != null) {
      return Center(child: Text(controller.erro!));
    }

    if (controller.compras.isEmpty) {
      return const Center(child: Text('Nenhuma compra registrada.'));
    }

    final comprasPorMes = controller.comprasPorMes;

    return Column(
      children: [
        // Barra de progresso sutil ao buscar detalhe
        if (controller.isLoadingDetalhe) const LinearProgressIndicator(),

        Expanded(
          child: ListView.builder(
            itemCount: comprasPorMes.length,
            itemBuilder: (context, index) {
              final mes = comprasPorMes.keys.elementAt(index);
              final compras = comprasPorMes[mes]!;
              final total = compras.fold(
                0.0,
                (soma, c) => soma + c.valorTotal,
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cabeçalho do mês
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    color: Colors.grey[200],
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          mes,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Total: R\$ ${total.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),

                  // Compras do mês
                  ...compras.map(
                    (compra) => ListTile(
                      leading: const Icon(Icons.shopping_cart_outlined),
                      title: Text(
                        'R\$ ${compra.valorTotal.toStringAsFixed(2)}',
                      ),
                      subtitle: Text(
                        '${compra.usuarioNome} · ${_formatarData(compra.data)}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: controller.isLoadingDetalhe
                          ? null
                          : () => _abrirDetalhe(context, compra),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  // Detalhe da compra
  void _abrirDetalhe(BuildContext context, CompraModel compra) async {
    // Usa context do parâmetro só para o read (antes do await)
    final controller = context.read<CompraController>();

    await controller.buscarDetalhe(compra.id);

    // ✅ 'mounted' é do State — sempre válido após rebuild
    if (!mounted) return;

    if (controller.compraSelecionada == null) {
      // ✅ 'this.context' é o context atualizado do State
      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(
          content: Text(controller.erro ?? 'Erro ao carregar detalhe.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final detalhe = controller.compraSelecionada!;

    showModalBottomSheet(
      context: this.context, // ✅ context atualizado do State
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Compra — ${_formatarData(detalhe.data)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text('Responsável: ${detalhe.usuarioNome}'),
              Text(
                'Total: R\$ ${detalhe.valorTotal.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Divider(height: 24),
              const Text(
                'Itens',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: detalhe.itens.length,
                  itemBuilder: (_, i) {
                    final item = detalhe.itens[i];
                    final subtotal = item.quantidade * item.valorUnitario;
                    return ListTile(
                      title: Text(item.alimentoNome),
                      subtitle: Text(
                        '${_formatarNumero(item.quantidade)} un. '
                        '× R\$ ${item.valorUnitario.toStringAsFixed(2)}',
                      ),
                      trailing: Text(
                        'R\$ ${subtotal.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Formulário de nova compra
  void _abrirFormulario(BuildContext context) {
    final compraController = context.read<CompraController>();
    final alimentoController = context.read<AlimentoController>();
    final List<ItemCompraModel> itens = [];
    double valorRecebido = 0;
    DateTime dataSelecionada = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.8,
          builder: (_, scrollController) => Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Nova Compra',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Valor recebido
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Valor recebido no mês (R\$)',
                  ),
                  onChanged: (v) => valorRecebido = double.tryParse(v) ?? 0,
                ),
                const SizedBox(height: 12),

                // Itens adicionados
                const Text(
                  'Itens da compra',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                ...itens.map(
                  (item) => ListTile(
                    dense: true,
                    title: Text(item.alimentoNome),
                    subtitle: Text(
                      '${_formatarNumero(item.quantidade)} un. '
                      '× R\$ ${item.valorUnitario.toStringAsFixed(2)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.remove_circle,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        setModalState(() => itens.remove(item));
                      },
                    ),
                  ),
                ),

                // Botão adicionar item
                TextButton.icon(
                  onPressed: () => _adicionarItem(
                    context,
                    alimentoController,
                    itens,
                    setModalState,
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar item'),
                ),

                const SizedBox(height: 16),

                ElevatedButton(
                  onPressed: itens.isEmpty
                      ? null
                      : () async {
                          final sucesso = await compraController.criar(
                            data: dataSelecionada,
                            valorRecebido: valorRecebido,
                            itens: itens,
                          );

                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  sucesso
                                      ? 'Compra registrada!'
                                      : compraController.erro ??
                                          'Erro ao registrar.',
                                ),
                                backgroundColor:
                                    sucesso ? Colors.green : Colors.red,
                              ),
                            );
                          }
                        },
                  child: const Text('Registrar compra'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Adicionar item à compra
  void _adicionarItem(
    BuildContext context,
    AlimentoController alimentoController,
    List<ItemCompraModel> itens,
    StateSetter setModalState,
  ) {
    String? alimentoSelecionadoId;
    String? alimentoSelecionadoNome;
    final quantidadeController = TextEditingController();
    final valorController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Adicionar item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Alimento'),
              items: alimentoController.alimentos.map((a) {
                return DropdownMenuItem(
                  value: a.id,
                  child: Text(a.nome),
                );
              }).toList(),
              onChanged: (id) {
                alimentoSelecionadoId = id;
                alimentoSelecionadoNome = alimentoController.alimentos
                    .firstWhere((a) => a.id == id)
                    .nome;
              },
            ),
            TextField(
              controller: quantidadeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantidade'),
            ),
            TextField(
              controller: valorController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Valor unitário (R\$)',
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
            onPressed: () {
              if (alimentoSelecionadoId == null) return;

              setModalState(() {
                itens.add(ItemCompraModel(
                  id: '',
                  alimentoId: alimentoSelecionadoId!,
                  alimentoNome: alimentoSelecionadoNome ?? '',
                  quantidade: double.tryParse(quantidadeController.text) ?? 0,
                  valorUnitario: double.tryParse(valorController.text) ?? 0,
                ));
              });

              Navigator.pop(context);
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  String _formatarNumero(double valor) {
    return valor == valor.truncateToDouble()
        ? valor.toInt().toString()
        : valor.toString();
  }
}
