import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/models/compras_model.dart';
import 'package:flutter_control_estoque/services/compras_service.dart';

class CompraController extends ChangeNotifier {
  final CompraService service;

  CompraController(this.service);

  List<CompraModel> compras = [];
  CompraModel? compraSelecionada; // ← detalhe da compra com itens
  bool isLoading = false;
  bool isLoadingDetalhe = false; //
  String? erro;

  // Listar compras
  Future<void> carregarCompras() async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      compras = await service.listarPorEscola();
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Buscar detalhe de uma compra (com itens)
  Future<void> buscarDetalhe(String id) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      compraSelecionada = await service.buscarPorId(id);
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Criar nova compra
  Future<bool> criar({
    required DateTime data,
    required double valorRecebido,
    required List<ItemCompraModel> itens,
  }) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final nova = await service.criar(
        data: data,
        valorRecebido: valorRecebido,
        itens: itens,
      );
      compras.insert(0, nova); // mais recente primeiro
      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Agrupar compras por mês
  Map<String, List<CompraModel>> get comprasPorMes {
    final Map<String, List<CompraModel>> agrupado = {};

    for (final compra in compras) {
      final chave = '${_nomeMes(compra.mes)}/${compra.ano}';
      agrupado.putIfAbsent(chave, () => []).add(compra);
    }

    return agrupado;
  }

  // Total gasto por mês
  double totalDoMes(int mes, int ano) {
    return compras
        .where((c) => c.mes == mes && c.ano == ano)
        .fold(0.0, (soma, c) => soma + c.valorTotal);
  }

  String _nomeMes(int mes) {
    const meses = [
      '',
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro'
    ];
    return meses[mes];
  }
}
