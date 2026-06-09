import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_control_estoque/controllers/relatoriocontroller.dart';
import 'package:flutter_control_estoque/models/relatorios_model.dart';

class RelatorioPage extends StatefulWidget {
  const RelatorioPage({super.key});

  @override
  State<RelatorioPage> createState() => _RelatorioPageState();
}

class _RelatorioPageState extends State<RelatorioPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<RelatorioController>().buscarRelatorio();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RelatorioController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatório Mensal'),
      ),
      body: _buildBody(controller),
    );
  }

  Widget _buildBody(RelatorioController controller) {
    return Column(
      children: [
        _buildNavegacaoMes(controller),
        Expanded(
          child: _buildConteudo(controller),
        ),
      ],
    );
  }

  // Navegação entre meses
  Widget _buildNavegacaoMes(RelatorioController controller) {
    final agora = DateTime.now();
    final isMesAtual =
        controller.mesSelecionado == agora.month &&
        controller.anoSelecionado == agora.year;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        border: Border(
          bottom: BorderSide(color: Colors.grey.withOpacity(0.2)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: controller.isLoading
                ? null
                : () => controller.mesAnterior(),
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            controller.mesAnoFormatado,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          IconButton(
            onPressed: (controller.isLoading || isMesAtual)
                ? null
                : () => controller.proximoMes(),
            icon: Icon(
              Icons.chevron_right,
              color: isMesAtual ? Colors.grey.withOpacity(0.3) : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConteudo(RelatorioController controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.erro != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.info_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              controller.erro!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (controller.relatorio == null) {
      return const Center(child: Text('Nenhum dado encontrado.'));
    }

    final r = controller.relatorio!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Cards financeiros
        _buildCardFinanceiro(
          titulo: 'Valor recebido',
          valor: r.valorRecebido,
          cor: Colors.green,
          icone: Icons.arrow_downward,
        ),
        const SizedBox(height: 12),
        _buildCardFinanceiro(
          titulo: 'Valor gasto',
          valor: r.valorGasto,
          cor: Colors.red,
          icone: Icons.arrow_upward,
        ),
        const SizedBox(height: 12),
        _buildCardFinanceiro(
          titulo: 'Saldo disponível',
          valor: r.saldo,
          cor: r.saldo >= 0 ? Colors.blue : Colors.orange,
          icone: Icons.account_balance_wallet_outlined,
        ),
        const SizedBox(height: 20),

        // Barra de progresso do orçamento
        _buildBarraOrcamento(controller),
        const SizedBox(height: 24),

        // Compras do mês
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Compras do mês',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${r.totalCompras} compra${r.totalCompras != 1 ? 's' : ''}',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (r.compras.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Nenhuma compra neste mês.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ...r.compras.map((compra) => _buildItemCompra(compra)),
      ],
    );
  }

  // Card financeiro
  Widget _buildCardFinanceiro({
    required String titulo,
    required double valor,
    required Color cor,
    required IconData icone,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icone, color: cor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'R\$ ${valor.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Barra de progresso do orçamento
  Widget _buildBarraOrcamento(RelatorioController controller) {
    final percentual = controller.percentualGasto;
    final cor = percentual >= 0.9
        ? Colors.red
        : percentual >= 0.7
            ? Colors.orange
            : Colors.green;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Orçamento utilizado',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            Text(
              '${(percentual * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                color: cor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: percentual,
            minHeight: 12,
            backgroundColor: Colors.grey.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(cor),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          percentual >= 0.9
              ? '⚠️ Orçamento quase esgotado!'
              : percentual >= 0.7
                  ? 'Atenção ao orçamento restante.'
                  : 'Orçamento sob controle.',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  // Item de compra
  Widget _buildItemCompra(RelatorioCompraModel compra) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                size: 18,
                color: Colors.grey,
              ),
              const SizedBox(width: 12),
              Text(
                _formatarData(compra.data),
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          Text(
            'R\$ ${compra.valorTotal.toStringAsFixed(2)}',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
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
}