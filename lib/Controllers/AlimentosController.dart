import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/models/alimentos_model.dart';
import 'package:flutter_control_estoque/services/alimento_service.dart';

class AlimentoController extends ChangeNotifier {
  final AlimentoService service;

  AlimentoController(this.service);

  List<AlimentosModel> alimentos = [];
  bool isLoading = false;
  String? erro;

  // Listar todos os alimentos
  Future<void> carregarAlimentos() async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      alimentos = await service.listar();
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Criar novo alimento
  Future<bool> criar(AlimentosModel alimento) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final novo = await service.criar(alimento);
      alimentos.add(novo);
      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Editar alimento
  Future<bool> editar(String id, AlimentosModel alimento) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final atualizado = await service.editar(id, alimento);
      final index = alimentos.indexWhere((a) => a.id == id);
      if (index != -1) alimentos[index] = atualizado;
      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Deletar alimento
  Future<bool> deletar(String id) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      await service.deletar(id);
      alimentos.removeWhere((a) => a.id == id);
      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
