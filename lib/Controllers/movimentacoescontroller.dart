import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/models/movimentacoes_model.dart';
import 'package:flutter_control_estoque/services/movimentacoes_service.dart';

class MovimentacaoController extends ChangeNotifier {
  final MovimentacaoService service;

  MovimentacaoController(this.service);

  List<MovimentacaoModel> movimentacoes = [];
  bool isLoading = false;
  String? erro;

  // Listar movimentações
  Future<void> carregarMovimentacoes() async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      movimentacoes = await service.listarPorEscola();
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Registrar nova movimentação
  Future<bool> registrar(MovimentacaoModel movimentacao) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final nova = await service.registrar(movimentacao);
      movimentacoes.insert(0, nova); // insere no topo — mais recente primeiro
      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Filtrar por tipo
  List<MovimentacaoModel> get entradas =>
      movimentacoes.where((m) => m.tipo == 'entrada').toList();

  List<MovimentacaoModel> get saidas =>
      movimentacoes.where((m) => m.tipo == 'saida').toList();
}