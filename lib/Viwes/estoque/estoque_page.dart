import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_control_estoque/controllers/estoquecontroller.dart';

class EstoquePage extends StatefulWidget {
  const EstoquePage({super.key});

  @override
  State<EstoquePage> createState() => _EstoquePageState();
}

class _EstoquePageState extends State<EstoquePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<EstoqueController>().carregarEstoque();
    });
  }

  String _formatarNumero(double valor) {
    return valor == valor.truncateToDouble()
        ? valor.toInt().toString()
        : valor.toString();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EstoqueController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Estoque')),
      body: _buildBody(controller),
    );
  }

  Widget _buildBody(controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.erro != null) {
      return Center(child: Text(controller.erro!));
    }

    if (controller.estoque.isEmpty) {
      return const Center(child: Text('Nenhum item no estoque.'));
    }

    return ListView.builder(
      itemCount: controller.estoque.length,
      itemBuilder: (context, index) {
        final item = controller.estoque[index];
        final baixoEstoque = item.quantidade <= item.estoqueMinimo;

        return ListTile(
          title: Text(item.alimentoNome),
          subtitle: Text(
            '${item.categoria} · '
            'Qtd: ${_formatarNumero(item.quantidade)} ${item.unidade} | '
            'Mín: ${_formatarNumero(item.estoqueMinimo)} ${item.unidade}',
          ),
          trailing: Icon(
            baixoEstoque ? Icons.warning_amber_rounded : Icons.check_circle,
            color: baixoEstoque ? Colors.orange : Colors.green,
          ),
        );
      },
    );
  }
}
