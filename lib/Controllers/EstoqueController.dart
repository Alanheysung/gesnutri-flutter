import 'package:flutter/material.dart';
import '../models/estoque_model.dart';
import '../services/estoque_service.dart';

class EstoqueController extends ChangeNotifier {
  final EstoqueService service;

  EstoqueController(this.service);

  bool isLoading = false;
  String? erro;
  List<EstoqueModel> estoque = [];

  Future<void> carregarEstoque() async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      estoque = await service.listarPorEscola();
    } catch (e) {
      erro = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}