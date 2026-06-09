import 'package:flutter/material.dart';
import 'package:flutter_control_estoque/models/escolas_model.dart';
import 'package:flutter_control_estoque/services/escolas_service.dart';

class EscolaController extends ChangeNotifier {
  final EscolaService service;

  EscolaController(this.service);

  List<EscolaModel> escolas = [];
  bool isLoading = false;
  String? erro;

  // Listar escolas
  Future<void> carregarEscolas() async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      escolas = await service.listar();
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Criar escola
  Future<bool> criar(EscolaModel escola) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final nova = await service.criar(escola);
      escolas.add(nova);
      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Editar escola
  Future<bool> editar(String id, EscolaModel escola) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final atualizada = await service.editar(id, escola);
      final index = escolas.indexWhere((e) => e.id == id);
      if (index != -1) escolas[index] = atualizada;
      return true;
    } catch (e) {
      erro = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Deletar escola
  Future<bool> deletar(String id) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      await service.deletar(id);
      escolas.removeWhere((e) => e.id == id);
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